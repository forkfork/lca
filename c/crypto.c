/* Minimal OpenSSL 3 binding; cryptography stays in libcrypto.
 * API references:
 * https://docs.openssl.org/3.0/man3/EVP_DigestInit/
 * https://docs.openssl.org/3.0/man3/EVP_MAC/
 */
#include <lua.h>
#include <lauxlib.h>
#include <openssl/evp.h>
#include <openssl/crypto.h>
#include <openssl/pem.h>

#if !defined(OPENSSL_VERSION_MAJOR) || OPENSSL_VERSION_MAJOR < 3
#error "LCA requires OpenSSL 3 or newer development headers"
#endif

static int sha256(lua_State *L) {
    size_t len, outlen = 0;
    unsigned char out[32];
    luaL_checktype(L, 1, LUA_TSTRING);
    const char *data = luaL_checklstring(L, 1, &len);
    if (!EVP_Q_digest(NULL, "SHA256", NULL, data, len, out, &outlen)
        || outlen != sizeof(out))
        return luaL_error(L, "OpenSSL SHA-256 failed");
    lua_pushlstring(L, (const char *)out, outlen);
    return 1;
}

static int hmac_sha256(lua_State *L) {
    size_t keylen, len, outlen = 0;
    unsigned char out[32];
    luaL_checktype(L, 1, LUA_TSTRING);
    luaL_checktype(L, 2, LUA_TSTRING);
    const char *key = luaL_checklstring(L, 1, &keylen);
    const char *data = luaL_checklstring(L, 2, &len);
    if (!EVP_Q_mac(NULL, "HMAC", NULL, "SHA256", NULL, key, keylen,
                   (const unsigned char *)data, len, out, sizeof(out), &outlen)
        || outlen != sizeof(out)) {
        OPENSSL_cleanse(out, sizeof(out));
        return luaL_error(L, "OpenSSL HMAC-SHA-256 failed");
    }
    lua_pushlstring(L, (const char *)out, outlen);
    OPENSSL_cleanse(out, sizeof(out));
    return 1;
}

/* Ed25519 uses one-shot verification with no external digest.
 * https://docs.openssl.org/3.5/man3/EVP_DigestVerifyInit/ */
static int verify_ed25519(lua_State *L) {
    size_t n, len, siglen;
    const char *pem = luaL_checklstring(L, 1, &n);
    const unsigned char *msg = (const unsigned char *)luaL_checklstring(L, 2, &len);
    const unsigned char *sig = (const unsigned char *)luaL_checklstring(L, 3, &siglen);
    BIO *bio = n <= 4096 ? BIO_new_mem_buf(pem, (int)n) : NULL;
    EVP_PKEY *key = bio ? PEM_read_bio_PUBKEY(bio, NULL, NULL, NULL) : NULL;
    EVP_MD_CTX *ctx = EVP_MD_CTX_new();
    int valid = key && ctx && EVP_PKEY_is_a(key, "ED25519") && siglen == 64 &&
        EVP_DigestVerifyInit(ctx, NULL, NULL, NULL, key) == 1 &&
        EVP_DigestVerify(ctx, sig, siglen, msg, len) == 1;
    EVP_MD_CTX_free(ctx);
    EVP_PKEY_free(key);
    BIO_free(bio);
    lua_pushboolean(L, valid);
    return 1;
}

int luaopen_agent_crypto(lua_State *L) {
    static const luaL_Reg functions[] = {
        {"verify_ed25519", verify_ed25519},
        {"sha256", sha256}, {"hmac_sha256", hmac_sha256}, {NULL, NULL}
    };
    luaL_newlib(L, functions);
    return 1;
}
