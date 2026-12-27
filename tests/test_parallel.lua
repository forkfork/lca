#!/usr/bin/env lua

local script_dir = arg[0]:match("^(.*)/[^/]+$") or "."
local project_dir = script_dir .. "/.."
package.path = project_dir .. "/lua/?.lua;" .. project_dir .. "/lua/?/init.lua;" .. project_dir .. "/lua/?/?.lua;" .. package.path
pcall(require, "luarocks.loader")

local parallel = require("agent.parallel")
local read_tool = require("agent.tools.read")
local registry = require("agent.tool_registry")
local shell = require("agent.util.shell")
local uv = require("luv")

local passed = 0
local failed = 0

local function green(s) return "\27[32m" .. s .. "\27[0m" end
local function red(s) return "\27[31m" .. s .. "\27[0m" end
local function dim(s) return "\27[2m" .. s .. "\27[0m" end

local function split_lines(text)
	return read_tool.split_lines(text)
end

local function write_file(path, content)
	local f = assert(io.open(path, "w"))
	f:write(content)
	f:close()
end

local function read_file(path)
	local f = assert(io.open(path, "r"))
	local content = f:read("*a")
	f:close()
	return content
end

local function assert_eq(actual, expected, message)
	if actual ~= expected then
		error((message or "values differ") .. "\nexpected: " .. tostring(expected) .. "\nactual: " .. tostring(actual))
	end
end

local function assert_contains(text, needle, message)
	if not text:find(needle, 1, true) then
		error((message or "missing text") .. ": " .. needle)
	end
end

local function assert_lines(path, expected)
	local actual_lines = split_lines(read_file(path))
	for index, line in ipairs(expected) do
		assert_eq(actual_lines[index], line, path .. " line " .. tostring(index))
	end
end

