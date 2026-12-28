#!/usr/bin/env lua

if not package.lca_embedded then
	local script_dir = arg[0]:match("^(.*)/[^/]+$") or "."
	local project_dir = script_dir .. "/.."
	package.path = project_dir .. "/lua/?.lua;" .. project_dir .. "/lua/?/init.lua;" .. project_dir .. "/lua/?/?.lua;" .. package.path
	pcall(require, "luarocks.loader")
end

local config = require("agent.config")
local uv = require("luv")

local options = {
	credentials_path = config.default_credentials_path(),
	model = nil,
	reasoning_effort = nil,
	service_tier = nil,
	mcp_config = "mcp_servers.json",
}

local function usage()
	io.stderr:write([[
Usage:
  lua bin/repl.lua [--thorough] [--no-web-search] [--model model] [--tui-effect drift|mycelium|cytoplasm|ink|duet|contours|squall|nightfall|kaomoji|auto] [--tool-stage|--no-tool-stage] [--credentials path] [--reasoning effort] [--service-tier tier] [--transcript path]
]])
	os.exit(2)
end

local thorough = false
local no_web_search = false
local index = 1
while index <= #arg do
	if arg[index] == "--resume" then
        options.resume_path = assert(arg[index + 1], "--resume requires a session file")
        index = index + 2
	elseif arg[index] == "--credentials" then
		options.credentials_path = arg[index + 1]
		index = index + 2
	elseif arg[index] == "--thorough" then
		thorough = true
		index = index + 1
	elseif arg[index] == "--no-web-search" then
		no_web_search = true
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
	elseif arg[index] == "--transcript" then
		options.transcript = arg[index + 1]
		index = index + 2
	elseif arg[index] == "--mcp-config" then
		options.mcp_config = arg[index + 1]
		index = index + 2
	elseif arg[index] == "--tui-effect" then
		options.tui_effect = arg[index + 1]
		if not options.tui_effect then usage() end
		index = index + 2
	elseif arg[index] == "--tool-stage" then
		options.tool_stage = true
		index = index + 1
	elseif arg[index] == "--no-tool-stage" then
		options.tool_stage = false
		index = index + 1
	elseif arg[index] == "--help" then
		usage()
	else
		usage()
	end
end

if options.resume_path then
    local file=assert(io.open(options.resume_path));local data=require("cjson").decode(file:read("*a"));file:close()
    options.model=options.model or data.model
    options.reasoning_effort=options.reasoning_effort or data.reasoning_effort
    options.service_tier=options.service_tier or data.service_tier
    for key,value in pairs(data.continuation_options or {}) do options[key]=value end
end

options.thorough = thorough
if no_web_search then
	-- A resumed session may already disallow local tools.
	local scope = options.tool_scope
	if scope == "web_only" or scope == "none" then
		options.tool_scope = "none"
	else
		options.tool_scope = "local_only"
	end
end

local login = require("agent.login")

local login_ok, resolved_credentials = login.ensure_credentials(options.credentials_path)
if not login_ok then
	io.stderr:write("error: " .. tostring(resolved_credentials) .. "\n")
	os.exit(1)
end
options.credentials_path = resolved_credentials or options.credentials_path

local core = require("agent.core")
local registry = require("agent.tool_registry")

local trace_log = require("agent.trace_log")
local explicit_transcript = options.transcript or os.getenv("LCA_LOG")
local debug_log = explicit_transcript or trace_log.default_path()
core.set_transcript(debug_log)
if not explicit_transcript then trace_log.publish_latest(debug_log) end
options.transcript_path = debug_log
core.debug_log(
	"[session] pid=%d cwd=%s model=%s transcript=%s argv=%s",
	uv.getpid(),
	uv.cwd() or "",
	tostring(options.model),
	tostring(debug_log),
	table.concat(arg, " ")
)

-- Initialize MCP servers
local mcp_tools = registry.init_mcp(options.mcp_config)
options.mcp_tool_count = #mcp_tools
if options.resume_path then
    options.session=require("agent.session").create(options)
    local loaded, load_err=options.session:load(options.resume_path)
    if not loaded then io.stderr:write(tostring(load_err).."\n");os.exit(1) end
end
local frontend = require("agent.tui")
local ok, result, frontend_err = pcall(function()
	return frontend.run(options)
end)
core.set_transcript(nil)

if not ok or result == nil then
	if frontend.cleanup_terminal then pcall(function() frontend.cleanup_terminal() end) end
	io.stderr:write("error: " .. tostring(ok and frontend_err or result) .. "\n")
	os.exit(1)
end
