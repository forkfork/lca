#!/usr/bin/env lua

local script_dir = arg[0]:match("^(.*)/[^/]+$") or "."
local project_dir = script_dir .. "/.."
package.path = project_dir .. "/lua/?.lua;" .. project_dir .. "/lua/?/init.lua;" .. project_dir .. "/lua/?/?.lua;" .. package.path
pcall(require, "luarocks.loader")

local job_output = require("agent.tools.job_output")
local job_start = require("agent.tools.job_start")
local job_status = require("agent.tools.job_status")
local job_stop = require("agent.tools.job_stop")
local job_wait = require("agent.tools.job_wait")
local commands = require("agent.commands")
local jobs = require("agent.jobs")
local shell = require("agent.util.shell")

local passed = 0
local failed = 0

local function green(s) return "\27[32m" .. s .. "\27[0m" end
local function red(s) return "\27[31m" .. s .. "\27[0m" end
local function dim(s) return "\27[2m" .. s .. "\27[0m" end

local function test(name, fn)
	io.write("  " .. name .. " ")
	io.flush()
	local ok, err = pcall(fn)
	if ok then
		passed = passed + 1
		io.write(green("PASS") .. "\n")
	else
		failed = failed + 1
		io.write(red("FAIL") .. " (" .. tostring(err):sub(1, 160) .. ")\n")
	end
end

local function wait_for(cwd, id, wanted, timeout_s)
	local deadline = os.time() + timeout_s
	while os.time() <= deadline do
		local job = jobs.status(cwd, id)
		if job and job.status == wanted then
			return job
		end
		os.execute("sleep 0.1")
	end
	error("timed out waiting for " .. id .. " to become " .. wanted)
end

local function extract_id(result)
	return result.content:match("started%s+(job_%d+)")
end

local tmp_dir = "/tmp/lca_jobs_test_" .. tostring(os.time()) .. "_" .. tostring(math.random(1000000))
os.execute("rm -rf " .. shell.quote(tmp_dir))
os.execute("mkdir -p " .. shell.quote(tmp_dir))

io.write("\n" .. dim("═══ Job Tool Tests ═══") .. "\n\n")

test("supervisor uses the running Lua with literal paths and inherited environment", function()
	local uv = require("luv")
	local base = tmp_dir .. "/store ' with spaces"
	local work = base .. "/work"
	assert(uv.fs_mkdir(base, 448))
	assert(uv.fs_mkdir(work, 448))
	assert(uv.fs_symlink("/bin/sh", base .. "/sh"))
	local path = os.getenv("PATH")
	uv.os_setenv("PATH", base)
	local ok, job, err = pcall(jobs.start, { command = 'printf "%s" "$PWD:$PATH"', cwd = work }, {cwd = base})
	uv.os_setenv("PATH", path)
	assert(ok and job, tostring(err or job))
	local finished = wait_for(base, job.id, "exited", 5)
	local file = assert(io.open(finished.stdout))
	local output = file:read("*a")
	file:close()
	assert(finished.exit_code == 0 and output == work .. ":" .. base, output)
end)

test("job_start records output and exit status", function()
	local result = job_start.execute({
		command = "printf 'one\\ntwo\\n'; printf 'warn\\n' >&2",
	}, { cwd = tmp_dir })
	if result.is_error then error(result.content) end
	local id = extract_id(result)
	if not id then error("missing job id in result") end

	local job = wait_for(tmp_dir, id, "exited", 5)
	if job.exit_code ~= 0 then
		error("unexpected exit code: " .. tostring(job.exit_code))
	end

	local out = job_output.execute({ id = id, tail = 1 }, { cwd = tmp_dir })
	if out.is_error then error(out.content) end
	if not out.content:find("two", 1, true) then
		error("tail did not include stdout")
	end

	local err = job_output.execute({ id = id, stream = "stderr", search = "warn" }, { cwd = tmp_dir })
	if err.is_error then error(err.content) end
	if not err.content:find("warn", 1, true) then
		error("search did not include stderr match")
	end
end)

