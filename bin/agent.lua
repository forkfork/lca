#!/usr/bin/env lua

if not package.lca_embedded then
	local script_dir = arg[0]:match("^(.*)/[^/]+$") or "."
	local project_dir = script_dir .. "/.."
	package.path = project_dir .. "/lua/?.lua;" .. project_dir .. "/lua/?/init.lua;" .. project_dir .. "/lua/?/?.lua;" .. package.path
	pcall(require, "luarocks.loader")
end

local function usage()
	io.stderr:write([[
Usage:
  lua bin/agent.lua [prompt] [--goal] [--max-turns N] [--max-minutes N] [--max-tokens N] [--verify command] [--thorough] [--no-web-search] [--model model] [--credentials path] [--reasoning effort] [--service-tier tier]

--goal enables autonomous multi-turn local goal mode until verified or budgeted.
--verify runs the specified shell command after successful file edits (and serves as the required check in --goal mode).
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
local goal_mode = false
local goal_opts = {}
local index = 2
while index <= #arg do
	if arg[index] == "--credentials" then
		options.credentials_path = arg[index + 1]
		index = index + 2
	elseif arg[index] == "--goal" then
		goal_mode = true
		index = index + 1
	elseif arg[index] == "--max-turns" or arg[index] == "--turns" then
		local value = tonumber(arg[index + 1])
		if not value or value ~= math.floor(value) or value < 1 then usage() end
		goal_opts.max_turns = value
		index = index + 2
	elseif arg[index] == "--max-minutes" or arg[index] == "--minutes" then
		local value = tonumber(arg[index + 1])
		if not value or value <= 0 then usage() end
		goal_opts.max_minutes = value
		index = index + 2
	elseif arg[index] == "--max-tokens" or arg[index] == "--tokens" then
		local value = arg[index + 1]
		if not value or not value:find("%S") then usage() end
		local parsed, parse_err = require("agent.goal").parse_command("--tokens " .. value .. " x")
		if not parsed then
			io.stderr:write("error: " .. tostring(parse_err) .. "\n")
			os.exit(2)
		end
		goal_opts.max_tokens = parsed.opts.max_tokens
		index = index + 2
	elseif arg[index] == "--verify" then
		local command = arg[index + 1]
		if verify_command or not command or not command:find("%S") or command:match("^%s*%-%-") then usage() end
		verify_command = command
		index = index + 2
	elseif arg[index] == "--thorough" then
		options.thorough = true
		index = index + 1
	elseif arg[index] == "--no-web-search" then
		options.tool_scope = "local_only"
		index = index + 1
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
	if goal_mode then
		local goal = require("agent.goal")
		goal_opts.check = verify_command
		session.goal = goal.new(prompt, goal_opts)
		session:add_user(goal.start_prompt(session.goal))
		local action, turns, reason = goal.run(session, session.goal, function(s)
			return agent.run_session(s, nil, nil, nil, nil, { verify_command = verify_command })
		end)
		local last_turn = turns[#turns]
		return {
			text = goal.strip_marker(last_turn and last_turn.text or ""),
			_goal_summary = goal.summary_line(session.goal),
			_goal_action = action,
			_goal_reason = reason,
		}
	end
	session:add_user(require("agent.verification").prompt(prompt, verify_command))
	return agent.run_session(session, nil, nil, nil, nil, {verify_command = verify_command})
end)

if not ok then
	io.stderr:write("error: " .. tostring(result) .. "\n")
	os.exit(1)
end

print(result.text or "")
if result._goal_summary then
	io.stderr:write(result._goal_summary .. "\n")
end
