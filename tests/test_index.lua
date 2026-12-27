package.path = "./lua/?.lua;" .. package.path
require("luarocks.loader")
local index = require("agent.tools.index")
local registry = require("agent.tool_registry")
local uv = require("luv")
local root = assert(uv.fs_mkdtemp("/tmp/lca-index-XXXXXX"))
local function run(name, text, filter, fail)
	local file = root .. "/" .. name
	local f = assert(io.open(file, "wb"))
	f:write(text)
	f:close()
	local result = index.execute({ path = name, filter = filter }, { cwd = root })
	assert(uv.fs_unlink(file))
	assert(result.is_error == (fail or false), result.content)
	return result.content
end

local lua = [=[error("must never run")
--[[
function fake() end
]]
local function real(
	a, b)
	return function() return a end
end
function M:method(x) return x end
M.other = function() end
]=]
assert(run("a 'module'.lua", lua) == "5-8 real(a, b)\n9 M:method(x)\n10 M.other()\n")
assert(run("x.lua", lua, "MeTh") == "9 M:method(x)\n")
local py = [=[import os
LIMIT = 123
class Task:
    @staticmethod
    async def run(x: int = 0):
        raise RuntimeError()
raise RuntimeError()
]=]
assert(run("x.py", py:gsub("\n","\r\n"), "task.run") == "4-6 async Task.run(x: int=0)\n")
assert(run("x.py", py):find("1 import os\n2 LIMIT\n3%-6 class Task"))
assert(run("x.py", py, ".*"):find("No matching"))
run("bad.py", "def ?:", nil, true)
run("bad.lua", "function broken(", nil, true)
run("bad.lua", "\27Lua", nil, true)
run("large.lua", string.rep(" ", 1048577), nil, true)
local large = run("many.py", string.rep("def hello(): pass\n", 1000))
assert(#large < 6100 and large:find("narrow with filter"))


-- C wheels are optional for installations that only use Lua/Python.
if uv.fs_stat(os.getenv("HOME") .. "/.local/share/lca/index-c-v1/tree_sitter_c") then
	local c = [[#ifndef H
#define H
typedef struct { int x; } Item;
#define MAX(a,b) ((a)>(b)?(a):(b))
/* int fake(void) {} */
static inline Item *find_item(
    int id, void (*cb)(int)) {
    return 0;
}
int process(Item *item);
#endif
]]
	local symbols = run("item.h", c)
	assert(symbols:find("3 typedef Item", 1, true), symbols)
	assert(symbols:find("4 #define MAX", 1, true), symbols)
	assert(symbols:find("6-9 static inline Item *find_item( int id, void (*cb)(int))", 1, true), symbols)
	assert(not symbols:find("fake"))
	assert(run("item.c", c, "process") == "10 int process(Item *item)\n")
	local declarations = {}
	for i = 1, 200 do
		declarations[i] = "unsigned long lookup_" .. i .. "(unsigned long key);"
	end
	local header = table.concat(declarations, "\n")
	assert(run("big.h", header):find("200 lookup_200\n", 1, true))
	assert(run("big.h", header, "lookup_200") == "200 unsigned long lookup_200(unsigned long key)\n")
	assert(run("broken.c", "int broken( {"):find("partial C parse"))
end

local enabled = os.getenv("LCA_INDEX") == "1"
assert(registry.is_valid("index") == enabled)
local found = false
for _, spec in ipairs(registry.native_tools()) do
	if spec.name == "index" then
		found = true
		assert(spec.parameters.required[1] == "path")
	end
end
assert(found == enabled)
if enabled then
	local result = registry.execute("index", {path="lua/agent/tui_effects.lua", filter="render_mycelium"}, {cwd=uv.cwd()})
	assert(result.content:find("render_mycelium",1,true), result.content)
	local parallel = require("agent.parallel")
	local file = root .. "/same.lua"
	local f = assert(io.open(file, "w"))
	f:write("function sample() end")
	f:close()
	local results = parallel.execute_batch({
		{ name = "index", args = { path = "same.lua" } },
		{ name = "write", args = { path = "same.lua", content = "error()" } },
	}, { cwd = root })
	assert(results[1].content:find("sample") and results[2].is_error)
	assert(uv.fs_unlink(file))
	local limited = parallel.execute_batch({
		{ name = "index", args = { path = "lua/agent/tui.lua" } },
	}, { cwd = uv.cwd(), session = { read_batch_bytes = 1000 } })
	assert(limited[1].content:find("budget reached"), limited[1].content)
end
assert(uv.fs_rmdir(root))
print("index tests passed")
