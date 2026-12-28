#!/usr/bin/env lua

local script_dir = arg[0]:match("^(.*)/[^/]+$") or "."
local project_dir = script_dir .. "/.."
package.path = project_dir .. "/lua/?.lua;" .. project_dir .. "/lua/?/init.lua;" .. package.path
pcall(require, "luarocks.loader")

local goal = require("agent.goal")
local commands = require("agent.commands")
local session_module = require("agent.session")
local compaction = require("agent.compaction")
local fixture = dofile(project_dir .. "/tests/native_fixture.lua")
local json = require("agent.util.json")
local fs = require("agent.util.fs")
local uv = require("luv")

local passed, failed = 0, 0

local function assert_eq(actual, expected, msg)
	if actual ~= expected then
		error((msg or "mismatch") .. "\nexpected: " .. tostring(expected) .. "\nactual: " .. tostring(actual))
	end
end

local function assert_contains(text, needle, msg)
	if not tostring(text or ""):find(needle, 1, true) then
		error((msg or "missing substring") .. ": " .. tostring(needle) .. "\nin: " .. tostring(text))
	end
end

local function test(name, fn)
	io.write("  " .. name .. " ")
	local ok, err = pcall(fn)
	if ok then
		passed = passed + 1
		io.write("\27[32mPASS\27[0m\n")
	else
		failed = failed + 1
		io.write("\27[31mFAIL\27[0m (" .. tostring(err) .. ")\n")
	end
end

local function event(tool, args, ok, content)
	return {
		name = tool,
		phase = "finish",
		args = args or {},
		result = {
			is_error = not ok,
			summary = ok and "exit 0" or "exit 1",
			content = content or (ok and "ok" or "fail"),
		},
	}
end

io.write("\n═══ Goal Engine & /goal Command Tests ═══\n\n")

test("parse_command handles start, flags, quotes, subcommands, and errors", function()
	assert_eq(goal.parse_command("").action, "status")
	assert_eq(goal.parse_command("status").action, "status")
	assert_eq(goal.parse_command("help").action, "help")
	assert_eq(goal.parse_command("pause").action, "pause")
	assert_eq(goal.parse_command("stop").action, "stop")
	assert_eq(goal.parse_command("cancel").action, "stop")
	assert_eq(goal.parse_command("clear").action, "clear")

	local p = assert(goal.parse_command('--turns 20 --minutes 45 --tokens 500k --check "make test" Fix "all" parser bugs'))
	assert_eq(p.action, "start")
	assert_eq(p.opts.max_turns, 20)
	assert_eq(p.opts.max_minutes, 45)
	assert_eq(p.opts.max_tokens, 500000)
	assert_eq(p.opts.check, "make test")
	assert_eq(p.objective, 'Fix "all" parser bugs')

	local p2 = assert(goal.parse_command("--turns=5 --time=2h --tokens=1.5m Ship feature"))
	assert_eq(p2.opts.max_turns, 5)
	assert_eq(p2.opts.max_minutes, 120)
	assert_eq(p2.opts.max_tokens, 1500000)
	assert_eq(p2.objective, "Ship feature")

	local r = assert(goal.parse_command("resume --turns 30 focus on edge cases"))
	assert_eq(r.action, "resume")
	assert_eq(r.opts.max_turns, 30)
	assert_eq(r.note, "focus on edge cases")

	local c = assert(goal.parse_command("check pytest -q"))
	assert_eq(c.action, "check")
	assert_eq(c.check, "pytest -q")

	local coff = assert(goal.parse_command("check off"))
	assert_eq(coff.action, "check")
	assert_eq(coff.check, false)

	local b = assert(goal.parse_command("budget --turns 25 --minutes 90 --tokens 2m"))
	assert_eq(b.action, "budget")
	assert_eq(b.opts.max_turns, 25)
	assert_eq(b.opts.max_minutes, 90)
	assert_eq(b.opts.max_tokens, 2000000)

	local bad, err = goal.parse_command("--turns 0 nope")
	assert(not bad and err:find("--turns", 1, true))
	local bad2, err2 = goal.parse_command('--check "unterminated')
	assert(not bad2 and err2:find("unterminated", 1, true))
	local bad3, err3 = goal.parse_command("--unknown 123 task")
	assert(not bad3 and err3:find("unknown flag", 1, true))
	local bad4, err4 = goal.parse_command("--turns 5")
	assert(not bad4 and err4:find("usage:", 1, true))
end)

