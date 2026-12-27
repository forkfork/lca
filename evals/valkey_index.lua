-- Run with LCA_INDEX=1 lua5.5 evals/valkey_index.lua /path/to/valkey > results.jsonl
require("luarocks.loader")
local registry = require("agent.tool_registry")
local uv = require("luv")
local json = require("cjson")
local context = { cwd = assert(arg[1], "Valkey root required") }
assert(registry.is_valid("index"), "set LCA_INDEX=1")
local function observe(tool, file, symbol)
	local args = {path = "src/" .. file}
	if tool == "index" then args.filter = symbol else args.pattern = symbol end
	local start = uv.hrtime()
	local result = registry.execute(tool, args, context)
	local ms = (uv.hrtime() - start) / 1e6
	local bytes = assert(uv.fs_stat(context.cwd .. "/" .. args.path)).size
	print(json.encode({ tool = tool, file = file, symbol = symbol, source_bytes = bytes,
		ms = ms, result = result, bytes = #result.content }))
	return assert(not result.is_error and result.content, result.content)
end

local function matches(output, name, span)
	for line in output:gmatch("[^\n]+") do
		if line:match("^(%S+)") == span and line:find("%f[%w_]" .. name .. "%s*%(") then return true end
	end
	return false
end
assert(matches("5-7 int *foo(void)", "foo", "5-7"))
assert(not matches("4-7 int foo(void)", "foo", "5-7"))
assert(not matches("5-7 int other_foo(void)", "foo", "5-7"))

local scan = assert(uv.fs_scandir(context.cwd .. "/src"))
while true do
	local file, kind = uv.fs_scandir_next(scan)
	if not file then break end
	if kind == "file" and file:match("%.[ch]$") then
		assert(#observe("index", file) <= 6100, file)
	end
end
local count = 0
for line in io.lines("evals/theories/valkey_index_offline_1226.md") do
	local file, name, span = line:match("^    (%S+) ([%w_]+) ([%d%-]+)$")
	if file then
		local text = observe("index", file, name)
		assert(#text <= 6100 and matches(text, name, span), file .. " " .. name)
		observe("grep", file, name)
		count = count + 1
	end
end
assert(count == 12)
