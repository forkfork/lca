#!/usr/bin/env lua

local auth = require("agent.auth")
local json = require("agent.util.json")
local oauth = require("agent.codex_oauth")

local function usage()
	io.stderr:write([[
Usage:
  lua scripts/auth.lua login [--out path] [--originator value]
  lua scripts/auth.lua refresh <refresh-token> [--out path]

Outputs credentials JSON compatible with the TypeScript OpenAI Codex OAuth shape.
]])
	os.exit(2)
end

local command = arg[1]
if not command then
	usage()
end

local out_path
local originator = "lca"
local positional = {}
local index = 2
while index <= #arg do
	if arg[index] == "--out" then
		out_path = arg[index + 1]
		index = index + 2
	elseif arg[index] == "--originator" then
		originator = arg[index + 1]
		index = index + 2
	else
		positional[#positional + 1] = arg[index]
		index = index + 1
	end
end

local ok, result = pcall(function()
	if command == "login" then
		return auth.login(originator)
	elseif command == "refresh" and positional[1] then
		return auth.refresh(positional[1])
	end
	usage()
end)

if not ok then
	io.stderr:write("error: " .. tostring(result) .. "\n")
	os.exit(1)
end

local body = json.encode(result)
if out_path then assert(oauth.write_credentials(out_path, body .. "\n")) end
print(body)
