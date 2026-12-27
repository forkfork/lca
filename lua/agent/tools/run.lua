local shell = require("agent.util.shell")

local run = {}

local MAX_OUTPUT = 20000
local SYNC_TIMEOUT_MS = 120000
local REVIEW_SECONDS = 120
local DEFAULT_JOB_MAX_MS = 3600000

local function truncate_output(output)
	if #output <= MAX_OUTPUT then
		return output, false
	end
	-- Keep early diagnostics and the final verdict. Expand the omitted span
	-- to whole UTF-8 characters so both fragments still fit with the marker.
	local marker = "\n[middle truncated]\n"
	local tail_bytes = 4000
	local head_bytes = MAX_OUTPUT - tail_bytes - #marker
	local first = utf8.offset(output, 0, head_bytes + 1)
	local _, last = utf8.offset(output, 0, #output - tail_bytes)
	return output:sub(1, first - 1) .. marker .. output:sub(last + 1), true
end

local function is_curl_command(command)
	return tostring(command or ""):match("^%s*curl%s") ~= nil
end

local function strip_curl_progress(output)
	output = tostring(output or ""):gsub("\r", "\n")
	local kept = {}
	for line in (output .. "\n"):gmatch("(.-)\n") do
		local is_progress = (line == "" and #kept == 0)
			or line:match("^%s*%% Total%s+%% Received")
			or line:match("^%s*Dload%s+Upload%s+Total%s+Spent")
			or (line:match("^%s*%d+%s+%d+%s+%d+%s+%d+%s+%d+%s+%d+") and line:find("%-%-:%-%-:%-%-"))
		if not is_progress then
			kept[#kept + 1] = line
		end
	end
	local cleaned = table.concat(kept, "\n")
	cleaned = cleaned:gsub("\n\n\n+", "\n\n")
	return cleaned
end

local function broad_git_command_reason(command)
	if command:match("^%s*LCA_ALLOW_BROAD_GIT=1[%s;]") then
		return nil
	end

	local checks = {
		{ "git%s+add%s+%-A[%s;&|)]", "git add -A stages every dirty file" },
		{ "git%s+add%s+%-A$", "git add -A stages every dirty file" },
		{ "git%s+add%s+%-%-all[%s;&|)]", "git add --all stages every dirty file" },
		{ "git%s+add%s+%-%-all$", "git add --all stages every dirty file" },
		{ "git%s+add%s+%-u%s*$", "git add -u stages broad tracked changes" },
		{ "git%s+add%s+%-u%s*[;&|)]", "git add -u stages broad tracked changes" },
		{ "git%s+add%s+%-%-update%s*$", "git add --update stages broad tracked changes" },
		{ "git%s+add%s+%-%-update%s*[;&|)]", "git add --update stages broad tracked changes" },
		{ "git%s+add%s+:/[%s;&|)]", "git add :/ stages the whole repository" },
		{ "git%s+add%s+:/$", "git add :/ stages the whole repository" },
		{ "git%s+commit%s+%-am[%s;&|)]", "git commit -am stages broad tracked changes" },
		{ "git%s+commit%s+%-am$", "git commit -am stages broad tracked changes" },
		{ "git%s+commit%s+%-a%s+%-m", "git commit -a -m stages broad tracked changes" },
		{ "git%s+commit%s+%-%-all[%s;&|)]", "git commit --all stages broad tracked changes" },
		{ "git%s+commit%s+%-%-all$", "git commit --all stages broad tracked changes" },
	}
	for _, check in ipairs(checks) do
		if command:find(check[1]) then
			return check[2]
		end
	end

	local pos = 1
	while true do
		local start_at, end_at = command:find("git%s+add%s+%.", pos)
		if not start_at then
			break
		end
		local next_char = command:sub(end_at + 1, end_at + 1)
		if next_char == "" or next_char:match("[%s;&|)]") then
			return "git add . stages every dirty file under the current directory"
		end
		pos = end_at + 1
	end

	return nil
end

-- Start once under the supervisor so yielding never replays side effects.
local function supervised(args, timeout, yield_ms, context)
	local jobs = require("agent.jobs")
	local cwd = context.cwd
	local review_at
	if not args.timeout and timeout > REVIEW_SECONDS * 1000 then
		review_at = os.time() + REVIEW_SECONDS
	end
	local job, err, reason = jobs.start({ command = args.command, cwd = args.cwd, timeout = timeout },
		{ cwd = cwd, combine_output = true, review_at = review_at })
	-- Only fall back before the supervisor could have launched.
	if reason == "store_unavailable" and args.yield_ms == nil then return nil end
	if not job then
		return nil, { is_error = true, summary = "failed to start", content = tostring(err) }
	end

	local id = job.id
	if yield_ms > 0 then
		job, err, reason = jobs.wait(cwd, id, { timeout_ms = yield_ms, review = true }, context)
	end
	if reason == "cancelled" then
		local stopped, stop_err = jobs.stop(cwd, id)
		if not stopped then
			return nil, { is_error = true, summary = "stop failed", content = id .. ": " .. tostring(stop_err) }
		end
		job = stopped
	end
	if not job or job.supervisor_lost then
		return nil, { is_error = true, summary = "check " .. id,
			content = id .. ": " .. tostring(err or job.state_error) .. ". Use wait before retrying." }
	end
	if job.status == "starting" or job.status == "running" then
		local review = require("agent.tools.wait").track(context.session or context, job)
		return nil, {
			is_error = false, ui_state = "deferred", job = job,
			summary = "running as " .. id,
			content = review or (id .. " running (hard limit " .. timeout .. " ms). Use wait for output and exit status."),
		}
	end
	local file, read_err = io.open(job.stdout, "rb")
	if not file then
		return nil, { is_error = true, summary = "output unavailable", content = id .. ": " .. tostring(read_err) }
	end
	-- Only load the head and tail needed by truncate_output, even if the
	-- command wrote a large log before the initial wait ended.
	local output = file:read(MAX_OUTPUT + 1) or ""
	if #output > MAX_OUTPUT then
		file:seek("end", -4004)
		output = output .. (file:read(4004) or "")
	end
	file:close()
	jobs.remove(cwd, id)
	if reason == "cancelled" then
		return { output = output, cancelled = true, timed_out = true }
	end
	if job.status ~= "exited" and job.status ~= "timed_out" then
		return nil, { is_error = true, summary = job.status, content = job.start_error or job.state_error or job.status }
	end
	return { output = output, code = math.tointeger(job.exit_code), timed_out = job.status == "timed_out" }
end

function run.execute(args, context)
	if not args.command or args.command == "" then
		return {
			is_error = true,
			content = "command is required",
			summary = "missing command",
		}
	end

	local git_reason = broad_git_command_reason(args.command)
	if git_reason then
		return {
			is_error = true,
			content = table.concat({
				"BLOCKED: broad git staging is not allowed through run.",
				"",
				git_reason .. ".",
				"Stage explicit reviewed paths instead, then inspect `git diff --cached --stat` before committing.",
				"If the user explicitly asked to stage everything, rerun with LCA_ALLOW_BROAD_GIT=1.",
			}, "\n"),
			summary = "blocked git command",
		}
	end

	local yield_ms = args.yield_ms or context.foreground_ms
	if yield_ms ~= nil and (type(yield_ms) ~= "number" or yield_ms < 0 or not math.tointeger(yield_ms)) then
		return { is_error = true, summary = "invalid yield", content = "yield_ms must be a nonnegative integer" }
	end
	local timeout_ms = tonumber(args.timeout)
	if args.timeout ~= nil and (not timeout_ms or timeout_ms < 1 or not math.tointeger(timeout_ms)) then
		return { is_error = true, summary = "invalid timeout", content = "timeout must be a positive integer" }
	end
	local executor = context.executor or shell
	local managed = executor == shell and yield_ms ~= nil
	if managed then
		local ceiling = math.tointeger(tonumber(os.getenv("LCA_JOB_MAX_MS")) or DEFAULT_JOB_MAX_MS)
		if not ceiling or ceiling < 1 then ceiling = DEFAULT_JOB_MAX_MS end
		timeout_ms = math.min(timeout_ms or ceiling, ceiling)
	else
		-- Automatic verification and custom executors have no job to resume.
		timeout_ms = timeout_ms or SYNC_TIMEOUT_MS
	end
	local cwd = require("agent.util.path").resolve(args.cwd, context.cwd)

	local result, response
	if managed and (not args.timeout or timeout_ms > yield_ms) then
		result, response = supervised(args, timeout_ms, yield_ms, context)
		if response then return response end
	end
	if not result then
		result = executor:run(args.command, {
			cwd = cwd,
			timeout = timeout_ms,
			progress = context.progress,
			progress_interval_ms = context.progress_interval_ms,
			cancelled = context.cancelled,
		})
	end
	if result.error then
		return { is_error = true, content = "failed to start command: " .. result.error, summary = "failed to start" }
	end
	local output, exit_code, timed_out = result.output, result.code, result.timed_out
	if is_curl_command(args.command) then
		output = strip_curl_progress(output)
	end
	local truncated
	output, truncated = truncate_output(output)

	if timed_out then
		if result.cancelled then
			output = output .. "\n[cancelled by user]"
			return {
				is_error = true,
				content = output,
				summary = "cancelled",
			}
		end
		output = output .. "\n[killed: exceeded " .. math.floor(timeout_ms / 1000) .. "s timeout]"
		return {
			is_error = true,
			content = output,
			summary = "timed out after " .. math.floor(timeout_ms / 1000) .. "s",
		}
	end

	local summary = "exit " .. tostring(exit_code or 1)
	if truncated then
		summary = summary .. ", truncated"
	end
	if output == "" then
		output = "(no output)"
	end

	return {
		is_error = (exit_code ~= 0),
		content = output,
		summary = summary,
	}
end

run._strip_curl_progress = strip_curl_progress

return run
