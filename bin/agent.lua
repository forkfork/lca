#!/usr/bin/env lua

local script_dir = arg[0]:match("^(.*)/[^/]+$") or "."
local project_dir = script_dir .. "/.."
package.path = project_dir .. "/lua/?.lua;" .. project_dir .. "/lua/?/init.lua;" .. project_dir .. "/lua/?/?.lua;" .. package.path
pcall(require, "luarocks.loader")

local function usage()
	io.stderr:write([[
Usage:
  lua bin/agent.lua [prompt] [--verify command] [--model model] [--credentials path] [--reasoning effort] [--service-tier tier]

--verify runs the specified shell command after successful file edits.
Use a repeatable command in a trusted workspace. The model sees the command.

Example:
  lua bin/agent.lua "List the files in this directory conceptually; do not run tools yet." --reasoning low
]])
	os.exit(2)
end

local config = require("agent.config")

local prompt = arg[1]
if not prompt or prompt == "--help" then
	usage()
end

local options = {
	credentials_path = config.default_credentials_path(),
	model = nil,
	reasoning_effort = nil,
	service_tier = nil,
}

local verify_command
local index = 2
while index <= #arg do
	if arg[index] == "--credentials" then
		options.credentials_path = arg[index + 1]
		index = index + 2
	elseif arg[index] == "--verify" then
		local command = arg[index + 1]
		if verify_command or not command or not command:find("%S") or command:match("^%s*%-%-") then usage() end
		verify_command = command
		index = index + 2
	elseif arg[index] == "--model" then
		options.model = assert(arg[index + 1], "--model requires a model id")
		index = index + 2
	elseif arg[index] == "--reasoning" then
		options.reasoning_effort = arg[index + 1]
		index = index + 2
	elseif arg[index] == "--service-tier" then
		options.service_tier = arg[index + 1]
		index = index + 2
	else
		usage()
	end
end

local login = require("agent.login")

local login_ok, resolved_credentials = login.ensure_credentials(options.credentials_path)
if not login_ok then
	io.stderr:write("error: " .. tostring(resolved_credentials) .. "\n")
	os.exit(1)
end
options.credentials_path = resolved_credentials or options.credentials_path

local agent = require("agent.core")
local session_module = require("agent.session")

local ok, result = pcall(function()
	local session = session_module.create(options)
	session:add_user(require("agent.verification").prompt(prompt, verify_command))
	return agent.run_session(session, nil, nil, nil, nil, {verify_command = verify_command})
end)

if not ok then
	io.stderr:write("error: " .. tostring(result) .. "\n")
	os.exit(1)
end

print(result.text or "")