local function edit_call(path, start_line, end_line, lines, replacement)
 local diff = { '@@' }
 for i = start_line, end_line do diff[#diff + 1] = '-' .. lines[i] end
 for line in (replacement .. '\n'):gmatch('(.-)\n') do diff[#diff + 1] = '+' .. line end
 return { name = 'apply_patch', args = { type = 'update_file', path = path, diff = table.concat(diff, '\n') } }
end

local tmp_dir = os.tmpname() .. "_lca_parallel_tests"
os.execute("rm -rf " .. shell.quote(tmp_dir))
os.execute("mkdir -p " .. shell.quote(tmp_dir))

local function run_test(name, fn)
	io.write(dim("  " .. name .. " "))
	io.flush()
	local ok, err = pcall(fn)
	if ok then
		passed = passed + 1
		io.write(green("PASS") .. "\n")
	else
		failed = failed + 1
		io.write(red("FAIL") .. " (" .. tostring(err):sub(1, 120) .. ")\n")
	end
end

io.write("\n" .. dim("═══ Parallel Executor Tests ═══") .. "\n\n")

run_test("batched grep matches direct grep for dash patterns and errors", function()
	local grep = require("agent.tools.grep")
	write_file(tmp_dir .. "/dash.txt", "accept --token-ttl-seconds here\n")
	for _, evidence in ipairs({ false, true }) do
		local context = { cwd = tmp_dir, session = { grep_evidence = evidence } }
		local calls = {
			{ name = "grep", args = { path = "dash.txt", pattern = "--token-ttl-seconds" } },
			{ name = "grep", args = { path = ".", pattern = "--token-ttl-seconds", glob = "dash.txt" } },
			{ name = "grep", args = { path = "dash.txt", pattern = "absent-pattern" } },
			{ name = "grep", args = { path = "dash.txt", pattern = "[" } },
		}
		local results = parallel.execute_batch(calls, context)
		for i, call in ipairs(calls) do
			local direct = grep.execute(call.args, context)
			assert_eq(results[i].is_error, direct.is_error, "grep error status #" .. i)
			assert_eq(results[i].content, direct.content, "grep content #" .. i)
			assert_eq(results[i].summary, direct.summary, "grep summary #" .. i)
		end
	end
end)

run_test("defers separate same-file patches even when ranges do not overlap", function()
 local path = tmp_dir .. '/same.txt'
 write_file(path, 'one\ntwo\nthree\n')
 local lines = split_lines(read_file(path))
 local events = {}
 local results = parallel.execute_batch({
  edit_call(path, 1, 1, lines, 'ONE'), edit_call(path, 3, 3, lines, 'THREE'),
 }, { cwd = tmp_dir }, function(event)
  if event.phase ~= 'start' then events[#events + 1] = event end
 end)
 assert_eq(results[1].is_error, false)
 assert_eq(results[2].is_error, true)
 assert_eq(#events, 2)
 assert_eq(events[1].name, 'apply_patch')
 assert_eq(events[2].name, 'apply_patch')
 assert_lines(path, { 'ONE', 'two', 'three' })
end)

run_test("blocks same-batch read and edit of one file", function()
	local path = tmp_dir .. "/read-then-edit.txt"
	write_file(path, "one\ntwo\n")
	local lines = split_lines(read_file(path))

	local calls = {
		{ name = "read", args = { path = path } },
		edit_call(path, 1, 1, lines, "ONE"),
	}
	local results = parallel.execute_batch(calls, { cwd = tmp_dir })

	assert_eq(results[1].is_error, false, "read should still execute")
	assert_eq(results[2].is_error, true, "edit should be blocked")
	assert_eq(results[2].summary, "dependent batch mutation")
	assert_eq(results[2].ui_state, "deferred")
	assert_contains(results[2].content, "both reads and modifies")
	assert_contains(results[2].content, "next turn")
	assert_lines(path, { "one", "two" })
end)

run_test("blocks same-batch read and write of one file", function()
	local path = tmp_dir .. "/read-then-write.txt"
	write_file(path, "one\ntwo\n")

	local calls = {
		{ name = "read", args = { path = path } },
		{ name = "write", args = { path = path, _raw_content = "ONE\nTWO" } },
	}
	local results = parallel.execute_batch(calls, { cwd = tmp_dir })

	assert_eq(results[1].is_error, false, "read should still execute")
	assert_eq(results[2].is_error, true, "write should be blocked")
	assert_eq(results[2].summary, "dependent batch mutation")
	assert_eq(results[2].ui_state, "deferred")
	assert_lines(path, { "one", "two" })
end)

run_test("skips missing read before same-batch create write", function()
	local path = tmp_dir .. "/new-file-after-missing-read.txt"
	os.remove(path)
	local events = {}

	local calls = {
		{ name = "read", args = { path = path } },
		{ name = "write", args = { path = path, _raw_content = "created\n" } },
	}
	local results = parallel.execute_batch(calls, { cwd = tmp_dir }, function(event)
		events[#events + 1] = event
	end)

	assert_eq(results[1].is_error, false, "missing read should be non-error context")
	assert_eq(results[1].summary, "new file pending")
	assert_eq(results[1].ui_state, "deferred")
	assert_eq(results[2].is_error, false, "write should create the file")
	assert_lines(path, { "created" })
	assert_eq(#events, 2, "write should emit start and result events")
	assert_eq(events[1].name, "write")
	assert_eq(events[2].name, "write")
end)

run_test("rejects overlapping same-file edits in one batch", function()
	local path = tmp_dir .. "/overlap.txt"
	write_file(path, "one\ntwo\nthree\n")
	local lines = split_lines(read_file(path))

	local calls = {
		edit_call(path, 1, 2, lines, "ONE\nTWO"),
		edit_call(path, 2, 3, lines, "TWO\nTHREE"),
	}
	local results = parallel.execute_batch(calls, { cwd = tmp_dir })

	assert_eq(results[1].is_error, false, "first edit should succeed")
	assert_eq(results[2].is_error, true, "overlapping edit should be rejected")
	assert_eq(results[2].summary, "stale batch mutation")
	assert_contains(results[2].content, "Re-read the file")
	assert_lines(path, { "ONE", "TWO", "three" })
end)

run_test("allows same-file mutation after failed previous mutation", function()
	local path = tmp_dir .. "/failed-first.txt"
	write_file(path, "alpha\nbeta\n")
	local lines = split_lines(read_file(path))

	local calls = {
		{
			name = "apply_patch", args = { path = path, type = "update_file", diff = "@@\n-missing\n+ALPHA" },
		},
		edit_call(path, 2, 2, lines, "BETA"),
	}
	local results = parallel.execute_batch(calls, { cwd = tmp_dir })

	assert_eq(results[1].is_error, true, "first edit should fail")
	assert_eq(results[2].is_error, false, "second edit should still execute")
	assert_lines(path, { "alpha", "BETA" })
end)

run_test("skips later run after failed edit", function()
	local path = tmp_dir .. "/failed-edit-then-run.txt"
	local marker = tmp_dir .. "/should-not-exist"
	write_file(path, "alpha\n")
	local lines = split_lines(read_file(path))

	local calls = {
		{
			name = "apply_patch", args = { path = path, type = "update_file", diff = "@@\n-missing\n+ALPHA" },
		},
		{ name = "run", args = { command = "touch " .. shell.quote(marker) } },
	}
	local results = parallel.execute_batch(calls, { cwd = tmp_dir })

	assert_eq(results[1].is_error, true, "edit should fail")
	assert_eq(results[2].is_error, true, "run should be skipped")
	assert_eq(results[2].summary, "skipped after failed mutation")
	assert_eq(results[2].ui_state, "deferred")
	assert_contains(results[2].content, "earlier file mutation")
	local f = io.open(marker, "r")
	if f then
		f:close()
		error("run executed despite failed edit")
	end
end)

run_test("job waits emit progress and remain cancellable through the executor", function()
	local jobs = require("agent.jobs")
	local job = assert(jobs.start({ command = "sleep 30" }, { cwd = tmp_dir }))
	local events = {}
	local saw_progress = false
	local results = parallel.execute_batch({ { name = "job_wait", args = { id = job.id, timeout_ms = 1200 } } }, {
		cwd = tmp_dir,
		cancelled = function() return saw_progress end,
	}, function(event)
		events[#events + 1] = event
		if event.phase == "progress" then
			saw_progress = true
			assert(event.progress.elapsed_ms >= 0, "progress must include elapsed time")
		end
	end)
	local status = jobs.status(tmp_dir, job.id)
	jobs.stop(tmp_dir, job.id)
	assert(saw_progress, "wait must emit a heartbeat even with no output")
	assert_eq(results[1].summary, "cancelled")
	assert(status.status == "running" or status.status == "starting", "wait cancellation stopped the job")
	assert_eq(events[1].phase, "start")
	assert_eq(events[#events].phase or "result", "result")
end)

run_test("defers same-batch job controls after job_start", function()
	local events = {}
	local calls = {
		{ name = "job_start", args = { command = "sleep 30", timeout = 30000 } },
		{ name = "job_wait", args = { id = "1", timeout_ms = 100 } },
		{ name = "job_status", args = { id = "1" } },
		{ name = "job_stop", args = { id = "1" } },
	}

	local results = parallel.execute_batch(calls, { cwd = tmp_dir }, function(event)
		events[#events + 1] = event
	end)

	assert_eq(results[1].is_error, false, "job_start should succeed")
	assert_contains(results[1].content, "started " .. results[1].job.id)
	assert_eq(results[1].summary, "started " .. (results[1].job.name or results[1].job.id))
	for i = 2, 4 do
		assert_eq(results[i].is_error, false, "job control should be deferred")
		assert_eq(results[i].summary, "job id pending")
		assert_eq(results[i].ui_state, "deferred")
		assert_contains(results[i].content, "returned job_N id")
	end
	assert_eq(#events, 5, "only job_start should emit a start event")
	assert_eq(events[1].name, "job_start")
	assert_eq(events[1].phase, "start")
	for i = 2, 5 do
		assert_eq(events[i].phase or "result", "result")
	end

	local id = results[1].job and results[1].job.id
	if id then
		require("agent.tools.job_stop").execute({ id = id }, { cwd = tmp_dir })
	end
end)

run_test("allows mutations to different files in one batch", function()
	local path_a = tmp_dir .. "/a.txt"
	local path_b = tmp_dir .. "/b.txt"
	write_file(path_a, "a1\na2\n")
	write_file(path_b, "b1\nb2\n")
	local lines_a = split_lines(read_file(path_a))
	local lines_b = split_lines(read_file(path_b))

	local calls = {
		edit_call(path_a, 1, 1, lines_a, "A1"),
		edit_call(path_b, 1, 1, lines_b, "B1"),
	}
	local results = parallel.execute_batch(calls, { cwd = tmp_dir })

	assert_eq(results[1].is_error, false, "first file edit should succeed")
	assert_eq(results[2].is_error, false, "second file edit should succeed")
	assert_lines(path_a, { "A1", "a2" })
	assert_lines(path_b, { "B1", "b2" })
end)

run_test("cancelling during patch setup preserves the target", function()
	for _, kind in ipairs({ "create_file", "update_file", "delete_file" }) do
		local path = tmp_dir .. "/cancel_" .. kind .. (kind == "update_file" and ".py" or ".txt")
		local args = { type = kind, path = path }
		if kind == "create_file" then
			args.content = "new"
		else
			write_file(path, "original\n")
			if kind == "update_file" then args.diff = "@@\n-original\n+changed" end
		end

		local cancelled = false
		local executor = {}
		function executor:run(command)
			-- The real executor pumps input while waiting for these commands.
			if command:match("^command %-v") then return { code = 0, output = "python3" } end
			if command:match("^mkdir ") or command:find("py_compile", 1, true) then cancelled = true end
			return { code = 0, output = "" }
		end
		local results = parallel.execute_batch({ { name = "apply_patch", args = args } }, {
			cwd = tmp_dir, executor = executor, cancelled = function() return cancelled end,
		}, function(event)
			if kind == "delete_file" and event.phase == "start" then cancelled = true end
		end)
		assert(cancelled, kind)
		if kind == "create_file" then
			assert(not uv.fs_lstat(path), "cancelled patch created a file")
		else
			assert_eq(read_file(path), "original\n", kind)
		end
		assert_eq(results[1].is_error, true)
		assert_eq(results[1].summary, "cancelled")
	end
end)

run_test("treats multiple patch hunks as one file mutation", function()
 local path = tmp_dir .. '/atomic.txt'
 write_file(path, 'one\ntwo\nthree\n')
 local events = {}
 local results = parallel.execute_batch({ {
  name = 'apply_patch', args = { type = 'update_file', path = path,
   diff = '@@\n-one\n+ONE\n two\n@@\n-three\n+THREE' },
 } }, { cwd = tmp_dir }, function(event) events[#events + 1] = event end)
 assert_eq(results[1].is_error, false)
 assert_eq(#events, 2)
 assert_eq(events[1].phase, 'start')
 assert_eq(events[2].name, 'apply_patch')
 assert_lines(path, { 'ONE', 'two', 'THREE' })
end)

run_test("emits start events only for potentially slow tools", function()
	local path = tmp_dir .. "/events.txt"
	write_file(path, "needle\n")
	local events = {}
	local calls = {
		{ name = "grep", args = { path = path, pattern = "needle" } },
		{ name = "read", args = { path = path } },
	}

	local results = parallel.execute_batch(calls, { cwd = tmp_dir }, function(event)
		events[#events + 1] = {
			name = event.name,
			phase = event.phase or "result",
		}
	end)

	assert_eq(results[1].is_error, false, "grep should succeed")
	assert_eq(results[2].is_error, false, "read should succeed")
	assert_eq(events[1].name, "grep")
	assert_eq(events[1].phase, "start")
	assert_eq(events[2].name, "grep")
	assert_eq(events[2].phase, "result")
	assert_eq(events[3].name, "read")
	assert_eq(events[3].phase, "result")
	assert_eq(#events, 3)
end)

run_test("deduplicates identical shell tool calls in one batch", function()
	local events = {}
	local calls = {
		{ name = "ls", args = { path = tmp_dir } },
		{ name = "ls", args = { path = tmp_dir } },
	}

	local results = parallel.execute_batch(calls, { cwd = tmp_dir }, function(event)
		events[#events + 1] = {
			name = event.name,
			phase = event.phase or "result",
		}
	end)

	assert_eq(results[1].is_error, false, "first ls should succeed")
	assert_eq(results[2].is_error, false, "duplicate ls should receive reused result")
	assert_eq(results[1].content, results[2].content, "duplicate result content should match")
	assert_eq(events[1].name, "ls")
	assert_eq(events[1].phase, "start")
	assert_eq(events[2].name, "ls")
	assert_eq(events[2].phase, "result")
	assert_eq(#events, 2)
end)

run_test("missing ls target is non-error context", function()
	local missing = tmp_dir .. "/does-not-exist"
	local calls = {
		{ name = "ls", args = { path = missing } },
		{ name = "grep", args = { path = tmp_dir, pattern = "nothing" } },
	}
	local results = parallel.execute_batch(calls, { cwd = tmp_dir })
	assert_eq(results[1].is_error, false, "missing ls target should be context, not failure")
	assert_eq(results[1].summary, "missing")
end)

run_test("deduplicates identical read tool calls in one batch", function()
	local path = tmp_dir .. "/dedupe-read.txt"
	write_file(path, "one\ntwo\nthree\n")
	local events = {}
	local calls = {
		{ name = "read", args = { path = path, offset = 1, limit = 2 } },
		{ name = "read", args = { path = path, offset = 1, limit = 2 } },
	}

	local results = parallel.execute_batch(calls, { cwd = tmp_dir }, function(event)
		events[#events + 1] = {
			name = event.name,
			phase = event.phase or "result",
			summary = event.result and event.result.summary,
		}
	end)

	assert_eq(results[1].is_error, false, "first read should succeed")
	assert_eq(results[2].is_error, false, "duplicate read should receive marker result")
	assert_contains(results[1].content, "1:")
	assert_eq(results[2].summary, "duplicate read")
	assert_contains(results[2].content, "same result as tool call #1")
	assert_eq(#events, 1, "duplicate read should not emit a second result event")
	assert_eq(events[1].name, "read")
	assert_eq(events[1].summary, "2 lines")
end)

run_test("skips exact read already visible in recent context", function()
	local path = tmp_dir .. "/already-read.txt"
	write_file(path, "one\ntwo\nthree\n")
	local key = path .. "\0" .. "1" .. "\0" .. "2"
	local events = {}

	local results = parallel.execute_batch({
		{ name = "read", args = { path = path, offset = 1, limit = 2 } },
	}, {
		cwd = tmp_dir,
		recent_read_keys = {
			[key] = { message_index = 12 },
		},
	}, function(event)
		events[#events + 1] = event
	end)

	assert_eq(results[1].is_error, false)
	assert_eq(results[1].summary, "already in context")
	assert_contains(results[1].content, "message #12")
	assert_eq(#events, 0, "already-visible read should not emit a tool event")
end)

run_test("executes different read range even when file was recently read", function()
	local path = tmp_dir .. "/different-read-range.txt"
	write_file(path, "one\ntwo\nthree\n")
	local key = path .. "\0" .. "1" .. "\0" .. "1"

	local results = parallel.execute_batch({
		{ name = "read", args = { path = path, offset = 2, limit = 1 } },
	}, {
		cwd = tmp_dir,
		recent_read_keys = {
			[key] = { message_index = 12 },
		},
	})

	assert_eq(results[1].is_error, false)
	assert_eq(results[1].summary, "1 lines")
	assert_contains(results[1].content, "2:")
end)

run_test("caps total read output in one batch", function()
	local path_a = tmp_dir .. "/read-budget-a.txt"
	local path_b = tmp_dir .. "/read-budget-b.txt"
	local wide = string.rep("x", 500)
	local lines = {}
	for _ = 1, 80 do
		lines[#lines + 1] = wide
	end
	write_file(path_a, table.concat(lines, "\n") .. "\n")
	write_file(path_b, table.concat(lines, "\n") .. "\n")

	local calls = {
		{ name = "read", args = { path = path_a, offset = 1, limit = 80 } },
		{ name = "read", args = { path = path_b, offset = 1, limit = 80 } },
		{ name = "read", args = { path = path_a, offset = 20, limit = 80 } },
	}

	local results = parallel.execute_batch(calls, { cwd = tmp_dir })

	assert_eq(results[1].is_error, false, "first read should succeed")
	assert_eq(results[2].is_error, false, "second read should succeed or be capped quietly")
	assert_eq(results[3].is_error, false, "budget cap should be non-error")
	assert_eq(results[3].summary, "read budget reached")
	assert_eq(results[3].ui_state, "deferred")
	assert_contains(results[3].content, "Read batch output budget reached")
	assert_eq(results[3].harness_policy.name, "shared_read_output_cap")
	assert_eq(results[3].harness_policy.strategy, "sequential_model_order_shared_budget")
	assert_eq(results[3].harness_policy.max_bytes, 24000)
end)

run_test("session override can widen the shared read experiment budget", function()
	local path = tmp_dir .. "/read-budget-override.txt"
	local lines = {}
	for _ = 1, 80 do lines[#lines + 1] = string.rep("y", 500) end
	write_file(path, table.concat(lines, "\n") .. "\n")
	local calls = {
		{ name = "read", args = { path = path, offset = 1, limit = 80 } },
		{ name = "read", args = { path = path, offset = 20, limit = 80 } },
		{ name = "read", args = { path = path, offset = 40, limit = 80 } },
	}
	local results = parallel.execute_batch(calls, {
		cwd = tmp_dir,
		session = { read_batch_bytes = 48000 },
	})
	for index, result in ipairs(results) do
		if result.summary == "read budget reached" then
			error("widened budget still deferred read #" .. tostring(index))
		end
		assert_eq(result.is_error, false)
	end
end)

run_test("aborts multi-file patch batch atomically when a later file fails validation", function()
	local first = tmp_dir .. "/atomic_a.lua"
	local second = tmp_dir .. "/atomic_b.lua"
	write_file(first, "local a = 1\n")
	write_file(second, "local b = 2\n")
	local results = parallel.execute_batch({
		{ name = "apply_patch", args = { type = "update_file", path = first, diff = "@@\n-local a = 1\n+local a = 10" } },
		{ name = "apply_patch", args = { type = "update_file", path = second, diff = "@@\n-local b = 999\n+local b = 20" } },
		{ name = "run", args = { command = "echo should_not_run" } },
	}, { cwd = tmp_dir })
	assert_eq(results[1].is_error, true)
	assert_eq(results[1].summary, "atomic batch aborted")
	assert_eq(results[2].is_error, true)
	assert_eq(results[3].summary, "skipped after failed mutation")
	assert_lines(first, { "local a = 1" })
	assert_lines(second, { "local b = 2" })
end)

os.execute("rm -rf " .. shell.quote(tmp_dir))

io.write("\n" .. dim("─────────────────────────────────────") .. "\n")
io.write(string.format("  %s passed, %s failed\n\n",
	green(tostring(passed)), failed > 0 and red(tostring(failed)) or tostring(failed)))

os.exit(failed > 0 and 1 or 0)