test("persisted names work through tools and slash commands", function()
	local cwd = tmp_dir .. "/named"
	os.execute("mkdir -p " .. shell.quote(cwd))
	local context = { cwd = cwd }
	local result = job_start.execute({ command = "printf named-output" }, context)
	assert(not result.is_error, result.content)
	local id, name = result.job.id, result.job.name
	assert(id == "job_1" and name == "pending-a-vibe-1")
	assert(result.content:find(name, 1, true) and result.summary:find(name, 1, true))
	local waited = job_wait.execute({ id = name, timeout_ms = 5000 }, context)
	assert(not waited.is_error, waited.content)
	assert(jobs.load(cwd, id).name == name)
	assert(jobs.list(cwd)[1].name == name)
	local reloaded = dofile(project_dir .. "/lua/agent/jobs.lua")
	assert(reloaded.status(cwd, name).id == id)
	assert(not job_status.execute({ id = name }, context).is_error)
	local output = job_output.execute({ id = name }, context)
	assert(not output.is_error and output.content:find("named-output", 1, true))
	assert(not job_stop.execute({ id = name }, context).is_error)
	local seen = {}
	local ui = {
		block = function(text) seen[#seen + 1] = text end,
		muted = function(text) seen[#seen + 1] = text end,
		error = function(text) error(text) end,
	}
	for _, command in ipairs({ "/jobs --all", "/job " .. name,
		"/job-output " .. name .. " 5", "/job-wait " .. name .. " 10",
		"/job-stop " .. name }) do
		commands.dispatch(command, context, ui)
	end
	assert(table.concat(seen, "\n"):find(name, 1, true))
	assert(not jobs.status(cwd, "wrong-phrase-1"), "must not resolve by suffix")
	assert(job_status.execute({ id = "../pending-a-vibe-1" }, context).is_error)
	assert(jobs.remove(cwd, name))
	assert(not jobs.load(cwd, id) and #jobs.list(cwd) == 0)
	local next_job = assert(jobs.start({ command = "sleep 30" }, context))
	assert(next_job.id == "job_2" and next_job.name == "approved-ish-2")
	local stopped = job_stop.execute({ id = next_job.name }, context)
	assert(not stopped.is_error, stopped.content)
	assert(jobs.load(cwd, next_job.id).status == "stopped")
end)

test("job_status reports running job", function()
	local result = job_start.execute({
		command = "sleep 30",
	}, { cwd = tmp_dir })
	if result.is_error then error(result.content) end
	local id = extract_id(result)
	wait_for(tmp_dir, id, "running", 5)
	if #jobs.running(tmp_dir) ~= 1 then
		error("running job list did not include active job")
	end

	local status = job_status.execute({ id = id }, { cwd = tmp_dir })
	if status.is_error then error(status.content) end
	if not status.content:find("status: running", 1, true) then
		error("status output did not show running")
	end

	local stopped = job_stop.execute({ id = id }, { cwd = tmp_dir })
	if stopped.is_error then error(stopped.content) end
	if stopped.summary ~= "stopped" then
		error("unexpected stop summary: " .. tostring(stopped.summary))
	end
end)

test("job timeout marks timed_out", function()
	local result = job_start.execute({
		command = "sleep 10",
		timeout = 200,
	}, { cwd = tmp_dir })
	if result.is_error then error(result.content) end
	local id = extract_id(result)
	wait_for(tmp_dir, id, "timed_out", 5)
end)

test("job_wait returns completed job output", function()
	local result = job_start.execute({
		command = "printf 'done\\n'",
	}, { cwd = tmp_dir })
	if result.is_error then error(result.content) end
	local id = extract_id(result)

	local waited = job_wait.execute({ id = id, timeout = 3000, tail = 5 }, { cwd = tmp_dir })
	if waited.is_error then error(waited.content) end
	if waited.summary ~= "exited" then
		error("unexpected wait summary: " .. tostring(waited.summary))
	end
	if not waited.content:find("done", 1, true) then
		error("wait output did not include tail")
	end
end)

test("job_wait pumps UI and cancels waiting without stopping the job", function()
	local started = job_start.execute({ command = "sleep 30" }, { cwd = tmp_dir })
	assert(not started.is_error, started.content)
	local id = assert(extract_id(started))
	wait_for(tmp_dir, id, "running", 5)
	local pumps = 0
	local uv = require("luv")
	local before = uv.hrtime()
	local waited = job_wait.execute({ id = id, timeout_ms = 1200 }, {
		cwd = tmp_dir,
		on_wait = function() pumps = pumps + 1 end,
		cancelled = function() return pumps >= 3 end,
	})
	local elapsed_ms = (uv.hrtime() - before) / 1000000
	local status = jobs.status(tmp_dir, id)
	job_stop.execute({ id = id }, { cwd = tmp_dir })
	assert(pumps >= 3, "wait must service the UI while polling")
	assert(waited.is_error and waited.summary == "cancelled", "wait must report cancellation")
	assert(elapsed_ms < 1000, "cancellation must interrupt the wait deadline")
	assert(status.status == "running", "cancelling the wait must preserve the durable job")
end)

test("job_wait tails include stderr unless a stream is selected", function()
	local started = job_start.execute({ command = "printf 'normal-output'; printf 'error-detail' >&2; exit 7" }, { cwd = tmp_dir })
	assert(not started.is_error, started.content)
	local id = assert(extract_id(started))
	local waited = job_wait.execute({ id = id, timeout_ms = 3000, tail = 5 }, { cwd = tmp_dir })
	assert(waited.content:find("exit_code: 7", 1, true), "missing exit code")
	assert(waited.content:find("stdout:\nnormal-output", 1, true), "missing labeled stdout")
	assert(waited.content:find("stderr:\nerror-detail", 1, true), "missing labeled stderr")
	local selected = job_wait.execute({ id = id, tail = 5, stream = "stdout" }, { cwd = tmp_dir })
	assert(not selected.content:find("stderr:\nerror-detail", 1, true), "explicit stdout must exclude stderr")
end)

test("large commands stay on disk rather than filling tool results", function()
	local command = "printf compact-output # " .. string.rep("large-script ", 900)
	local started = job_start.execute({ command = command }, { cwd = tmp_dir })
	assert(not started.is_error, started.content)
	local id = assert(extract_id(started))
	assert(#started.content < 1000, "start echoed the full script")
	local waited = job_wait.execute({ id = id, timeout_ms = 3000 }, { cwd = tmp_dir })
	assert(waited.summary == "exited", waited.content)
	assert(#waited.content < 600 and waited.content:find("compact%-output"))
	assert(#job_status.execute({ id = id }, { cwd = tmp_dir }).content < 1000)
	assert(jobs.load(tmp_dir, id).command == command, "full command must remain inspectable")
end)

test("wait cursors drain both streams without repeats after failure", function()
	local started = job_start.execute({ command = "printf abcdef; printf uvwxyz >&2; exit 7" }, { cwd = tmp_dir })
	local id = assert(extract_id(started))
	local first = job_wait.execute({ id = id, timeout_ms = 3000, limit = 3 }, { cwd = tmp_dir })
	assert(first.content:find("exit_code: 7", 1, true))
	assert(first.content:find("stdout:\nabc", 1, true) and first.content:find("stderr:\nuvw", 1, true))
	local out = assert(tonumber(first.content:match("stdout_offset: (%d+)")))
	local err = assert(tonumber(first.content:match("stderr_offset: (%d+)")))
	assert(out == 3 and err == 3)
	assert(first.content:find("stdout_more: true", 1, true) and first.content:find("stderr_more: true", 1, true))
	local second = job_wait.execute({ id = id, stdout_offset = out, stderr_offset = err, limit = 3 }, { cwd = tmp_dir })
	assert(second.content:find("stdout:\ndef", 1, true) and second.content:find("stderr:\nxyz", 1, true))
	assert(not second.content:find("stdout:\nabc", 1, true))
	local empty = job_wait.execute({ id = id, stdout_offset = 6, stderr_offset = 6 }, { cwd = tmp_dir })
	assert(not empty.content:find("stdout:\n", 1, true) and not empty.content:find("stderr:\n", 1, true))
	assert(empty.content:find("wait_reason: completed", 1, true))
	assert(empty.content:find("stdout_more: false", 1, true))
	local output = job_output.execute({ id = id, offset = 3, limit = 3 }, { cwd = tmp_dir })
	assert(output.content:find("exit_code: 7", 1, true) and output.content:find("next_offset: 6", 1, true))
end)

test("default wait waits past one second and includes output", function()
	local started = job_start.execute({ command = "sleep 1.2; printf finished-default" }, { cwd = tmp_dir })
	local waited = job_wait.execute({ id = assert(extract_id(started)) }, { cwd = tmp_dir })
	assert(waited.summary == "exited", waited.content)
	assert(waited.content:find("stdout:\nfinished-default", 1, true))
end)

test("zero deadline reports running and invalid stream fails before waiting", function()
	local started = job_start.execute({ command = "sleep 30" }, { cwd = tmp_dir })
	local id = assert(extract_id(started))
	wait_for(tmp_dir, id, "running", 5)
	local waited = job_wait.execute({ id = id, timeout_ms = 0 }, { cwd = tmp_dir })
	local invalid = job_wait.execute({ id = id, stream = "invalid" }, {
		cwd = tmp_dir, on_wait = function() error("invalid stream must fail before polling") end,
	})
	job_stop.execute({ id = id }, { cwd = tmp_dir })
	assert(waited.summary == "running" and waited.content:find("wait_reason: deadline", 1, true))
	assert(invalid.is_error and invalid.summary == "invalid stream")
end)

test("wait reports missing output instead of silently hiding it", function()
	local started = job_start.execute({ command = "true" }, { cwd = tmp_dir })
	local id = assert(extract_id(started))
	local job = wait_for(tmp_dir, id, "exited", 5)
	assert(os.remove(job.stderr))
	local waited = job_wait.execute({ id = id }, { cwd = tmp_dir })
	assert(waited.is_error and waited.content:find("missing output file", 1, true))
end)

test("incremental reads enforce byte limit even for oversized requests", function()
	local started = job_start.execute({ command = "head -c 25000 /dev/zero | tr '\\0' x" }, { cwd = tmp_dir })
	local id = assert(extract_id(started))
	wait_for(tmp_dir, id, "exited", 5)
	local output, err, offset = jobs.output(tmp_dir, id, { offset = 0, limit = 1000000 })
	assert(output, err)
	assert(#output == 20000 and offset == 20000)
	local rest = jobs.output(tmp_dir, id, { offset = offset })
	assert(#rest == 5000)
end)

test("tails stay bounded and retain failure diagnostics after huge lines", function()
	local started = job_start.execute({ command = "head -c 90000 /dev/zero | tr '\\0' x; printf '\\nFINAL FAILURE\\n'; exit 7" }, { cwd = tmp_dir })
	local id = assert(extract_id(started))
	wait_for(tmp_dir, id, "exited", 5)
	for _,lines in ipairs({2, 1000000}) do
		local output = assert(jobs.output(tmp_dir, id, {tail=lines}))
		assert(#output <= 20000, "tail bypassed output byte limit")
		assert(output:find("FINAL FAILURE", 1, true), "tail lost final diagnostic")
		assert(output:find("[earlier output omitted]", 1, true), "truncation was not disclosed")
	end
	local waited = job_wait.execute({id=id, tail=2}, {cwd=tmp_dir})
	assert(not waited.is_error and waited.content:find("exit_code: 7", 1, true))
	assert(#waited.content < 21000 and waited.content:find("FINAL FAILURE", 1, true))
	assert(jobs.output(tmp_dir, id, {tail=1}) == "FINAL FAILURE", "complete last line needs no truncation marker")
	local offset = 0
	repeat
		local body, err, next_offset, more = jobs.output(tmp_dir, id, {offset=offset})
		assert(body, err); offset = next_offset
		if not more then break end
	until false
	assert(offset == 90015, "bounded tail must not truncate the stored log")
end)

test("supervisor launch failure is recorded in the caller store", function()
	local uv = require("luv")
	local caller = tmp_dir .. "/failed-caller"
	local app = tmp_dir .. "/failed-app"
	os.execute("mkdir -p " .. shell.quote(caller) .. " " .. shell.quote(app))
	local original = uv.spawn
	uv.spawn = function() return nil, "injected spawn failure" end
	local ok, job, err = pcall(jobs.start, { command = "true", cwd = app }, { cwd = caller })
	uv.spawn = original
	assert(ok, job)
	assert(not job and err:find("injected spawn failure", 1, true))
	local recorded = assert(jobs.load(caller, "job_1"))
	assert(recorded.status == "failed_to_start" and recorded.start_error == "injected spawn failure")
	assert(not jobs.load(app, "job_1"), "failure must not create a conflicting job record")
end)

test("job tools resolve jobs started in another cwd", function()
	local caller_dir = tmp_dir .. "/caller"
	local app_dir = tmp_dir .. "/app"
	os.execute("mkdir -p " .. shell.quote(caller_dir) .. " " .. shell.quote(app_dir))

	local result = job_start.execute({
		command = "printf 'cross-cwd\\n'; sleep 30",
		cwd = app_dir,
	}, { cwd = caller_dir })
	if result.is_error then error(result.content) end
	local id = extract_id(result)
	wait_for(caller_dir, id, "running", 5)

	local status = job_status.execute({ id = id }, { cwd = caller_dir })
	if status.is_error then error(status.content) end
	if not status.content:find("cwd: " .. app_dir, 1, true) then
		error("status did not resolve original job cwd")
	end

	local output = job_output.execute({ id = id, tail = 1 }, { cwd = caller_dir })
	if output.is_error then error(output.content) end
	if not output.content:find("cross%-cwd") then
		error("output did not resolve cross-cwd job")
	end

	local stopped = job_stop.execute({ id = id }, { cwd = caller_dir })
	if stopped.is_error then error(stopped.content) end
	if stopped.summary ~= "stopped" then
		error("unexpected stop summary: " .. tostring(stopped.summary))
	end

	local waited = job_wait.execute({ id = id, timeout = 1000 }, { cwd = caller_dir })
	if waited.is_error then error(waited.content) end
	if waited.summary ~= "stopped" then
		error("wait did not resolve stopped cross-cwd job")
	end
end)

test("job ids stay in caller namespace when process cwd differs", function()
	local caller_dir = tmp_dir .. "/caller-namespace"
	local app_dir = tmp_dir .. "/app-namespace"
	os.execute("mkdir -p " .. shell.quote(caller_dir) .. " " .. shell.quote(app_dir))

	local first = job_start.execute({
		command = "sleep 30",
		cwd = app_dir,
	}, { cwd = caller_dir })
	if first.is_error then error(first.content) end
	local first_id = extract_id(first)
	wait_for(caller_dir, first_id, "running", 5)

	local second = job_start.execute({
		command = "sleep 30",
		cwd = app_dir,
	}, { cwd = caller_dir })
	if second.is_error then error(second.content) end
	local second_id = extract_id(second)
	wait_for(caller_dir, second_id, "running", 5)

	if first_id ~= "job_1" or second_id ~= "job_2" then
		error("expected caller-scoped ids job_1/job_2, got " .. tostring(first_id) .. "/" .. tostring(second_id))
	end

	local visible = jobs.visible(caller_dir)
	local seen = {}
	for _, job in ipairs(visible) do
		seen[job.id] = true
	end
	if not seen[first_id] or not seen[second_id] then
		error("caller /jobs should show both cross-cwd running jobs")
	end

	local status_from_app = job_status.execute({ id = second_id, cwd = app_dir }, { cwd = caller_dir })
	if status_from_app.is_error then
		error(status_from_app.content)
	end

	job_stop.execute({ id = first_id }, { cwd = caller_dir })
	job_stop.execute({ id = second_id }, { cwd = caller_dir })
end)

test("job tools reject numeric ids as invalid arguments", function()
	local waited = job_wait.execute({ id = 1.0, timeout = 1000 }, { cwd = tmp_dir })
	if not waited.is_error then
		error("numeric id should be rejected")
	end
	if waited.summary ~= "invalid id" then
		error("unexpected summary: " .. tostring(waited.summary))
	end
	if not waited.content:find("job_1", 1, true) or not waited.content:find("timeout", 1, true) then
		error("invalid id message should steer toward job id and timeout")
	end

	local status = job_status.execute({ id = 1.0 }, { cwd = tmp_dir })
	if not status.is_error or status.summary ~= "invalid id" then
		error("job_status should reject numeric id")
	end
end)

test("job slash commands inspect and stop jobs without model", function()
	local result = job_start.execute({
		command = "sleep 30",
	}, { cwd = tmp_dir })
	if result.is_error then error(result.content) end
	local id = extract_id(result)
	wait_for(tmp_dir, id, "running", 5)

	local seen = {}
	local fake_ui = {
		block = function(text) seen[#seen + 1] = text end,
		muted = function(text) seen[#seen + 1] = text end,
		error = function(text) error(text) end,
	}
	local session = { cwd = tmp_dir }

	commands.dispatch("/jobs", session, fake_ui)
	commands.dispatch("/job " .. id, session, fake_ui)
	commands.dispatch("/job-stop " .. id, session, fake_ui)

	local body = table.concat(seen, "\n")
	if not body:find(id, 1, true) then
		error("slash commands did not include job id")
	end
	if not body:find("running", 1, true) then
		error("slash commands did not show running status")
	end
	if not body:find("stopped", 1, true) then
		error("slash commands did not stop job")
	end
end)

test("job slash commands default to single visible job", function()
	local result = job_start.execute({
		command = "printf 'single\\n'; sleep 30",
	}, { cwd = tmp_dir })
	if result.is_error then error(result.content) end
	local id = extract_id(result)
	wait_for(tmp_dir, id, "running", 5)

	local seen = {}
	local fake_ui = {
		block = function(text) seen[#seen + 1] = text end,
		muted = function(text) seen[#seen + 1] = text end,
		error = function(text) error(text) end,
	}
	local session = { cwd = tmp_dir }

	commands.dispatch("/job", session, fake_ui)
	commands.dispatch("/job-output 5", session, fake_ui)
	commands.dispatch("/job-wait 10", session, fake_ui)
	commands.dispatch("/job-stop", session, fake_ui)

	local body = table.concat(seen, "\n")
	if not body:find(id, 1, true) then
		error("default job id was not used")
	end
	if not body:find("single", 1, true) then
		error("default job output was not shown")
	end
	if not body:find("stopped", 1, true) then
		error("default job stop did not run")
	end
end)

test("job slash commands require id when multiple jobs visible", function()
	local first = job_start.execute({ command = "sleep 30" }, { cwd = tmp_dir })
	if first.is_error then error(first.content) end
	local first_id = extract_id(first)
	wait_for(tmp_dir, first_id, "running", 5)
	local second = job_start.execute({ command = "sleep 30" }, { cwd = tmp_dir })
	if second.is_error then error(second.content) end
	local second_id = extract_id(second)
	wait_for(tmp_dir, second_id, "running", 5)

	local seen_error
	local fake_ui = {
		block = function() end,
		muted = function() end,
		error = function(text) seen_error = text end,
	}
	commands.dispatch("/job-output 5", { cwd = tmp_dir }, fake_ui)
	if not seen_error or not seen_error:find("usage: /job-output <id>", 1, true) then
		error("missing ambiguous job usage error")
	end
	job_stop.execute({ id = first_id }, { cwd = tmp_dir })
	job_stop.execute({ id = second_id }, { cwd = tmp_dir })
end)

test("job prune keeps running and recent finished jobs", function()
	local now = os.time()
	local old_time = os.date("!%Y-%m-%dT%H:%M:%SZ", now - (2 * 3600))
	local recent_time = os.date("!%Y-%m-%dT%H:%M:%SZ", now - 60)
	local running_result = job_start.execute({
		command = "sleep 30",
	}, { cwd = tmp_dir })
	if running_result.is_error then error(running_result.content) end
	local running_id = extract_id(running_result)
	wait_for(tmp_dir, running_id, "running", 5)

	local old = {
		id = "job_old",
		command = "true",
		cwd = tmp_dir,
		started_at = old_time,
		finished_at = old_time,
		status = "exited",
		exit_code = 0,
		stdout = tmp_dir .. "/.lca/jobs/job_old/stdout.log",
		stderr = tmp_dir .. "/.lca/jobs/job_old/stderr.log",
	}
	local recent = {
		id = "job_recent",
		command = "true",
		cwd = tmp_dir,
		started_at = recent_time,
		finished_at = recent_time,
		status = "exited",
		exit_code = 0,
		stdout = tmp_dir .. "/.lca/jobs/job_recent/stdout.log",
		stderr = tmp_dir .. "/.lca/jobs/job_recent/stderr.log",
	}
	jobs.save(tmp_dir, old)
	jobs.save(tmp_dir, recent)

	local pruned = jobs.prune(tmp_dir, { now = now })
	if pruned.count ~= 1 or pruned.pruned[1] ~= "job_old" then
		error("unexpected prune result")
	end
	if jobs.load(tmp_dir, "job_old") then
		error("old job still exists")
	end
	if not jobs.load(tmp_dir, "job_recent") then
		error("recent job was pruned")
	end
	if not jobs.load(tmp_dir, running_id) then
		error("live running job was pruned")
	end
	job_stop.execute({ id = running_id }, { cwd = tmp_dir })
end)

test("job-prune slash command reports cleanup", function()
	local now = os.time()
	local old_time = os.date("!%Y-%m-%dT%H:%M:%SZ", now - (10 * 86400))
	local old = {
		id = "job_slash_old",
		command = "true",
		cwd = tmp_dir,
		started_at = old_time,
		finished_at = old_time,
		status = "exited",
		exit_code = 0,
		stdout = tmp_dir .. "/.lca/jobs/job_slash_old/stdout.log",
		stderr = tmp_dir .. "/.lca/jobs/job_slash_old/stderr.log",
	}
	jobs.save(tmp_dir, old)

	local seen = {}
	local fake_ui = {
		block = function(text) seen[#seen + 1] = text end,
		muted = function(text) seen[#seen + 1] = text end,
		error = function(text) error(text) end,
	}
	commands.dispatch("/job-prune 7", { cwd = tmp_dir }, fake_ui)
	local body = table.concat(seen, "\n")
	if not body:find("pruned 1 jobs", 1, true) then
		error("slash prune did not report cleanup")
	end
end)

test("job prune accepts explicit day threshold", function()
	local now = os.time()
	jobs.save(tmp_dir, {
		id = "job_days_recent",
		command = "true",
		cwd = tmp_dir,
		started_at = os.date("!%Y-%m-%dT%H:%M:%SZ", now - (2 * 3600)),
		finished_at = os.date("!%Y-%m-%dT%H:%M:%SZ", now - (2 * 3600)),
		status = "exited",
		exit_code = 0,
		stdout = tmp_dir .. "/.lca/jobs/job_days_recent/stdout.log",
		stderr = tmp_dir .. "/.lca/jobs/job_days_recent/stderr.log",
	})

	local pruned = jobs.prune(tmp_dir, { days = 7, min_finished = 0, now = now })
	if pruned.count ~= 0 then
		error("explicit days threshold should preserve 2h-old job")
	end
	if not jobs.load(tmp_dir, "job_days_recent") then
		error("job was pruned despite explicit day threshold")
	end
end)

test("job display summarizes background command", function()
	local job = {
		id = "job_display",
		command = 'python3 -c \'HTTPServer(("127.0.0.1", 8001), Handler).serve_forever()\'',
		status = "running",
		started_at = os.date("!%Y-%m-%dT%H:%M:%SZ", os.time() - 90),
		pid = 123,
	}
	local display = jobs.display(job, os.time())
	if display.label ~= "python http server" then
		error("unexpected label: " .. tostring(display.label))
	end
	if display.port ~= ":8001" then
		error("unexpected port: " .. tostring(display.port))
	end
	if display.age ~= "1m" then
		error("unexpected age: " .. tostring(display.age))
	end
end)

test("job display detects python module http server port", function()
	local job = {
		id = "job_module_server",
		command = "python3 -m http.server 8002 --bind 127.0.0.1",
		status = "running",
		started_at = os.date("!%Y-%m-%dT%H:%M:%SZ", os.time()),
	}
	local display = jobs.display(job, os.time())
	if display.port ~= ":8002" then
		error("unexpected port: " .. tostring(display.port))
	end
	if display.label ~= "python http server" then
		error("unexpected label: " .. tostring(display.label))
	end
end)

test("job_start defaults to no timeout and reports it", function()
	local result = job_start.execute({
		command = "printf 'quick\\n'",
	}, { cwd = tmp_dir })
	if result.is_error then error(result.content) end
	if not result.content:find("timeout: none", 1, true) then
		error("job_start did not report timeout none")
	end
	local id = extract_id(result)
	local job = wait_for(tmp_dir, id, "exited", 5)
	if job.timeout ~= nil then
		error("job unexpectedly had timeout")
	end
end)

test("job display shows explicit timeout", function()
	local job = {
		id = "job_timeout_display",
		command = "sleep 10",
		status = "running",
		started_at = os.date("!%Y-%m-%dT%H:%M:%SZ", os.time()),
		timeout = 120000,
	}
	local display = jobs.display(job, os.time())
	if display.timeout ~= "2m" then
		error("unexpected timeout display: " .. tostring(display.timeout))
	end
end)

test("jobs visible hides finished jobs when running jobs exist", function()
	local now = os.time()
	local old_time = os.date("!%Y-%m-%dT%H:%M:%SZ", now - 120)
	local running_result = job_start.execute({
		command = "sleep 30",
	}, { cwd = tmp_dir })
	if running_result.is_error then error(running_result.content) end
	local running_id = extract_id(running_result)
	wait_for(tmp_dir, running_id, "running", 5)

	jobs.save(tmp_dir, {
		id = "job_hidden_finished",
		command = "true",
		cwd = tmp_dir,
		started_at = old_time,
		finished_at = old_time,
		status = "exited",
		exit_code = 0,
		stdout = tmp_dir .. "/.lca/jobs/job_hidden_finished/stdout.log",
		stderr = tmp_dir .. "/.lca/jobs/job_hidden_finished/stderr.log",
	})

	local visible = jobs.visible(tmp_dir)
	if #visible ~= 1 or visible[1].id ~= running_id then
		error("default visible jobs should include only running job")
	end
	local all = jobs.visible(tmp_dir, { all = true })
	local saw_finished = false
	for _, job in ipairs(all) do
		if job.id == "job_hidden_finished" then
			saw_finished = true
		end
	end
	if not saw_finished then
		error("--all visible jobs did not include finished job")
	end
	job_stop.execute({ id = running_id }, { cwd = tmp_dir })
end)

test("jobs visible hides stale finished jobs by default", function()
	local now = os.time()
	jobs.save(tmp_dir, {
		id = "job_stale_finished",
		command = "true",
		cwd = tmp_dir,
		started_at = os.date("!%Y-%m-%dT%H:%M:%SZ", now - 3600),
		finished_at = os.date("!%Y-%m-%dT%H:%M:%SZ", now - 3600),
		status = "exited",
		exit_code = 0,
		stdout = tmp_dir .. "/.lca/jobs/job_stale_finished/stdout.log",
		stderr = tmp_dir .. "/.lca/jobs/job_stale_finished/stderr.log",
	})
	jobs.save(tmp_dir, {
		id = "job_recent_finished",
		command = "true",
		cwd = tmp_dir,
		started_at = os.date("!%Y-%m-%dT%H:%M:%SZ", now - 60),
		finished_at = os.date("!%Y-%m-%dT%H:%M:%SZ", now - 60),
		status = "exited",
		exit_code = 0,
		stdout = tmp_dir .. "/.lca/jobs/job_recent_finished/stdout.log",
		stderr = tmp_dir .. "/.lca/jobs/job_recent_finished/stderr.log",
	})

	local visible = jobs.visible(tmp_dir, { now = now })
	local saw_stale = false
	local saw_recent = false
	for _, job in ipairs(visible) do
		if job.id == "job_stale_finished" then saw_stale = true end
		if job.id == "job_recent_finished" then saw_recent = true end
	end
	if saw_stale then
		error("stale finished job should be hidden by default")
	end
	if not saw_recent then
		error("recent finished job should remain briefly visible")
	end

	local all = jobs.visible(tmp_dir, { all = true, now = now })
	local all_saw_stale = false
	for _, job in ipairs(all) do
		if job.id == "job_stale_finished" then all_saw_stale = true end
	end
	if not all_saw_stale then
		error("--all should include stale finished job")
	end
end)

test("jobs visible keeps failed starts briefly only when no jobs run", function()
	local now = os.time()
	jobs.save(tmp_dir, {
		id = "job_recent_failed",
		command = "bad",
		cwd = tmp_dir,
		started_at = os.date("!%Y-%m-%dT%H:%M:%SZ", now - 30),
		finished_at = os.date("!%Y-%m-%dT%H:%M:%SZ", now - 30),
		status = "failed_to_start",
		stdout = tmp_dir .. "/.lca/jobs/job_recent_failed/stdout.log",
		stderr = tmp_dir .. "/.lca/jobs/job_recent_failed/stderr.log",
	})
	jobs.save(tmp_dir, {
		id = "job_old_failed",
		command = "bad",
		cwd = tmp_dir,
		started_at = os.date("!%Y-%m-%dT%H:%M:%SZ", now - 120),
		finished_at = os.date("!%Y-%m-%dT%H:%M:%SZ", now - 120),
		status = "failed_to_start",
		stdout = tmp_dir .. "/.lca/jobs/job_old_failed/stdout.log",
		stderr = tmp_dir .. "/.lca/jobs/job_old_failed/stderr.log",
	})

	local visible = jobs.visible(tmp_dir, { now = now })
	local saw_recent = false
	local saw_old = false
	for _, job in ipairs(visible) do
		if job.id == "job_recent_failed" then saw_recent = true end
		if job.id == "job_old_failed" then saw_old = true end
	end
	if not saw_recent then
		error("recent failed job should be visible")
	end
	if saw_old then
		error("old failed job should be hidden")
	end
end)

test("job activity reports a simple linux running state", function()
	local result = job_start.execute({
		command = "sleep 30",
	}, { cwd = tmp_dir })
	if result.is_error then error(result.content) end
	local id = extract_id(result)
	local job = wait_for(tmp_dir, id, "running", 5)
	local activity = jobs.activity(job)
	if activity ~= "" and activity ~= "ready" and activity ~= "active" and activity ~= "wait" then
		error("unexpected activity for sleep: " .. tostring(activity))
	end
	local display = jobs.display(job, os.time())
	if display.activity ~= activity then
		error("display activity did not match activity helper")
	end
	job_stop.execute({ id = id }, { cwd = tmp_dir })
end)

test("direct test command preserves results without invoking a model", function()
	local core = require("agent.core")
	local original = core.run_session
	local calls = 0
	core.run_session = function() calls = calls + 1; error("unexpected model call") end
	local ok, err = pcall(function()
		local session = { cwd = tmp_dir, messages = {} }
		local blocks, errors, polls = {}, {}, 0
		local ui = {
			block = function(text) blocks[#blocks + 1] = text end,
			error = function(text) errors[#errors + 1] = text end,
			test_poll = function() polls = polls + 1; return false end,
		}
		assert(commands.dispatch("/test", session, ui) == false)
		assert(#errors == 1 and errors[1]:find("no test command", 1, true))
		assert(#blocks == 0 and #session.messages == 0)
		commands.dispatch("/test pwd; printf 'PASS shortcut\\n'", session, ui)
		local output = table.concat(blocks, "\n")
		assert(output:find(tmp_dir, 1, true) and output:find("PASS shortcut", 1, true))
		assert(output:find("exit 0", 1, true))
		blocks = {}
		commands.dispatch("/test", session, ui)
		assert(table.concat(blocks, "\n"):find("PASS shortcut", 1, true))
		blocks = {}
		commands.dispatch("/test printf 'FAIL diagnostic\\n' >&2; exit 7", session, ui)
		output = table.concat(blocks, "\n")
		assert(output:find("FAIL diagnostic", 1, true) and output:find("exit 7", 1, true))
		blocks = {}
		commands.dispatch("/test head -c 100000 /dev/zero | tr '\\0' x; printf 'END_MARKER'", session, ui)
		output = table.concat(blocks, "\n")
		assert(#output < 6000 and output:find("END_MARKER", 1, true))
		local path = output:match("stdout: ([^\n]+)")
		local file = assert(io.open(path, "rb"))
		assert(file:seek("end") >= 100000); file:close()
		blocks = {}
		ui.test_poll = function()
			local running = jobs.running(tmp_dir)
			return #running > 0
		end
		commands.dispatch("/test sleep 30", session, ui)
		assert(table.concat(blocks, "\n"):find("stopped", 1, true))
		assert(#jobs.running(tmp_dir) == 0)
		assert(#errors == 1 and #session.messages == 0 and polls > 0)
	end)
	core.run_session = original
	assert(ok, err)
	assert(calls == 0)
end)

local run = require("agent.tools.run")
local registry = require("agent.tool_registry")
local wait = require("agent.tools.wait")

test("native command interface is run, wait, stop", function()
	local names = {}
	for _, tool in ipairs(registry.native_tools()) do
		assert(not tool.name:match("^job_"))
		names[tool.name] = true
	end
	assert(names.run and names.wait and names.stop)
	assert(not registry.native_system_prompt():find("job_start"))
end)

test("background run returns immediately, wait selects first completion, stop clears notice", function()
	local session = { cwd = tmp_dir }
	local ctx = { cwd = tmp_dir, session = session }
	local slow = registry.execute("run", { command = "sleep 20", yield_ms = 0 }, ctx)
	assert(slow.job and slow.job.timeout == 3600000 and slow.job.review_at, slow.content)
	local fast = registry.execute("run", { command = "printf fast; exit 3", yield_ms = 0 }, ctx)
	local peek = registry.execute("wait", { id = slow.job.id, yield_ms = 0 }, ctx)
	assert(peek.job and not peek.job.finished_at)
	assert(peek.output_bytes == 0 and peek.content:match("%ds %(no output%)"), peek.content)
	local first = registry.execute("wait", { ids = { slow.job.id, fast.job.id }, yield_ms = 3000 }, ctx)
	local stopped = registry.execute("stop", { id = slow.job.id }, ctx)
	assert(stopped.job and stopped.job.status == "stopped")
	assert(first.job and first.job.id == fast.job.id and first.content:find("exit 3") and first.content:find("fast"), first.content)
	assert(not next(session.pending_jobs))
end)

test("wait distinguishes conflicting inspection modes from multiple jobs", function()
	local both = wait.execute({ id = "job_159", search = "PASS", tail = 16 }, {})
	assert(both.is_error and both.content:find("either tail or search", 1, true))
	local many = wait.execute({ ids = { "job_3371", "job_3372" }, tail = 16 }, {})
	assert(many.is_error and many.content:find("one wait call per job", 1, true))
end)

test("timed inspection waits for output without consuming it", function()
	local ctx = { cwd = tmp_dir, session = { cwd = tmp_dir } }
	local job = run.execute({ command = "sleep 0.5; printf 'start\\nfinish\\n'", yield_ms = 0 }, ctx).job
	local peek = wait.execute({ id = job.id, tail = 1 }, ctx)
	assert(peek.job and not peek.job.finished_at)
	assert(peek.output_bytes == 0 and peek.content:match("%ds %(no output%)"), peek.content)
	local observed
	wait.snapshot(ctx.session, function(kind, data)
		assert(kind == "job_observation" and data.source == "turn_end")
		observed = data.job
	end)
	assert(observed.id == job.id and ctx.session.pending_jobs[job.id])
	local progress, pumps = 0, 0
	ctx.progress = function() progress = progress + 1 end
	ctx.on_wait = function() pumps = pumps + 1 end
	local tail = wait.execute({ id = job.id, tail = 1, yield_ms = 3000 }, ctx)
	assert(tail.job and tail.job.exit_code == 0 and tail.content:find("finish") and not tail.content:find("start\n"), tail.content)
	assert(progress > 0 and pumps > 1)
	assert(wait.execute({ id = job.id }, ctx).content:find("start\nfinish"))
end)

test("timed search honors cancellation without stopping the job", function()
	local ctx = { cwd = tmp_dir, session = { cwd = tmp_dir } }
	local job = run.execute({ command = "sleep 10", yield_ms = 0 }, ctx).job
	local pumps = 0
	ctx.on_wait = function() pumps = pumps + 1 end
	ctx.cancelled = function() return pumps > 1 end
	local result = wait.execute({ id = job.id, search = "target", yield_ms = 2000 }, ctx)
	local running = jobs.status(tmp_dir, job.id)
	jobs.stop(tmp_dir, job.id)
	assert(result.is_error and result.content:find("cancelled") and not running.finished_at)
end)

test("completion notices, inspection and independent cursors", function()
	local ctx = { cwd = tmp_dir, session = { cwd = tmp_dir } }
	local result = run.execute({ command = "printf 'first\nlast\n'", yield_ms = 0 }, ctx)
	local id = result.job.id
	wait_for(tmp_dir, id, "exited", 4)
	local events = {}
	local function capture(kind, data)
		assert(kind == "job_observation" and data.job.id == id and data.job.exit_code == 0)
		assert(not data.job.command)
		events[#events + 1] = data.source
	end
	wait.snapshot(ctx.session, capture)
	local notices = wait.notices(ctx.session, capture)
	assert(table.concat(events, ",") == "turn_end,notice")
	assert(#notices == 1 and notices[1]:find(id) and #wait.notices(ctx.session) == 0)
	local tail = wait.execute({ id = id, tail = 1 }, ctx)
	assert(tail.content:find("last") and not tail.content:find("first"))
	assert(wait.execute({ id = id, search = "first" }, ctx).content:find("first"))
	assert(wait.execute({ id = id }, ctx).content:find("first"))
	assert(not wait.execute({ id = result.job.name }, ctx).content:find("first"))
	assert(wait.execute({ id = id }, { cwd = tmp_dir }).content:find("first"))
end)

test("wait drains bounded output across calls after exit", function()
	local ctx = { cwd = tmp_dir, session = { cwd = tmp_dir } }
	local result = run.execute({ command = "printf '%020000dend' 1", yield_ms = 0 }, ctx)
	local args = { id = result.job.id, yield_ms = 3000 }
	local first = wait.execute(args, ctx)
	assert(first.content:find("More output") and not first.content:find("end"))
	assert(wait.execute(args, ctx).content:find("end"))
	assert(not wait.execute(args, ctx).content:find("end"))
end)

test("foreground completion preserves stream order, failure and clean history", function()
	local before = #jobs.list(tmp_dir)
	local result = run.execute({ command = "printf one; printf two >&2; printf three; exit 7" },
		{ cwd = tmp_dir, foreground_ms = 3000 })
	assert(result.is_error and result.summary == "exit 7", result.content)
	assert(result.content == "onetwothree")
	assert(#jobs.list(tmp_dir) == before)
end)

test("slow run yields once and job_wait recovers both sides of the wait", function()
	local result = run.execute({ command = "echo once >> count; printf before; sleep 0.3; printf after >&2; exit 9" },
		{ cwd = tmp_dir, foreground_ms = 50 })
	assert(result.ui_state == "deferred" and not result.is_error, result.content)
	assert(result.content:find(result.job.id) and result.content:find("Use wait"))
	local waited = job_wait.execute({ id = result.job.id, timeout_ms = 4000 }, { cwd = tmp_dir })
	assert(waited.content:find("beforeafter"), waited.content)
	assert(jobs.load(tmp_dir, result.job.id).exit_code == 9)
	assert(shell:run("cat count", { cwd = tmp_dir }).output == "once\n")
end)

test("cancelling foreground work stops it before handoff", function()
	local cancel = false
	local result = run.execute({ command = "printf partial; sleep 20" }, {
		cwd = tmp_dir, foreground_ms = 3000,
		on_wait = function()
			for _, job in ipairs(jobs.running(tmp_dir)) do
				if jobs.output(tmp_dir, job.id, { offset = 0 }) == "partial" then cancel = true end
			end
		end,
		cancelled = function() return cancel end,
	})
	assert(result.is_error and result.summary == "cancelled", result.content)
	assert(result.content:find("partial") and #jobs.running(tmp_dir) == 0)
end)

test("soft deadline interrupts foreground wait once, preserving process and output", function()
	local time = os.time
	local ctx = { cwd = tmp_dir, session = { cwd = tmp_dir }, foreground_ms = 5000 }
	ctx.on_wait = function() os.time = function(t) return t and time(t) or time() + 121 end end
	local ok, result = pcall(run.execute, { command = "printf alive; sleep 0.5; printf finished" }, ctx)
	os.time, ctx.on_wait = time, nil
	assert(ok and result.job and result.content:find("still running"), tostring(result.content))
	local id = result.job.id
	assert(ctx.session.pending_jobs[id] == "reviewed")
	local waited = wait.execute({ id = id, yield_ms = 3000 }, ctx)
	assert(waited.job.status == "exited" and waited.content:find("alivefinished"), waited.content)
	assert(not ctx.session.pending_jobs[id])
end)

test("a due background job breaks a multi-wait and reports recent output only once", function()
	local ctx = { cwd = tmp_dir, session = { cwd = tmp_dir } }
	local a = run.execute({ command = "sleep 10", yield_ms = 0 }, ctx).job
	local b = run.execute({ command = "printf hello; sleep 10", yield_ms = 0 }, ctx).job
	wait_for(tmp_dir, b.id, "running", 3)
	for _ = 1, 100 do
		if jobs.output(tmp_dir, b.id, { offset = 0 }) == "hello" then break end
		require("luv").sleep(10)
	end
	local time = os.time
	local ok, result = pcall(function()
		os.time = function(t) return t and time(t) or time() + 121 end
		ctx.session.pending_jobs[a.id] = "reviewed"
		local r = wait.execute({ ids = { a.id, b.id }, yield_ms = 2000 }, ctx)
		assert(r.job.id == b.id and r.content:find("last output") and r.content:find("hello"), r.content)
		assert(#wait.notices(ctx.session) == 0)
		ctx.session.pending_jobs[a.id] = true
		local notices = wait.notices(ctx.session)
		assert(#notices == 1 and notices[1]:find("no output") and #wait.notices(ctx.session) == 0)
	end)
	os.time = time
	jobs.stop(tmp_dir, a.id)
	jobs.stop(tmp_dir, b.id)
	assert(ok, result)
end)

test("configured ceiling bounds explicit and implicit deadlines", function()
	local getenv = os.getenv
	os.getenv = function(k) if k == "LCA_JOB_MAX_MS" then return "200" end return getenv(k) end
	local ok, err = pcall(function()
		for _, limit in ipairs({false, 10000}) do
			local result = run.execute({ command = "sleep 10", yield_ms = 0, timeout = limit or nil }, { cwd = tmp_dir })
			assert(result.job.timeout == 200 and not result.job.review_at)
			wait_for(tmp_dir, result.job.id, "timed_out", 3)
		end
	end)
	os.getenv = getenv
	assert(ok, err)
end)

test("yield keeps the original hard deadline", function()
	local result = run.execute({ command = "sleep 10", timeout = 350 }, { cwd = tmp_dir, foreground_ms = 50 })
	assert(result.job and result.job.timeout == 350 and not result.job.review_at, result.content)
	wait_for(tmp_dir, result.job.id, "timed_out", 4)
end)

os.execute("rm -rf " .. shell.quote(tmp_dir))

io.write("\n" .. dim("─────────────────────────────────────") .. "\n")
io.write(string.format("  %s passed, %s failed\n",
	green(tostring(passed)), failed > 0 and red(tostring(failed)) or tostring(failed)))
io.write("\n")
os.exit(failed > 0 and 1 or 0)
