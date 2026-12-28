local jobs = require("agent.jobs")
local job_args = require("agent.tools.job_args")
local wait = {}
local uv = require("luv")

local function active(job)
	return not job.supervisor_lost and (job.status == "starting" or job.status == "running")
end

local function status(job)
	local text = job.id .. " " .. job.status
	if job.exit_code then text = text .. " exit " .. tostring(math.tointeger(job.exit_code)) end
	local detail = job.start_error or job.state_error
	return detail and (text .. " " .. detail) or text
end

local function progress(job)
	local now = os.time()
	local bytes, last = 0, 0
	for _, path in ipairs({ job.stdout, job.stderr }) do
		local stat = uv.fs_stat(path)
		if stat and stat.size > 0 then
			bytes = bytes + stat.size
			last = math.max(last, stat.mtime.sec)
		end
	end
	local activity = bytes == 0 and "no output"
		or string.format("%d bytes, last output %ds ago", bytes, math.max(0, now - last))
	local elapsed = math.max(0, now - (jobs.parse_iso(job.started_at) or now))
	return string.format("%ds (%s)", elapsed, activity), bytes
end

function wait.track(session, job)
	if not session then return end
	session.pending_jobs = session.pending_jobs or {}
	local pending = session.pending_jobs
	if not active(job) then
		pending[job.id] = nil
		return
	end
	if not jobs.review_due(job, session) then
		pending[job.id] = pending[job.id] or true
		return
	end
	pending[job.id] = "reviewed"
	local activity, bytes = progress(job)
	return string.format("%s still running after %s. Use wait to continue, wait with tail to inspect, or stop. Hard limit %d ms.",
		job.id, activity, job.timeout), bytes
end

-- Only report transitions for jobs this session is awaiting. Notifications
-- do not consume output or cause another provider request.
local function observe(trace, source, id, job)
	trace("job_observation", { source = source, job = {
		id = id, status = job and job.status or "unknown",
		exit_code = job and job.exit_code, signal = job and job.signal,
	} })
end

function wait.snapshot(session, trace)
	for id in pairs(session.pending_jobs or {}) do
		if job_args.valid_id(id) then
			observe(trace, "turn_end", id, jobs.snapshot(session.cwd, id))
		end
	end
end

function wait.notices(session, trace)
	local notices = {}
	for id in pairs(session.pending_jobs or {}) do
		local job = job_args.valid_id(id) and jobs.status(session.cwd, id)
		if not job or not active(job) then
			session.pending_jobs[id] = nil
			if trace then observe(trace, "notice", id, job) end
			if job then notices[#notices + 1] = status(job) .. ". Use wait for output." end
		else
			local review = wait.track(session, job)
			if review then notices[#notices + 1] = review end
		end
	end
	table.sort(notices)
	return notices
end

local function failure(message)
	return { is_error = true, summary = "wait failed", content = message }
end

function wait.execute(args, context)
	local ids = args.ids or { args.id }
	if (args.ids and args.id) or type(ids) ~= "table" or #ids < 1 or #ids > 10 then
		return failure("Supply id or an array of 1 to 10 ids.")
	end
	for _, id in ipairs(ids) do
		if not job_args.valid_id(id) then return failure("Expected a job id or name.") end
	end
	local inspect = args.tail or args.search
	if args.tail and args.search then
		return failure("Choose either tail or search. Use separate wait calls for both.")
	end
	if inspect and #ids > 1 then
		return failure("Use one wait call per job for tail or search, or omit both to wait for the first completion.")
	end
	local ms = args.yield_ms or (inspect and 0 or 30000)
	if type(ms) ~= "number" or ms < 0 or not math.tointeger(ms) then return failure("Invalid yield_ms") end
	local job, err = jobs.wait(context.cwd, ids, { timeout_ms = ms, review = true }, context)
	if not job then return failure(err) end
	local session = context.session or context
	local review, output_bytes = wait.track(session, job)
	session.job_offsets = session.job_offsets or {}
	local previous = session.job_offsets[job.id] or {}
	local offsets = {}
	local lines = { status(job) }
	if active(job) and not review then
		local activity
		activity, output_bytes = progress(job)
		lines[1] = lines[1] .. " " .. activity
	end
	if review then
		lines[#lines + 1] = review
	elseif #ids > 1 and active(job) then
		lines[#lines + 1] = "Wait elapsed. Still running: " .. table.concat(ids, ", ")
	end
	for _, stream in ipairs(job.combined and { "stdout" } or { "stdout", "stderr" }) do
		local opts = { stream = stream, search = args.search, tail = args.tail }
		if not inspect then opts.offset = previous[stream] or 0 end
		local output, read_err, offset, more = jobs.output(context.cwd, job.id, opts)
		if not output then return failure(read_err) end
		offsets[stream] = offset
		if more then lines[#lines + 1] = "More output available. Repeat wait." end
		if output ~= "" then
			lines[#lines + 1] = (job.combined and "" or stream .. ":\n") .. output
		end
	end
	if not inspect then session.job_offsets[job.id] = offsets end
	return { is_error = false, job = job, output_bytes = output_bytes, summary = lines[1], content = table.concat(lines, "\n") }
end

return wait