test("parse_intent and strip_marker handle markers cleanly", function()
	assert_eq(goal.parse_intent("All done.\n[goal:complete]"), "complete")
	assert_eq(goal.parse_intent("Next step.\n[goal:continue]\n"), "continue")
	assert_eq(goal.parse_intent("Need input.\n[goal:blocked]  "), "blocked")
	assert_eq(goal.parse_intent("No marker here."), nil)
	assert_eq(goal.strip_marker("All done.\n[goal:complete]\n"), "All done.")
	assert_eq(goal.strip_marker("Plain text"), "Plain text")
end)

test("exact-check boundary enforces verification, invalidation, budgets, and flags", function()
	local check = "make test"
	local pass = event("run", { command = check }, true)
	local fail = event("run", { command = check }, false)
	local edit = event("apply_patch", { path = "a.lua", type = "update_file" }, true)
	local read_ok = event("read", { path = "a.lua" }, true, "local x = 1\n")

	-- Pass on final turn still completes
	local s1 = goal.new("fix bug", { check = check, max_turns = 1 })
	local action = goal.finish(s1, { text = "Fixed.\n[goal:complete]", events = { edit, pass } })
	assert_eq(action, "complete")
	assert_eq(s1.status, "completed")

	-- Edit after pass invalidates verification -> pauses
	local s2 = goal.new("fix bug", { check = check, max_turns = 3 })
	assert_eq(goal.finish(s2, { text = "Done.\n[goal:complete]", events = { pass, edit } }), "paused")
	assert_eq(s2.status, "paused")

	-- Read after pass preserves verification -> completes
	local s3 = goal.new("fix bug", { check = check, max_turns = 3 })
	assert_eq(goal.finish(s3, { text = "Done.\n[goal:complete]", events = { pass, read_ok } }), "complete")

	-- Unrelated command after pass invalidates -> pauses
	local s4 = goal.new("fix bug", { check = check, max_turns = 3 })
	assert_eq(goal.finish(s4, { text = "Done.\n[goal:complete]", events = { pass, event("run", { command = "true" }, true) } }), "paused")

	-- Tool-free continue -> pauses
	local s5 = goal.new("fix bug", { check = check, max_turns = 3 })
	assert_eq(goal.finish(s5, { text = "Will keep going.\n[goal:continue]", events = {} }), "paused")
	assert_contains(s5.pause_reason, "tool-free")

	-- Interrupt / error / queued
	local s6 = goal.new("fix bug", { check = check, max_turns = 3 })
	assert_eq(goal.finish(s6, { text = "[goal:continue]", events = { fail } }, { cancelled = true }), "paused")
	assert_eq(s6.status, "paused")

	local s7 = goal.new("fix bug", { check = check, max_turns = 3 })
	assert_eq(goal.finish(s7, nil, { error = "network timeout" }), "paused")
	assert_contains(s7.pause_reason, "network timeout")

	local s8 = goal.new("fix bug", { check = check, max_turns = 3 })
	assert_eq(goal.finish(s8, { text = "[goal:continue]", events = { fail } }, { queued = true }), "yield")
	assert_eq(s8.status, "active")

	-- Time and token budgets trigger limited
	local s9 = goal.new("fix bug", { check = check, max_turns = 5, max_minutes = 1 })
	assert_eq(goal.finish(s9, { text = "[goal:continue]", events = { fail } }, { elapsed_seconds = 65 }), "limited")
	assert_contains(s9.pause_reason, "time budget")

	local s10 = goal.new("fix bug", { check = check, max_turns = 5, max_tokens = 1000 })
	assert_eq(goal.finish(s10, {
		text = "[goal:continue]",
		events = { fail },
		_turn_usage = { prompt_tokens = 900, output_tokens = 200, total_tokens = 1100 },
	}), "limited")
	assert_contains(s10.pause_reason, "token budget")
end)

