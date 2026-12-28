#include <stdio.h>
#include <string.h>
#include <lua.h>
#include <lauxlib.h>
#include <lualib.h>

int luaopen_luv(lua_State *L);
int luaopen_cjson(lua_State *L);
int luaopen_agent_crypto(lua_State *L);
int luaopen_agent_file_lock(lua_State *L);
int luaopen_agent_tls(lua_State *L);
int luaopen_lca_outline(lua_State *L);

static const luaL_Reg native[] = {
    {"lca.outline", luaopen_lca_outline},
    {"luv", luaopen_luv}, {"cjson", luaopen_cjson},
    {"agent.crypto", luaopen_agent_crypto}, {"agent.file_lock", luaopen_agent_file_lock},
    {"agent.tls", luaopen_agent_tls}, {NULL, NULL}
};

struct source { const char *name, *path, *text; };
#include "embedded.h"

static int load_source(lua_State *L) {
    const struct source *s = lua_touserdata(L, lua_upvalueindex(1));
    int nargs = lua_gettop(L);
    if (luaL_loadbufferx(L, s->text, strlen(s->text), s->path, "t") != LUA_OK)
        return lua_error(L);
    lua_insert(L, 1);
    lua_call(L, nargs, LUA_MULTRET);
    return lua_gettop(L);
}

static int traceback(lua_State *L) {
    luaL_traceback(L, L, lua_tostring(L, 1), 1);
    return 1;
}

int main(int argc, char **argv) {
    lua_State *L = luaL_newstate();
    if (!L) return 1;
    lua_pushboolean(L, 1);
    lua_setfield(L, LUA_REGISTRYINDEX, "LUA_NOENV");
    luaL_openlibs(L);
    luaL_getsubtable(L, LUA_REGISTRYINDEX, LUA_PRELOAD_TABLE);
    luaL_setfuncs(L, native, 0);
    for (const struct source *s = sources; s->name; ++s) {
        lua_pushlightuserdata(L, (void *)s);
        lua_pushcclosure(L, load_source, 1);
        lua_setfield(L, -2, s->name);
    }
    lua_pop(L, 1);
    lua_createtable(L, argc, 1);
    for (int i = 0; i < argc; ++i) {
        lua_pushstring(L, argv[i]);
        lua_rawseti(L, -2, i);
    }
    lua_setglobal(L, "arg");
    lua_pushcfunction(L, traceback);
    lua_getglobal(L, "require");
    lua_pushliteral(L, "lca.bootstrap");
    int status = lua_pcall(L, 1, 0, 1);
    if (status != LUA_OK) fprintf(stderr, "lca: %s\n", lua_tostring(L, -1));
    lua_close(L);
    return status == LUA_OK ? 0 : 1;
}
