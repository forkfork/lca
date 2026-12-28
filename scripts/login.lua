#!/usr/bin/env lua

local login = require("agent.login")
local function default_credentials_path()
	return (os.getenv("HOME") or ".") .. "/.lca-credentials.json"
end

local function usage()
	io.stderr:write("usage: lua scripts/login.lua [openai] [--out path]\n")
	os.exit(2)
end

local index = 1
if arg[index] == "openai" or arg[index] == "codex" then index = index + 1 end
local out_path = default_credentials_path()
while index <= #arg do
	if arg[index] == "--out" and arg[index + 1] then
		out_path = arg[index + 1]
		index = index + 2
	elseif arg[index] == "--help" then
		usage()
	else
		usage()
	end
end

local wrote, write_err = login.run(out_path)
if not wrote then
	io.stderr:write("error: " .. tostring(write_err) .. "\n")
	os.exit(1)
end
print("Credentials written to " .. out_path)