test("conversational evidence catches unrelated checks, allows one review, and accepts reread or failing-rerun recovery", function()
	-- Unrelated pwd does not satisfy edit -> triggers review -> reread completes
	local s = goal.new("update value", { max_turns = 4 })
	local edit = event("apply_patch", { path = "value.txt", type = "update_file" }, true)
	local pwd = event("run", { command = "pwd" }, true, "/tmp/work\n")
	local action, followup = goal.finish(s, { text = "Done.\n[goal:complete]", events = { edit, pwd } })
	assert_eq(action, "continue")
	assert_contains(followup, "value.txt")

	local reread = event("read", { path = "value.txt" }, true, "fixed\n")
	assert_eq(goal.finish(s, { text = "Verified.\n[goal:complete]", events = { reread } }), "complete")

	-- git status never satisfies edit
	local s_git = goal.new("update value", { max_turns = 4 })
	local git_st = event("run", { command = "git status value.txt" }, true, " M value.txt\n")
	local act_git = goal.finish(s_git, { text = "Done.\n[goal:complete]", events = { edit, git_st } })
	assert_eq(act_git, "continue") -- requested review, not complete

	-- Failing command -> edit sole pending file -> exact rerun passes -> completes immediately
	local s_rec = goal.new("fix test", { max_turns = 4 })
	local fail_cmd = event("run", { command = "pytest -q" }, false, "1 failed\n")
	local pass_cmd = event("run", { command = "pytest -q" }, true, "1 passed\n")
	assert_eq(goal.finish(s_rec, { text = "Fixed.\n[goal:complete]", events = { fail_cmd, edit, pass_cmd } }), "complete")

	-- Deleted file doesn't deadlock waiting for reread; passing check completes
	local s_del = goal.new("remove obsolete file", { max_turns = 4 })
	local del = event("apply_patch", { path = "old.txt", type = "delete_file" }, true)
	assert_eq(goal.finish(s_del, { text = "Removed.\n[goal:complete]", events = { del, pass_cmd } }), "complete")
end)

test("a failed attached goal check gets one repair with fresh verification", function()
	local check = "make test"
	local edit = event("apply_patch", { path = "a.lua" }, true)
	local failed = event("run", { command = check }, false)
	failed.call_id = "verify-1:2"
	local function new()
		return goal.new("fix the regression", { check = check, max_turns = 4 })
	end
	local done = { text = "Done.\n[goal:complete]", events = { edit, failed } }
	local s = new()
	local action, prompt = goal.finish(s, done)
	assert_eq(action, "continue")
	assert_contains(prompt, "required check")
	assert_eq(s.verified, false)
	assert_eq(s.repair_sent, true)
	local pass = event("run", { command = check }, true)
	assert_eq(goal.finish(s, { text = done.text, events = { edit, pass } }), "complete")

	s = new()
	assert_eq(goal.finish(s, done), "continue")
	assert_eq(goal.finish(s, done), "paused")
	assert_eq(goal.finish(new(), done, { queued = true }), "yield")
	assert_eq(goal.finish(new(), done, { cancelled = true }), "paused")
	assert_eq(goal.finish(new(), done, { plan_only = true }), "paused")
	assert_eq(goal.finish(new(), { text = "[goal:blocked]", events = done.events }), "paused")
	assert_eq(goal.finish(goal.new("fix", { check = check, max_turns = 1 }), done), "limited")

	local other = event("run", { command = "another check" }, false)
	other.call_id = "verify-1:3"
	for _, events in ipairs({
		{ failed }, { edit, other }, { edit, failed, edit },
		{ edit, event("run", { command = check }, false) },
	}) do
		assert_eq(goal.finish(new(), { text = done.text, events = events }), "paused")
	end
	failed.call_id = 42
	assert_eq(goal.finish(new(), done), "paused")
	failed.call_id = "verify-1:2"
	failed.result.summary = "timed out"
	assert_eq(goal.finish(new(), done), "paused")
end)

