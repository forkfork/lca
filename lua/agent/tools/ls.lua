local path = require("agent.util.path")
local shell = require("agent.util.shell")

local ls = {}

function ls.command(args, context)
	local target = path.resolve((args and args.path) or ".", (context and context.cwd) or ".")
	return "ls -1 " .. shell.quote(target) .. " 2>/dev/null"
end

function ls.execute(args, context)
	local target = path.resolve(args.path or ".", context.cwd)
	local command = ls.command(args, context)
	local ok, output = pcall(shell.capture, command, context.executor)
	if not ok then
		local exists = (context.executor or shell):run("test -e " .. shell.quote(target))
		if exists.code ~= 0 then
			return {
				is_error = false,
				content = target .. " does not exist",
				summary = "missing",
			}
		end
		return {
			is_error = true,
			content = tostring(output),
			summary = "failed",
		}
	end

	local count = 0
	for _ in output:gmatch("[^\n]+") do
		count = count + 1
	end

	return {
		is_error = false,
		content = output ~= "" and output or "(empty directory)",
		summary = tostring(count) .. " entries",
	}
end

return ls
