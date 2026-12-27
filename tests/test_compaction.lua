#!/usr/bin/env lua

local script_dir = arg[0]:match("^(.*)/[^/]+$") or "."
local project_dir = script_dir .. "/.."
package.path = project_dir .. "/lua/?.lua;" .. project_dir .. "/lua/?/init.lua;" .. project_dir .. "/lua/?/?.lua;" .. package.path
pcall(require, "luarocks.loader")

local compaction = require("agent.compaction")

local passed = 0
local failed = 0

local function green(s) return "\27[32m" .. s .. "\27[0m" end
local function red(s) return "\27[31m" .. s .. "\27[0m" end
local function dim(s) return "\27[2m" .. s .. "\27[0m" end

local function assert_eq(actual, expected, message)
	if actual ~= expected then
		error((message or "values differ") .. "\nexpected: " .. tostring(expected) .. "\nactual: " .. tostring(actual))
	end
end

local function assert_contains(text, needle, message)
	if not tostring(text or ""):find(needle, 1, true) then
		error((message or "missing text") .. ": " .. needle)
	end
end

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

io.write("\n" .. dim("═══ Compaction Tests ═══") .. "\n\n")

run_test("file operations distinguish read-only and modified files", function()
	local details = compaction.file_operations({
		{
			role = "assistant",
			text = table.concat({
				'<tool_call name="read">',
				'{"path":"README.md"}',
				"</tool_call>",
				'<tool_call name="edit">',
				'{"path":"app.lua","start_line":1,"end_line":1}',
				"print('hi')",
				"</tool_call>",
			}, "\n"),
		},
		{
			role = "user",
			tool_name = "write",
			text = '<tool_result name="write" status="ok" path="README.md">ok</tool_result>',
		},
	})

	assert_eq(#details.read_files, 0, "README.md was modified, so it should not remain read-only")
	assert_eq(#details.modified_files, 2)
	assert_eq(details.modified_files[1], "README.md")
	assert_eq(details.modified_files[2], "app.lua")
end)

run_test("coalesced slimmed history carries file operation tags", function()
	local session = {
		messages = {
			{ role = "user", text = "start" },
			{
				role = "user",
				tool_name = "read",
				slimmed = true,
				text = '<tool_result name="read" status="ok" path="README.md">old read</tool_result>',
			},
			{
				role = "user",
				tool_name = "edit",
				slimmed = true,
				text = '<tool_result name="edit" status="ok" path="app.lua">old edit</tool_result>',
			},
			{ role = "user", text = "recent 1" },
			{ role = "assistant", text = "recent 2" },
		},
	}

	local changed = compaction.coalesce_slimmed_history(session, {
		target_messages = 3,
		keep_recent_messages = 2,
	})
	assert_eq(changed, true)
	local text = table.concat((function()
		local parts = {}
		for _, message in ipairs(session.messages) do
			parts[#parts + 1] = message.text or ""
		end
		return parts
	end)(), "\n")
	assert_contains(text, "<read-files>")
	assert_contains(text, "README.md")
	assert_contains(text, "<modified-files>")
	assert_contains(text, "app.lua")
end)

run_test("slimming preserves recent read working set per path", function()
	local big_read = '<tool_result name="read" status="ok" path="app.lua">' .. string.rep("x", 5000) .. "</tool_result>"
	local session = {
		messages = {
			{ role = "user", text = "start" },
			{ role = "user", tool_name = "read", text = big_read },
			{ role = "user", tool_name = "read", text = big_read },
			{ role = "user", tool_name = "read", text = big_read },
			{ role = "user", tool_name = "read", text = big_read },
			{ role = "assistant", text = "recent" },
		},
		estimated_session_tokens = function(self)
			local total = 0
			for _, message in ipairs(self.messages) do
				total = total + math.ceil(#(message.text or "") / 4)
			end
			return total
		end,
	}

	local slimmed, changed = compaction.slim_history(session, {
		keep_recent_messages = 1,
		keep_reads_per_path = 2,
		large_message_bytes = 1000,
		target_session_tokens = 1,
	})
	assert_eq(slimmed, true)
	assert_eq(changed, 2)
	if session.messages[4].slimmed or session.messages[5].slimmed then
		error("latest two app.lua reads should remain exact")
	end
	if not session.messages[2].slimmed or not session.messages[3].slimmed then
		error("older reads should still be eligible for slimming")
	end
end)

run_test("coalescing never discards native call or output transactions", function()
	local session = {
		messages = {
			{ role = "user", text = "start" },
			{ role = "assistant", text = "[slimmed]", slimmed = true, provider_items = {
				{ type = "function_call", call_id = "call_pair", name = "read", arguments = "{}" },
			} },
			{ role = "user", text = "[slimmed result]", tool_name = "read", native_call_id = "call_pair", slimmed = true },
			{ role = "user", text = "old plain", slimmed = true },
			{ role = "assistant", text = "recent" },
		},
	}
	compaction.coalesce_slimmed_history(session, { target_messages = 3, keep_recent_messages = 1 })
	local found_call, found_output = false, false
	for _, message in ipairs(session.messages) do
		if message.native_call_id == "call_pair" then found_output = true end
		for _, item in ipairs(message.provider_items or {}) do
			if item.type == "function_call" and item.call_id == "call_pair" then found_call = true end
		end
	end
	assert_eq(found_call, true)
	assert_eq(found_output, true)
end)

run_test("only tool-heavy updates use a concise handoff", function()
	local function prompt(extra, previous)
		local messages = {
			{ role = "user", text = string.rep("p", 16384) },
			{ role = "assistant", text = string.rep("a", 16384) },
			{ role = "user", tool_name = "read", text = string.rep("x", 4096) },
			{ role = "user", tool_name = "run", text = string.rep("y", extra) },
		}
		return compaction._build_summary_prompt(messages, previous, {})
	end
	local first = prompt(4096, nil)
	local small = prompt(4095, "previous result")
	local large = prompt(4096, "previous result")
	assert_contains(first, "Create a structured context checkpoint")
	assert_contains(small, "Update the existing structured summary")
	assert_contains(large, "Aim for 350 words")
	assert_contains(large, "Prefer completeness over the word target")
	for _, text in ipairs({ small, large }) do
		assert_contains(text, "<previous-summary>\nprevious result\n</previous-summary>")
		assert_contains(text, "Preserve unfinished obligations")
		assert_contains(text, "historical evidence")
		assert_contains(text, "user non-goals")
	end
end)

run_test("large Astra checkpoints preserve the prefix and all checkpoints disable tool selection", function()
	local providers = require("agent.providers")
	local core = require("agent.core")
	local codex = require("agent.providers.codex")
	local json = require("agent.util.json")
	local load, complete = providers.load, core.complete_logged
	local function capture(model, bytes, scope)
		local history = { { role = "user", text = string.rep("a", bytes) } }
		local session = {
			model = model, tool_scope = scope, id = "same-session", reasoning_effort = "high",
			get_system_prompt = function() return "Original instructions\n\nOriginal guidance" end,
		}
		local body
		providers.load = function() return {} end
		core.complete_logged = function(_, request)
			body = json.decode(codex._request_body(request))
			return { text = "Summary" }
		end
		local ok, result = pcall(compaction.generate_summary, history, "Earlier evidence", session)
		providers.load, core.complete_logged = load, complete
		assert(ok, result)
		assert_eq(result, "Summary")
		assert_eq(#history, 1)
		return body
	end

	local model = "gpt-6.3-astra"
	local body = capture(model, 48000)
	assert_eq(body.instructions, "Original instructions")
	assert_eq(body.input[1].content[1].text, "Original guidance")
	assert_eq(body.input[2].content[1].text, string.rep("a", 48000))
	assert_contains(body.input[3].content[1].text, "Earlier evidence")
	assert_contains(body.input[3].content[1].text, "Preserve unfinished obligations")
	assert_eq(body.input[4].role, "developer")
	assert_contains(body.input[4].content[1].text, "summarization assistant")
	assert_eq(body.tool_choice, "none")
	assert_eq(body.reasoning.effort, "high")
	local small = capture(model, 47996)
	assert_eq(#small.input, 1)
	assert_eq(small.tool_choice, "none")
	local other = capture("other", 48000)
	assert_eq(#other.input, 1)
	assert_eq(other.tool_choice, "none")
	local web = capture(model, 48000, "web_only")
	assert_eq(web.tool_choice, "none")
	assert_eq(#web.tools, 1)
	assert_eq(web.tools[1].type, "web_search")
	local scoped = capture(model, 48000, "local_only")
	assert_eq(#scoped.input, 1)
	assert_eq(scoped.tool_choice, "none")
	for _, tool in ipairs(scoped.tools) do assert(tool.type ~= "web_search") end
	assert_eq(capture(model, 48000, "none").tools, nil)
end)

run_test("summary prompt includes recent turn ast evidence", function()
	local prompt = compaction._build_summary_prompt(
		{
			{ role = "user", text = "create app" },
			{ role = "assistant", text = "done" },
		},
		nil,
		{
			last_turn_ast_summary = "intent=ok(create app)\nchanges=ok(1 file saved  app.lua)\nverify=error(1 check)",
		},
		{}
	)
	assert_contains(prompt, "<recent-turn-ast>")
	assert_contains(prompt, "changes=ok(1 file saved  app.lua)")
	assert_contains(prompt, "Use it as grounding evidence")
end)

run_test("active-turn compaction keeps the complete current tool exchange", function()
	local original_generate = compaction.generate_summary
	compaction.generate_summary = function()
		return "## Goal\nkeep latest correction"
	end
	local session = {
		messages = {
			{ role = "user", text = "old request" },
			{ role = "assistant", text = "old response" },
			{ role = "user", text = "latest correction" },
			{ role = "assistant", text = '<tool_call name="read">\n{"path":"app.lua"}\n</tool_call>' },
			{ role = "user", tool_name = "read", text = '<tool_result name="read" status="ok" path="app.lua">exact contents</tool_result>' },
		},
		last_usage = { total_tokens = 9999, message_index = 4 },
		estimated_session_tokens = function(self)
			return compaction.estimate_total(self.messages)
		end,
	}

	local ok, compacted, removed = pcall(function()
		return compaction.compact(session, {
			bypass_threshold = true,
			keep_recent_tokens = 1,
			preserve_active_turn = true,
		})
	end)
	compaction.generate_summary = original_generate
	if not ok then error(compacted) end
	assert_eq(compacted, true)
	assert_eq(removed, 2)
	assert_eq(session.messages[3].text, "latest correction")
	assert_contains(session.messages[4].text, '<tool_call name="read">')
	assert_contains(session.messages[5].text, "exact contents")
	assert_eq(session.last_usage, nil, "compaction must invalidate usage tied to old message indices")
end)

run_test("active-turn compaction ignores harness notices when locating the human turn", function()
	local original_generate = compaction.generate_summary
	compaction.generate_summary = function()
		return "## Goal\nold turn summary"
	end
	local session = {
		messages = {
			{ role = "user", text = "old request" },
			{ role = "assistant", text = "old response" },
			{ role = "user", text = "real human prompt: preserve this constraint" },
			{ role = "assistant", text = '<tool_call name="read">\n{"path":"a.lua"}\n</tool_call>' },
			{ role = "user", tool_name = "read", text = '<tool_result name="read" status="ok" path="a.lua">body</tool_result>' },
			{ role = "user", harness_notice = true, text = "Read-only batch cap reached: deferred 2 calls." },
			{ role = "assistant", text = '<tool_call name="read">\n{"path":"b.lua"}\n</tool_call>' },
			{ role = "user", tool_name = "read", text = '<tool_result name="read" status="ok" path="b.lua">body2</tool_result>' },
		},
		estimated_session_tokens = function(self)
			return compaction.estimate_total(self.messages)
		end,
	}

	local ok, compacted, removed = pcall(function()
		return compaction.compact(session, {
			bypass_threshold = true,
			keep_recent_tokens = 1,
			preserve_active_turn = true,
		})
	end)
	compaction.generate_summary = original_generate
	if not ok then error(compacted) end
	assert_eq(compacted, true)
	assert_eq(removed, 2)
	assert_eq(session.messages[3].text, "real human prompt: preserve this constraint")
	assert_eq(session.messages[6].harness_notice, true)
end)

run_test("file operations and slimming read structured tool_meta and provider_items without XML", function()
	local details = compaction.file_operations({
		{
			role = "assistant",
			text = "",
			provider_items = {
				{ type = "function_call", call_id = "c1", name = "read", arguments = '{"path":"src/a.lua"}' },
				{ type = "function_call", call_id = "c2", name = "apply_patch", arguments = '{"path":"src/b.lua","type":"update_file"}' },
			},
		},
		{
			role = "user",
			tool_name = "read",
			tool_meta = { path = "src/c.lua", status = "ok" },
			text = "plain body without xml attributes",
		},
	})
	assert_eq(#details.read_files, 2)
	assert_eq(details.read_files[1], "src/a.lua")
	assert_eq(details.read_files[2], "src/c.lua")
	assert_eq(#details.modified_files, 1)
	assert_eq(details.modified_files[1], "src/b.lua")
end)

io.write("\n" .. dim("─────────────────────────────────────") .. "\n")
io.write(string.format("  %s passed, %s failed\n\n",
	green(tostring(passed)), failed > 0 and red(tostring(failed)) or tostring(failed)))

os.exit(failed > 0 and 1 or 0)
