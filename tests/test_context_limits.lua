#!/usr/bin/env lua

local script_dir = arg[0]:match("^(.*)/[^/]+$") or "."
local project_dir = script_dir .. "/.."
package.path = project_dir .. "/lua/?.lua;" .. project_dir .. "/lua/?/init.lua;" .. project_dir .. "/lua/?/?.lua;" .. package.path
pcall(require, "luarocks.loader")
local shell = require("agent.util.shell")

local passed = 0
local failed = 0

local function green(s) return "\27[32m" .. s .. "\27[0m" end
local function red(s) return "\27[31m" .. s .. "\27[0m" end
local function dim(s) return "\27[2m" .. s .. "\27[0m" end

local function assert_eq(actual, expected, message)
	if actual ~= expected then
		error((message or "values differ") .. "\nexpected: " .. tostring(expected) .. "\nactual: " .. tostring(actual))
	end
end

local function reload()
	package.loaded["agent.context_limits"] = nil
	return require("agent.context_limits")
end

local function child_eval(env, expr)
	local command = env .. " lua -e " .. shell.quote(
		"package.path=" .. string.format("%q", project_dir .. "/lua/?.lua;" .. project_dir .. "/lua/?/init.lua;" .. project_dir .. "/lua/?/?.lua;") .. "..package.path; local l=require('agent.context_limits'); print(" .. expr .. ")"
	)
	local pipe = assert(io.popen(command, "r"))
	local output = pipe:read("*a")
	pipe:close()
	return (output:gsub("%s+$", ""))
end

local function run_test(name, fn)
	io.write(dim("  " .. name .. " "))
	io.flush()
	local ok, err = pcall(fn)
	if ok then
		passed = passed + 1
		io.write(green("PASS") .. "\n")
	else
		failed = failed + 1
		io.write(red("FAIL") .. " (" .. tostring(err):sub(1, 120) .. ")\n")
	end
end

io.write("\n" .. dim("═══ Context Limit Tests ═══") .. "\n\n")

run_test("supported models compact at 150k with Codex-sized safety limits", function()
	local limits = reload()
	for _, model in ipairs({ "gpt-6.3-astra", "gpt-6-astra", "gpt-5.6-sol", "gpt-5.6-terra", "gpt-5.6-luna" }) do
		assert_eq(limits.context_window(model), 272000)
		assert_eq(limits.max_input_tokens(model), 255616)
		assert_eq(limits.auto_compact_threshold(model), 150000)
		assert_eq(limits.should_compact(149999, model), false)
		assert_eq(limits.should_compact(150000, model), true)
	end
end)

run_test("unknown models receive the conservative GPT-5.6 window", function()
	local limits = reload()
	assert_eq(limits.context_window("unknown"), 272000)
	assert_eq(limits.auto_compact_threshold("unknown"), 150000)
	assert_eq(limits.should_compact(150000), true)
end)


io.write("\n" .. dim("─────────────────────────────────────") .. "\n")
io.write(string.format("  %s passed, %s failed\n\n",
	green(tostring(passed)), failed > 0 and red(tostring(failed)) or tostring(failed)))

os.exit(failed > 0 and 1 or 0)
