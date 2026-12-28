/* Standalone only: like luac.c in the pinned Lua source, inspect compiled
 * prototypes. Never execute workspace code or accept binary chunks. */
#define LUA_CORE
#include "lprefix.h"
#include "lua.h"
#include "lauxlib.h"
#include "lobject.h"
#include "lstate.h"

static void spans(lua_State *L, const Proto *parent) {
    for (int i = 0; i < parent->sizep; i++) {
        const Proto *p = parent->p[i];
        int unseen = lua_rawgeti(L, -1, p->linedefined) == LUA_TNIL;
        lua_pop(L, 1);
        if (unseen) {
            lua_pushinteger(L, p->lastlinedefined);
            lua_rawseti(L, -2, p->linedefined);
        }
        spans(L, p);
    }
}

static int outline(lua_State *L) {
    size_t len;
    const char *text = luaL_checklstring(L, 1, &len);
    if (luaL_loadbufferx(L, text, len, "=index", "t") != LUA_OK)
        return 0;
    const Proto *p = getproto(s2v(L->top.p - 1));
    lua_newtable(L);
    spans(L, p);
    return 1;
}

int luaopen_lca_outline(lua_State *L) {
    lua_pushcfunction(L, outline);
    return 1;
}
