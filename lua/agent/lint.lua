local shell = require("agent.util.shell")

local lint = {}

local CHECKERS = {
	py = { cmd = "python3", args = "-m py_compile" },
	js = { cmd = "node", args = "--check" },
	rb = { cmd = "ruby", args = "-c" },
	sh = { cmd = "bash", args = "-n" },
}

local cached_lua = setmetatable({}, { __mode = "k" })

local function run_cmd(cmd, executor)
	local result = (executor or shell):run(cmd)
	return result.output or "", result.code
end

local function which(cmd, executor)
	local output, code = run_cmd("command -v " .. shell.quote(cmd) .. " 2>/dev/null", executor)
	return code == 0 and output:match("%S") ~= nil
end

local function executable_exists(value, executor)
	if not value or value == "" then return false end
	if value:find("/", 1, true) then
		local file = io.open(value, "r")
		if file then
			file:close()
			return true
		end
		return false
	end
	return which(value, executor)
end

local function lua_can_parse(candidate, executor)
	local probe = "assert(load('local x = 1 ~ 2'))"
	local command = shell.quote(candidate) .. " -e " .. shell.quote(probe) .. " >/dev/null 2>&1"
	local _, code = run_cmd(command, executor)
	return code == 0
end

local function lua_checker(executor)
	local key = executor or shell
	if cached_lua[key] ~= nil then
		return cached_lua[key] or nil
	end

	local candidates = {}
	for _, candidate in ipairs({
		os.getenv("LCA_LUA"),
		os.getenv("LUA"),
		arg and arg[-1] or nil,
	}) do
		if candidate and candidate ~= "" then
			candidates[#candidates + 1] = candidate
		end
	end
	for _, candidate in ipairs({ "lua5.5", "lua5.4", "lua5.3", "lua5.2", "lua5.1", "lua", "luajit" }) do
		candidates[#candidates + 1] = candidate
	end

	local seen = {}
	for _, candidate in ipairs(candidates) do
		if candidate and candidate ~= "" and not seen[candidate] and executable_exists(candidate, executor) then
			seen[candidate] = true
			if lua_can_parse(candidate, executor) then
				cached_lua[key] = candidate
				return candidate
			end
		end
	end

	cached_lua[key] = false
	return nil
end

local function checker_command(ext, file_path, executor)
	if ext == "lua" then
		local lua = lua_checker(executor)
		if not lua then return nil end
		return "LCA_LINT_FILE=" .. shell.quote(file_path) .. " " .. shell.quote(lua) .. " -e " .. shell.quote("assert(loadfile(os.getenv('LCA_LINT_FILE')))") .. " 2>&1"
	end

	local checker = CHECKERS[ext]
	if not checker then return nil end
	if not which(checker.cmd, executor) then return nil end
	return checker.cmd .. " " .. checker.args .. " " .. shell.quote(file_path) .. " 2>&1"
end

function lint.check(file_path, executor)
	local ext = file_path:match("%.([^%.]+)$")
	if not ext then return nil end

	local command = checker_command(ext, file_path, executor)
	if not command then return nil end
	local output, code = run_cmd(command, executor)

	if code == 0 or (output and output:match("^%s*$")) then
		return nil
	end

	return output
end

function lint.check_content(file_path, content, executor)
	local ext = file_path:match("%.([^%.]+)$")
	if not ext then return nil end

	local tmp = os.tmpname() .. "." .. ext
	local f = io.open(tmp, "w")
	if not f then return nil end
	f:write(content)
	f:close()

	local command = checker_command(ext, tmp, executor)
	if not command then
		os.remove(tmp)
		return nil
	end
	local output, code = run_cmd(command, executor)
	os.remove(tmp)

	if code == 0 or (output and output:match("^%s*$")) then
		return nil
	end

	return output
end

return lint