test("commands.dispatch handles full /goal command lifecycle", function()
	local s = session_module.create({ session_id = "goal-cmd-test" })
	local logs = { muted = {}, errors = {}, blocks = {} }
	local ui = {
		muted = function(t) logs.muted[#logs.muted + 1] = t end,
		error = function(t) logs.errors[#logs.errors + 1] = t end,
		block = function(t) logs.blocks[#logs.blocks + 1] = t end,
		status = function() end,
	}

	assert_eq(commands.dispatch("/goal", s, ui), false)
	assert_contains(logs.blocks[#logs.blocks], "No active goal")

	assert_eq(commands.dispatch('/goal --turns 6 --check "make test" Refactor parser', s, ui), "run")
	assert(s.goal and s.goal.status == "active")
	assert_eq(s.goal.max_turns, 6)
	assert_eq(s.goal.check, "make test")
	assert_contains(s.messages[#s.messages].text, "Refactor parser")
	assert_contains(s.messages[#s.messages].text, "<goal-mode>")

	assert_eq(commands.dispatch("/goal status", s, ui), false)
	assert_contains(logs.blocks[#logs.blocks], "Refactor parser")
	assert_contains(logs.blocks[#logs.blocks], "make test")

	assert_eq(commands.dispatch("/goal pause", s, ui), false)
	assert_eq(s.goal.status, "paused")

	assert_eq(commands.dispatch("/goal budget --turns 10 --minutes 30", s, ui), false)
	assert_eq(s.goal.max_turns, 10)
	assert_eq(s.goal.max_minutes, 30)

	assert_eq(commands.dispatch("/goal resume focus on lexer too", s, ui), "run")
	assert_eq(s.goal.status, "active")
	assert_eq(s.goal.steering_notes[1], "focus on lexer too")

	assert_eq(commands.dispatch("/goal check off", s, ui), false)
	assert_eq(s.goal.check, nil)

	assert_eq(commands.dispatch("/goal stop", s, ui), false)
	assert_eq(s.goal.status, "cancelled")

	assert_eq(commands.dispatch("/goal clear", s, ui), false)
	assert_eq(s.goal, nil)
end)

test("session save/load restores active goal as paused and preserves usage & steering", function()
	local tmp = os.tmpname()
	local s = session_module.create({ session_id = "goal-persist-test" })
	s.goal = goal.new("Ship durable goals", { check = "make test", max_turns = 8, max_minutes = 45, max_tokens = 250000 })
	s.goal.verified = true
	s.goal.turns_used = 2
	s.goal.usage.total_tokens = 12345
	goal.record_steering(s.goal, "keep output concise")
	assert(s:save(tmp))

	local loaded = session_module.create({ session_id = "other" })
	assert(loaded:load(tmp))
	os.remove(tmp)

	assert(loaded.goal, "goal should be restored")
	assert_eq(loaded.goal.objective, "Ship durable goals")
	assert_eq(loaded.goal.status, "paused", "active goal must restore paused after restart")
	assert_eq(loaded.goal.verified, false, "verified must reset after restart")
	assert_contains(loaded.goal.pause_reason, "restored after restart")
	assert_eq(loaded.goal.turns_used, 2)
	assert_eq(loaded.goal.max_turns, 8)
	assert_eq(loaded.goal.usage.total_tokens, 12345)
	assert_eq(loaded.goal.steering_notes[1], "keep output concise")

	loaded:clear()
	assert_eq(loaded.goal, nil)
end)

test("compaction preserves durable goal objective and re-anchors active goal guidance", function()
	local s = session_module.create({ session_id = "goal-compact-test" })
	s.goal = goal.new("Implement /goal cleanly", { check = "make test" })
	goal.record_steering(s.goal, "do not break existing tests")
	s:add_user("Implement /goal cleanly")
	s:add_assistant("Working on it.")

	local prompt = compaction._build_summary_prompt(s.messages, nil, s)
	assert_contains(prompt, "<durable-goal>")
	assert_contains(prompt, "Implement /goal cleanly")
	assert_contains(prompt, "Required verification command: make test")
	assert_contains(prompt, "do not break existing tests")

	-- Mock generate_summary to test full compaction.compact re-anchoring
	local orig_gen = compaction.generate_summary
	compaction.generate_summary = function() return "## Goal\nImplement /goal cleanly" end
	local ok, compacted = pcall(function() return compaction.compact(s, { force = true }) end)
	compaction.generate_summary = orig_gen
	assert(ok and compacted)
	assert_contains(s.messages[1].text, "<goal-mode>")
	assert_contains(s.messages[1].text, "Implement /goal cleanly")
	assert_contains(s.messages[1].text, "[goal:complete]")
end)

test("goal.run executes multi-turn staged repair end-to-end with core.run_session", function()
	local orig_cwd = uv.cwd()
	local tmpdir = assert(uv.fs_mkdtemp("/tmp/lca-goal-test-XXXXXX"))
	uv.chdir(tmpdir)
	local providers = require("agent.providers")
	local orig_load = providers.load
	local ok, err = pcall(function()
		fs.write_file("value.txt", "broken\n")
		local check = 'test "$(cat value.txt)" = fixed'
		local script = {
			fixture.response('<tool_call name="run">\n' .. json.encode({ command = check }) .. '\n</tool_call>'),
			fixture.response("Reproduced failure; will patch next.\n[goal:continue]"),
			fixture.response('<tool_call name="apply_patch">\n' .. json.encode({
				path = "value.txt", type = "update_file", diff = "@@\n-broken\n+fixed",
			}) .. '\n</tool_call>'),
			fixture.response("Patched and verified.\n[goal:complete]"),
		}
		providers.load = function()
			return {
				complete = function()
					return assert(table.remove(script, 1), "unexpected model call")
				end,
			}
		end
		local core = require("agent.core")
		local s = session_module.create({ session_id = "goal-e2e" })
		s.goal = goal.new("Fix value.txt", { check = check, max_turns = 4 })
		s:add_user(goal.start_prompt(s.goal))

		local action, turns = goal.run(s, s.goal, function(sess)
			return core.run_session(sess, nil, nil, nil, nil, { verify_command = check })
		end)
		assert_eq(action, "complete")
		assert_eq(#turns, 2)
		assert_eq(#script, 0)
		assert_eq(s.goal.status, "completed")
		assert_eq(fs.read_file("value.txt"), "fixed\n")
	end)
	providers.load = orig_load
	uv.chdir(orig_cwd)
	os.execute("rm -rf " .. require("agent.util.shell").quote(tmpdir))
	if not ok then error(err) end
end)

test("tui.run auto-dispatches /goal across turns, strips markers, renders badge, and reports status", function()
	local orig_cwd = uv.cwd()
	local tmpdir = assert(uv.fs_mkdtemp("/tmp/lca-goal-tui-XXXXXX"))
	uv.chdir(tmpdir)
	local tui = require("agent.tui")
	local providers = require("agent.providers")
	local orig_load = providers.load
	local orig_start_io = tui.App.start_io
	local orig_stop_io = tui.App.stop_io
	local orig_pump = tui.App.pump
	local ok, err = pcall(function()
		fs.write_file("value.txt", "broken\n")
		local check = 'test "$(cat value.txt)" = fixed'
		local script = {
			fixture.response('<tool_call name="run">\n' .. json.encode({ command = check }) .. '\n</tool_call>'),
			fixture.response("Found broken value.\n[goal:continue]"),
			fixture.response('<tool_call name="apply_patch">\n' .. json.encode({
				path = "value.txt", type = "update_file", diff = "@@\n-broken\n+fixed",
			}) .. '\n</tool_call>'),
			fixture.response("All fixed and verified.\n[goal:complete]"),
		}
		providers.load = function()
			return {
				complete = function()
					return assert(table.remove(script, 1), "unexpected model call")
				end,
			}
		end
		local backend = { output = {}, raw = false }
		function backend:is_tty() return true end
		function backend:supports_color() return false end
		function backend:size() return 80, 24 end
		function backend:write(v) self.output[#self.output + 1] = tostring(v or "") end
		function backend:flush() end
		function backend:enable_raw() self.raw = true; return true end
		function backend:disable_raw() self.raw = false; return true end

		local orig_next_submission = tui.App.next_submission
		local queued_lines = {
			"/goal --turns 4 --check '" .. check .. "' Fix value.txt",
			"/goal status",
			"/exit",
		}
		tui.App.start_io = function() end
		tui.App.stop_io = function() end
		tui.App.pump = function() end
		tui.App.next_submission = function(self)
			if #self.submitted > 0 then return table.remove(self.submitted, 1) end
			return table.remove(queued_lines, 1)
		end

		local s = session_module.create({ session_id = "goal-tui-e2e" })
		local ran, run_err = tui.run({
			session = s,
			backend = backend,
			history_path = tmpdir .. "/.lca-history",
		})
		tui.App.next_submission = orig_next_submission
		assert(ran, tostring(run_err))
		assert_eq(#script, 0, "all scripted responses should be consumed")
		assert(s.goal and s.goal.status == "completed", "goal should complete in TUI")
		assert_eq(s.goal.turns_used, 2)
		assert_eq(fs.read_file("value.txt"), "fixed\n")
		local rendered = table.concat(backend.output)
		assert_contains(rendered, "All fixed and verified.")
		assert(not rendered:find("[goal:complete]", 1, true), "control marker should be stripped from TUI output")
		assert_contains(rendered, "goal ✓")
		assert_contains(rendered, "objective: Fix value.txt")
	end)
	tui.App.start_io = orig_start_io
	tui.App.stop_io = orig_stop_io
	tui.App.pump = orig_pump
	providers.load = orig_load
	uv.chdir(orig_cwd)
	os.execute("rm -rf " .. require("agent.util.shell").quote(tmpdir))
	if not ok then error(err) end
end)

test("tui.run yields to queued /goal pause instead of auto-dispatching", function()
	local orig_cwd = uv.cwd()
	local tmpdir = assert(uv.fs_mkdtemp("/tmp/lca-goal-tui-yield-XXXXXX"))
	uv.chdir(tmpdir)
	local tui = require("agent.tui")
	local providers = require("agent.providers")
	local orig_load = providers.load
	local orig_start_io = tui.App.start_io
	local orig_stop_io = tui.App.stop_io
	local orig_pump = tui.App.pump
	local orig_next_submission = tui.App.next_submission
	local ok, err = pcall(function()
		fs.write_file("value.txt", "broken\n")
		local check = 'test "$(cat value.txt)" = fixed'
		local script = {
			fixture.response('<tool_call name="run">\n' .. json.encode({ command = check }) .. '\n</tool_call>'),
			fixture.response("Reproduced; ready for turn 2.\n[goal:continue]"),
		}
		providers.load = function()
			return {
				complete = function()
					return assert(table.remove(script, 1), "unexpected model call after queued /goal pause")
				end,
			}
		end
		local backend = { output = {}, raw = false }
		function backend:is_tty() return true end
		function backend:supports_color() return false end
		function backend:size() return 80, 24 end
		function backend:write(v) self.output[#self.output + 1] = tostring(v or "") end
		function backend:flush() end
		function backend:enable_raw() self.raw = true; return true end
		function backend:disable_raw() self.raw = false; return true end

		-- Pre-queue /goal pause + /exit right behind /goal so #app.submitted > 0 at end of turn 1
		tui.App.start_io = function(self)
			self.submitted[#self.submitted + 1] = "/goal --turns 4 --check '" .. check .. "' Fix value.txt"
			self.submitted[#self.submitted + 1] = "/goal pause"
			self.submitted[#self.submitted + 1] = "/exit"
		end
		tui.App.stop_io = function() end
		tui.App.pump = function() end
		tui.App.next_submission = function(self)
			if #self.submitted > 0 then return table.remove(self.submitted, 1) end
			return nil
		end

		local s = session_module.create({ session_id = "goal-tui-yield" })
		local ran, run_err = tui.run({
			session = s,
			backend = backend,
			history_path = tmpdir .. "/.lca-history",
		})
		assert(ran, tostring(run_err))
		assert_eq(#script, 0)
		assert(s.goal and s.goal.status == "paused", "goal should be paused by queued /goal pause")
		assert_eq(s.goal.turns_used, 1, "should not auto-dispatch turn 2 while input is queued")
	end)
	tui.App.start_io = orig_start_io
	tui.App.stop_io = orig_stop_io
	tui.App.pump = orig_pump
	tui.App.next_submission = orig_next_submission
	providers.load = orig_load
	uv.chdir(orig_cwd)
	os.execute("rm -rf " .. require("agent.util.shell").quote(tmpdir))
	if not ok then error(err) end
end)

io.write(string.format("\nResult: %d passed, %d failed\n", passed, failed))
if failed > 0 then os.exit(1) end
