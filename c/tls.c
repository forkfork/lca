#include <lua.h>
#include <lauxlib.h>
#include <arpa/inet.h>
#include <string.h>
#include <openssl/err.h>
#include <openssl/ssl.h>
#include <openssl/x509v3.h>

/* Only the Lua/libuv layer touches the network. SSL owns both memory BIOs.
 * https://docs.openssl.org/3.5/man3/SSL_set_bio/
 * https://docs.openssl.org/3.5/man3/SSL_set1_host/ */
#define CLIENT "agent.tls"
#define RECORD 16384

static SSL *client(lua_State *L) {
    SSL **s = luaL_checkudata(L, 1, CLIENT);
    luaL_argcheck(L, *s != NULL, 1, "closed TLS client");
    return *s;
}

static int release(lua_State *L) {
    SSL **s = luaL_checkudata(L, 1, CLIENT);
    SSL_free(*s);
    *s = NULL;
    return 0;
}

static int failure(lua_State *L, const char *message) {
    const char *reason = ERR_reason_error_string(ERR_peek_last_error());
    lua_pushnil(L);
    lua_pushstring(L, reason ? reason : message);
    return 2;
}

static int create(lua_State *L) {
    size_t len;
    const char *host = luaL_checklstring(L, 1, &len);
    int verify = !lua_isboolean(L, 2) || lua_toboolean(L, 2);
    const char *file = luaL_optstring(L, 3, NULL);
    const char *path = luaL_optstring(L, 4, NULL);
    luaL_argcheck(L, len && strlen(host) == len && host[0] != '.', 1, "invalid TLS host");
    SSL **slot = lua_newuserdatauv(L, sizeof(*slot), 0);
    *slot = NULL;
    luaL_setmetatable(L, CLIENT);
    ERR_clear_error();
    SSL_CTX *ctx = SSL_CTX_new(TLS_client_method());
    if (!ctx) return failure(L, "TLS context failed");
    SSL_CTX_set_verify(ctx, verify ? SSL_VERIFY_PEER : SSL_VERIFY_NONE, NULL);
    if (!SSL_CTX_set_min_proto_version(ctx, TLS1_2_VERSION) ||
        (verify && !(file || path ? SSL_CTX_load_verify_locations(ctx, file, path)
                                  : SSL_CTX_set_default_verify_paths(ctx)))) {
        SSL_CTX_free(ctx);
        return failure(L, "TLS trust configuration failed");
    }
    SSL *s = *slot = SSL_new(ctx);
    SSL_CTX_free(ctx);
    if (!s) return failure(L, "TLS client failed");
    unsigned char addr[16];
    int ip = inet_pton(AF_INET, host, addr) == 1 || inet_pton(AF_INET6, host, addr) == 1;
    SSL_set_hostflags(s, X509_CHECK_FLAG_NO_PARTIAL_WILDCARDS);
    if ((!ip && !SSL_set_tlsext_host_name(s, host)) ||
        (verify && !(ip ? X509_VERIFY_PARAM_set1_ip_asc(SSL_get0_param(s), host)
                        : SSL_set1_host(s, host))))
        return failure(L, "TLS server identity configuration failed");
    BIO *in = BIO_new(BIO_s_mem()), *out = BIO_new(BIO_s_mem());
    if (!in || !out) {
        BIO_free(in);
        BIO_free(out);
        return failure(L, "TLS buffer allocation failed");
    }
    SSL_set0_rbio(s, in);
    SSL_set0_wbio(s, out);
    SSL_set_connect_state(s);
    return 1;
}

/* https://docs.openssl.org/3.5/man3/SSL_get_error/ — inspect immediately. */
static int status(lua_State *L, SSL *s, int rc) {
    int err = SSL_get_error(s, rc);
    const char *reason;
    switch (err) {
    case SSL_ERROR_WANT_READ: reason = "wantread"; break;
    case SSL_ERROR_WANT_WRITE: reason = "wantwrite"; break;
    case SSL_ERROR_ZERO_RETURN: reason = "closed"; break;
    default: {
        long result = SSL_get_verify_result(s);
        if (result == X509_V_OK || !(SSL_get_verify_mode(s) & SSL_VERIFY_PEER))
            return failure(L, "TLS operation failed");
        reason = X509_verify_cert_error_string(result);
    }
    }
    lua_pushnil(L);
    lua_pushstring(L, reason);
    return 2;
}

static int handshake(lua_State *L) {
    SSL *s = client(L);
    ERR_clear_error();
    int rc = SSL_do_handshake(s);
    if (rc != 1) return status(L, s, rc);
    lua_pushboolean(L, 1);
    return 1;
}

static int receive(lua_State *L) {
    SSL *s = client(L);
    lua_Integer n = luaL_checkinteger(L, 2);
    luaL_argcheck(L, n > 0, 2, "positive read size required");
    char buf[RECORD];
    ERR_clear_error();
    int rc = SSL_read(s, buf, n > RECORD ? RECORD : (int)n);
    if (rc <= 0) return status(L, s, rc);
    lua_pushlstring(L, buf, rc);
    return 1;
}

static int send_plain(lua_State *L) {
    SSL *s = client(L);
    size_t len;
    const char *data = luaL_checklstring(L, 2, &len);
    lua_Integer index = luaL_checkinteger(L, 3);
    luaL_argcheck(L, index > 0 && (size_t)index <= len, 3, "invalid write index");
    size_t offset = (size_t)index - 1, n = len - offset;
    ERR_clear_error();
    int rc = SSL_write(s, data + offset, n > RECORD ? RECORD : (int)n);
    if (rc <= 0) return status(L, s, rc);
    lua_pushinteger(L, rc);
    return 1;
}

static int feed(lua_State *L) {
    BIO *in = SSL_get_rbio(client(L));
    size_t len, written;
    const char *bytes = luaL_checklstring(L, 2, &len);
    ERR_clear_error();
    if (!BIO_write_ex(in, bytes, len, &written) || written != len)
        return failure(L, "TLS input failed");
    lua_pushboolean(L, 1);
    return 1;
}

static int drain(lua_State *L) {
    BIO *out = SSL_get_wbio(client(L));
    char *data;
    long len = BIO_get_mem_data(out, &data);
    if (len <= 0) return 0;
    lua_pushlstring(L, data, len);
    if (BIO_reset(out) != 1) return luaL_error(L, "TLS output reset failed");
    return 1;
}

static int shutdown_tls(lua_State *L) {
    SSL *s = client(L);
    ERR_clear_error();
    SSL_shutdown(s); /* best effort, never wait for the peer on close */
    return drain(L);
}

int luaopen_agent_tls(lua_State *L) {
    static const luaL_Reg methods[] = {
        {"handshake", handshake}, {"receive", receive}, {"send", send_plain},
        {"feed", feed}, {"drain", drain}, {"shutdown", shutdown_tls},
        {"close", release}, {"__gc", release}, {NULL, NULL}
    };
    luaL_newmetatable(L, CLIENT);
    luaL_setfuncs(L, methods, 0);
    lua_pushvalue(L, -1);
    lua_setfield(L, -2, "__index");
    lua_pushcfunction(L, create);
    return 1;
}
