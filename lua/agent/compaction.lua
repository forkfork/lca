local providers = require("agent.providers")
local context_limits = require("agent.context_limits")
local protocol = require("agent.tool_protocol")
local operational_state = require("agent.operational_state")
local json = require("agent.util.json")

local compaction = {}

local KEEP_RECENT_TOKENS = 20000
local SLIM_KEEP_RECENT_MESSAGES = 8
local SLIM_LARGE_MESSAGE_BYTES = 6000
local SLIM_TARGET_SESSION_TOKENS = 50000
local SLIM_TARGET_MESSAGES = 160
local SLIM_KEEP_READS_PER_PATH = 8

local SUMMARIZATION_SYSTEM_PROMPT = "You are a context summarization assistant. Your task is to read a conversation between a user and an AI coding assistant, then produce a structured summary following the exact format specified.\n\nDo NOT continue the conversation. Do NOT respond to any questions in the conversation. ONLY output the structured summary."

local SUMMARIZATION_PROMPT = [[The messages above are a conversation to summarize. Create a structured context checkpoint summary that another LLM will use to continue the work.

Use this EXACT format:

## Goal
[What is the user trying to accomplish? Can be multiple items if the session covers different tasks.]

## Constraints & Preferences
- [Any constraints, preferences, or requirements mentioned by user]
- [Or "(none)" if none were mentioned]

## Progress
### Done
- [x] [Completed tasks/changes]

### In Progress
- [ ] [Current work]

### Blocked
- [Issues preventing progress, if any]

## Key Decisions
- **[Decision]**: [Brief rationale]

## Next Steps
1. [Ordered list of what should happen next]

## Critical Context
- [Any data, examples, or references needed to continue]
- [Or "(none)" if not applicable]

Keep each section concise. Preserve exact file paths, function names, and error messages.]]

local UPDATE_SUMMARIZATION_PROMPT = [[The messages above are NEW conversation messages to incorporate into the existing summary provided in <previous-summary> tags.

Update the existing structured summary with new information. RULES:
- PRESERVE all existing information from the previous summary
- ADD new progress, decisions, and context from the new messages
- UPDATE the Progress section: move items from "In Progress" to "Done" when completed
- UPDATE "Next Steps" based on what was accomplished
- PRESERVE exact file paths, function names, and error messages
- If something is no longer relevant, you may remove it

Use this EXACT format:

## Goal
[Preserve existing goals, add new ones if the task expanded]

## Constraints & Preferences
- [Preserve existing, add new ones discovered]

## Progress
### Done
- [x] [Include previously done items AND newly completed items]

### In Progress
- [ ] [Current work - update based on progress]

### Blocked
- [Current blockers - remove if resolved]

## Key Decisions
- **[Decision]**: [Brief rationale] (preserve all previous, add new)

## Next Steps
1. [Update based on current state]

## Critical Context
- [Preserve important context, add new if needed]

Keep each section concise. Preserve exact file paths, function names, and error messages.]]

local CONCISE_UPDATE_PROMPT = [[Write a concise, self-contained handoff for the next agent.
Aim for 350 words.
Use headings Goal, Constraints, Progress, Decisions, Next steps and Evidence.
Merge the previous summary with new events.
Keep the current objective, scope, prohibitions, precise paths, phase, blockers, remaining work and required verification.
Preserve concrete before/after observations, counts, command outcomes and evidence references needed to answer the user.
Include reproducible commands once.
Omit repeated logs, code listings, superseded plans and disposable paths unless still needed.
Prefer completeness over the word target.]]

-- Large user messages and prior checkpoints alone should not change the format.
local function update_prompt(messages)
	local tool_bytes = 0
	for _, message in ipairs(messages) do
		if message.role == "user" and message.tool_name then
			tool_bytes = tool_bytes + #(message.text or "")
			if tool_bytes >= 8 * 1024 then return CONCISE_UPDATE_PROMPT end
		end
	end
	return UPDATE_SUMMARIZATION_PROMPT
end

local serialize_messages

local function recent_turn_ast_block(session)
	if type(session) ~= "table" or type(session.last_turn_ast_summary) ~= "string" or session.last_turn_ast_summary == "" then
		return nil
	end
	return table.concat({
		"<recent-turn-ast>",
		"Machine-derived execution summary for the most recent turn. Use it as grounding evidence for status, files changed, verification, cancellation, and failures. Do not quote it wholesale.",
		session.last_turn_ast_summary,
		"</recent-turn-ast>",
	}, "\n")
end

local function build_summary_prompt(messages_to_summarize, previous_summary, session, replay)
	local conversation_text = replay and "Use the preceding conversation." or serialize_messages(messages_to_summarize)

	local prompt_text = "<conversation>\n" .. conversation_text .. "\n</conversation>\n\n"
	local operational = operational_state.render(session or {})
	if operational ~= "" then prompt_text = prompt_text .. operational .. "\n\n" end
	if type(session) == "table" and type(session.goal) == "table" then
		local goal_block = require("agent.goal").compaction_block(session.goal)
		if goal_block then
			prompt_text = prompt_text .. goal_block .. "\n\n"
		end
	end
	local ast_block = recent_turn_ast_block(session)
	if ast_block then
		prompt_text = prompt_text .. ast_block .. "\n\n"
	end
	if previous_summary then
		prompt_text = prompt_text .. "<previous-summary>\n" .. previous_summary .. "\n</previous-summary>\n\n"
	end
	if replay then
		prompt_text = prompt_text .. [[Write a compact handoff. Record the goal, constraints, completed work, decisions, evidence and next steps. Merge prior context, omit empty sections and avoid repeating facts. For simple handoffs aim for 120 words. Preserve required details even when longer.]]
	elseif previous_summary then
		prompt_text = prompt_text .. update_prompt(messages_to_summarize)
	else
		prompt_text = prompt_text .. SUMMARIZATION_PROMPT
	end

	return prompt_text .. [[

Preserve unfinished obligations explicitly: required checks that have not run, unresolved failures, blocked work, and jobs whose results have not been inspected. Distinguish a historical failed attempt from an unresolved obligation using later evidence, including successful retries with changed tool options. Do not turn receipt retention into a requirement to repeat work.
In Constraints & Preferences, retain explicit user non-goals, prohibitions, and scope limits; quote the critical wording and note any later instruction that superseded it. Do not silently drop them as irrelevant.
In Key Decisions, retain the rejected alternative, why it was ruled out, and the evidence reference when available. Distinguish an observed fact from an agent hypothesis.
In Critical Context, keep exact evidence references and their limits. A command that passed before a later relevant edit is historical evidence, not verification of the edited workspace. Read-only inspection alone does not invalidate a passing check. Do not promote an unexecuted check or a running job to success.
Compress narrative before these obligations. Tool-derived operational state is supplied separately to the continuing agent; do not rewrite it into broader claims of completion.]]
end

function compaction.estimate_tokens(message)
	local text = message.text or ""
	return math.ceil(#text / 4)
end

function compaction.estimate_total(messages)
	local total = 0
	for _, msg in ipairs(messages) do
		total = total + compaction.estimate_tokens(msg)
	end
	return total
end

local function attr(text, name)
	return tostring(text or ""):match(name .. '="([^"]*)"')
end

local function tool_meta_field(message, name)
	if type(message) == "table" and type(message.tool_meta) == "table" and message.tool_meta[name] ~= nil then
		return tostring(message.tool_meta[name])
	end
	return attr(type(message) == "table" and message.text or "", name)
end

local function line_count(text)
	local count = 0
	for _ in tostring(text or ""):gmatch("\n") do
		count = count + 1
	end
	return count
end

local function compact_command(value, max_len)
	value = tostring(value or ""):gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
	max_len = max_len or 100
	if #value > max_len then
		value = value:sub(1, max_len - 3) .. "..."
	end
	return value
end

local function summarize_assistant_tool_calls(text)
	local calls = protocol.extract_all_tool_calls(text or "")
	if #calls == 0 then
		return nil
	end
	local lines = { "[old assistant tool calls slimmed]" }
	for _, call in ipairs(calls) do
		local args = call.args or {}
		local detail = call.name
		if args.path then
			detail = detail .. " path=" .. tostring(args.path)
		elseif args.command then
			detail = detail .. " command=" .. compact_command(args.command)
		elseif args.pattern then
			detail = detail .. " pattern=" .. tostring(args.pattern)
		end
		local raw = args._raw_content or args.content
		if raw and raw ~= "" then
			detail = detail .. " content_omitted=" .. tostring(#raw) .. " bytes"
		end
		lines[#lines + 1] = "- " .. detail
	end
	return table.concat(lines, "\n")
end

local function add_sorted(set, out)
	local values = {}
	for value in pairs(set) do
		values[#values + 1] = value
	end
	table.sort(values)
	for _, value in ipairs(values) do
		out[#out + 1] = value
	end
end

local function file_ops_from_message(message, ops)
	if not message then return end
	local text = message.text or ""
	if message.role == "assistant" then
		local had_native_calls = false
		if type(message.provider_items) == "table" then
			for _, item in ipairs(message.provider_items) do
				if type(item) == "table" and item.type == "function_call" and type(item.name) == "string" then
					had_native_calls = true
					local ok, args = pcall(json.decode, tostring(item.arguments or "{}"))
					local path = ok and type(args) == "table" and args.path and tostring(args.path) or nil
					if path and path ~= "" then
						if item.name == "read" then
							ops.read[path] = true
						elseif item.name == "apply_patch" or item.name == "edit" or item.name == "multi_edit" or item.name == "write" then
							ops.modified[path] = true
						end
					end
				end
			end
		end
		if not had_native_calls then
			for _, call in ipairs(protocol.extract_all_tool_calls(text)) do
				local args = call.args or {}
				local path = args.path and tostring(args.path) or nil
				if path and path ~= "" then
					if call.name == "read" then
						ops.read[path] = true
					elseif call.name == "apply_patch" or call.name == "edit" or call.name == "multi_edit" or call.name == "write" then
						ops.modified[path] = true
					end
				end
			end
		end
	elseif message.tool_name then
		local path = tool_meta_field(message, "path")
		if path and path ~= "" then
			if message.tool_name == "read" then
				ops.read[path] = true
			elseif message.tool_name == "apply_patch" or message.tool_name == "edit" or message.tool_name == "multi_edit" or message.tool_name == "write" then
				ops.modified[path] = true
			end
		end
	end
end

function compaction.file_operations(messages, previous)
	local ops = { read = {}, modified = {} }
	if previous then
		for _, path in ipairs(previous.read_files or previous.readFiles or {}) do
			ops.read[tostring(path)] = true
		end
		for _, path in ipairs(previous.modified_files or previous.modifiedFiles or {}) do
			ops.modified[tostring(path)] = true
		end
	end
	for _, message in ipairs(messages or {}) do
		file_ops_from_message(message, ops)
	end

	local read_files = {}
	local modified_files = {}
	for path in pairs(ops.modified) do
		ops.read[path] = nil
	end
	add_sorted(ops.read, read_files)
	add_sorted(ops.modified, modified_files)
	return {
		read_files = read_files,
		modified_files = modified_files,
	}
end

local function format_file_operations(details)
	if not details then return "" end
	local lines = {}
	if #(details.read_files or {}) > 0 then
		lines[#lines + 1] = "<read-files>"
		for _, path in ipairs(details.read_files) do
			lines[#lines + 1] = tostring(path)
		end
		lines[#lines + 1] = "</read-files>"
	end
	if #(details.modified_files or {}) > 0 then
		lines[#lines + 1] = "<modified-files>"
		for _, path in ipairs(details.modified_files) do
			lines[#lines + 1] = tostring(path)
		end
		lines[#lines + 1] = "</modified-files>"
	end
	if #lines == 0 then return "" end
	return table.concat(lines, "\n")
end

local function append_file_operations(text, details)
	local formatted = format_file_operations(details)
	if formatted == "" then
		return text
	end
	return tostring(text or "") .. "\n\n" .. formatted
end

local function summarize_tool_result(message)
	local text = message.text or ""
	local tool_name = message.tool_name or attr(text, "name") or "tool"
	local status = tool_meta_field(message, "status") or "ok"
	local path = tool_meta_field(message, "path")
	local command = tool_meta_field(message, "command")
	local header = '<tool_result name="' .. tostring(tool_name) .. '" status="' .. tostring(status) .. '"'
	if path then
		header = header .. ' path="' .. path .. '"'
	end
	if command then
		header = header .. ' command="' .. command .. '"'
	end
	header = header .. ">"

	local detail
	if tool_name == "read" and path then
		detail = "[old read result slimmed; re-read " .. path .. " if exact contents are needed; original was " .. tostring(#text) .. " bytes, " .. tostring(line_count(text)) .. " lines]"
	elseif tool_name == "run" and command then
		detail = "[old run result slimmed; command=" .. compact_command(command, 160) .. "; original was " .. tostring(#text) .. " bytes]"
	else
		detail = "[old " .. tostring(tool_name) .. " result slimmed; original was " .. tostring(#text) .. " bytes]"
	end
	return table.concat({ header, detail, "</tool_result>" }, "\n")
end

local function carries_native_protocol(message)
	if type(message) ~= "table" then return false end
	if message.native_call_id then return true end
	for _, item in ipairs(type(message.provider_items) == "table" and message.provider_items or {}) do
		if item.type == "function_call" or item.type == "function_call_output" then return true end
	end
	return false
end

function compaction.slim_history(session, opts)
	opts = opts or {}
	local messages = session.messages or {}
	local keep_recent = math.max(0, tonumber(opts.keep_recent_messages) or SLIM_KEEP_RECENT_MESSAGES)
	local keep_reads_per_path = math.max(1, tonumber(opts.keep_reads_per_path) or SLIM_KEEP_READS_PER_PATH)
	local max_bytes = math.max(1000, tonumber(opts.large_message_bytes) or SLIM_LARGE_MESSAGE_BYTES)
	local target_tokens = math.max(0, tonumber(opts.target_session_tokens) or SLIM_TARGET_SESSION_TOKENS)
	local recent_start = math.max(1, #messages - keep_recent + 1)
	local protected_read = {}
	local reads_seen_by_path = {}

	for i = #messages, 1, -1 do
		local message = messages[i]
		if message and message.tool_name == "read" then
			local path = tool_meta_field(message, "path")
			if path then
				local count = reads_seen_by_path[path] or 0
				if count < keep_reads_per_path then
					protected_read[i] = true
					reads_seen_by_path[path] = count + 1
				end
			end
		end
	end

	local changed = 0
	local bytes_removed = 0
	local details = {}
	local function replace_message(index, message, replacement, reason)
		if replacement and #replacement < #(message.text or "") then
			local original_bytes = #(message.text or "")
			local label = message.tool_name and ("tool:" .. tostring(message.tool_name)) or tostring(message.role or "message")
			local path = tool_meta_field(message, "path")
			message.text = replacement
			message.slimmed = true
			message.slimmed_from_bytes = original_bytes
			message.slimmed_reason = reason
			changed = changed + 1
			bytes_removed = bytes_removed + (original_bytes - #replacement)
			details[#details + 1] = {
				index = index,
				label = label,
				path = path,
				reason = reason,
				before = original_bytes,
				after = #replacement,
			}
			return true
		end
		return false
	end

	for i, message in ipairs(messages) do
		local text = message.text or ""
		if #text >= max_bytes and i < recent_start and not message.slimmed then
			local replacement
			if message.role == "assistant" and text:find("<tool_call", 1, true) then
				replacement = summarize_assistant_tool_calls(text)
			elseif message.tool_name then
				if message.tool_name ~= "read" or not protected_read[i] then
					replacement = summarize_tool_result(message)
				end
			end
			replace_message(i, message, replacement, "large-old-message")
		end
	end

	if target_tokens > 0 and session.estimated_session_tokens and session:estimated_session_tokens() > target_tokens then
		local candidates = {}
		for i, message in ipairs(messages) do
			local text = message.text or ""
			if i < recent_start and not message.slimmed and #text >= 1000 then
				if (message.tool_name == "read" and not protected_read[i])
					or (message.role == "assistant" and text:find("<tool_call", 1, true)) then
					candidates[#candidates + 1] = { index = i, bytes = #text, message = message }
				end
			end
		end
		table.sort(candidates, function(a, b) return a.bytes > b.bytes end)
		for _, candidate in ipairs(candidates) do
			if session:estimated_session_tokens() <= target_tokens then
				break
			end
			local message = candidate.message
			local replacement
			if message.role == "assistant" and (message.text or ""):find("<tool_call", 1, true) then
				replacement = summarize_assistant_tool_calls(message.text)
			elseif message.tool_name then
				replacement = summarize_tool_result(message)
			end
			replace_message(candidate.index, message, replacement, "target-budget")
		end
	end

	return changed > 0, changed, bytes_removed, details
end

local function message_brief(message)
	local label = message.tool_name and ("tool:" .. tostring(message.tool_name)) or tostring(message.role or "message")
	local text = tostring(message.text or ""):gsub("\r", ""):gsub("\n", " "):gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
	if #text > 180 then
		text = text:sub(1, 177) .. "..."
	end
	return "- " .. label .. ": " .. text
end

local function flush_coalesced(messages, bucket)
	if #bucket == 0 then return end
	local role = bucket[1].role
	local label = role == "assistant" and "assistant history" or "tool/user history"
	local lines = { "[old " .. label .. " coalesced; re-read files or rerun commands if exact evidence is needed]" }
	local ops = compaction.file_operations(bucket)
	local formatted_ops = format_file_operations(ops)
	if formatted_ops ~= "" then
		lines[#lines + 1] = formatted_ops
	end
	for _, message in ipairs(bucket) do
		lines[#lines + 1] = message_brief(message)
	end
	messages[#messages + 1] = {
		role = role,
		text = table.concat(lines, "\n"),
		coalesced = true,
		coalesced_count = #bucket,
	}
end

function compaction.coalesce_slimmed_history(session, opts)
	opts = opts or {}
	local messages = session.messages or {}
	local target_messages = math.max(0, tonumber(opts.target_messages) or SLIM_TARGET_MESSAGES)
	if target_messages <= 0 or #messages <= target_messages then
		return false, 0, 0
	end

	local keep_recent = math.max(0, tonumber(opts.keep_recent_messages) or SLIM_KEEP_RECENT_MESSAGES)
	local recent_start = math.max(1, #messages - keep_recent + 1)
	local out = {}
	local bucket = {}
	local coalesced_messages = 0
	local bytes_removed = 0

	for i, message in ipairs(messages) do
		-- Native call/output messages are an API transaction. Text may be slimmed,
		-- but coalescing must not discard either half of that transaction.
		local can_coalesce = i < recent_start and (message.slimmed or message.coalesced)
			and not carries_native_protocol(message)
		if can_coalesce then
			if #bucket > 0 and bucket[1].role ~= message.role then
				flush_coalesced(out, bucket)
				bucket = {}
			end
			bucket[#bucket + 1] = message
			coalesced_messages = coalesced_messages + 1
			bytes_removed = bytes_removed + #(message.text or "")
		else
			flush_coalesced(out, bucket)
			bucket = {}
			out[#out + 1] = message
		end
	end
	flush_coalesced(out, bucket)

	if #out >= #messages then
		return false, 0, 0
	end
	for _, message in ipairs(out) do
		if message.coalesced then
			bytes_removed = bytes_removed - #(message.text or "")
		end
	end
	session.messages = out
	return true, coalesced_messages, math.max(0, bytes_removed)
end

function compaction.should_compact(messages)
	local tokens = compaction.estimate_total(messages)
	return context_limits.should_compact(tokens)
end

local function is_human_user_message(message)
	return type(message) == "table"
		and message.role == "user"
		and not message.tool_name
		and not message.operational_snapshot
		and not message.harness_notice
end

function compaction.find_cut_point(messages, keep_recent_tokens)
	local accumulated = 0
	local cut_index = 1
	keep_recent_tokens = math.max(1, tonumber(keep_recent_tokens) or KEEP_RECENT_TOKENS)

	for i = #messages, 1, -1 do
		accumulated = accumulated + compaction.estimate_tokens(messages[i])
		if accumulated >= keep_recent_tokens then
			cut_index = i
			break
		end
	end

	-- Snap to a human user message boundary (don't cut mid-turn or at harness notices)
	for j = cut_index, #messages do
		if is_human_user_message(messages[j]) then
			return j
		end
	end

	return cut_index
end

function serialize_messages(messages)
	local parts = {}
	for _, msg in ipairs(messages) do
		local role_label
		if msg.role == "user" then
			if msg.tool_name then
				role_label = "Tool result (" .. msg.tool_name .. ")"
			else
				role_label = "User"
			end
		else
			role_label = "Assistant"
		end
		parts[#parts + 1] = "[" .. role_label .. "]: " .. (msg.text or "")
	end
	return table.concat(parts, "\n\n")
end

function compaction.generate_summary(messages_to_summarize, previous_summary, session)
	-- Reuse the cached conversation prefix for large checkpoints. The Codex
	-- provider appends the summary instruction and disables tool execution.
	local replay = session.model == "gpt-6.3-astra" and session.get_system_prompt and not session.tool_scope
		and compaction.estimate_total(messages_to_summarize) >= 12000
	local prompt_text = build_summary_prompt(messages_to_summarize, previous_summary, session, replay)
	local messages = {}
	if replay then
		for i, message in ipairs(messages_to_summarize) do messages[i] = message end
	end
	messages[#messages + 1] = { role = "user", text = prompt_text }

	local provider = providers.load(session.credentials_path)
	local response = require("agent.core").complete_logged(provider, {
		credentials_path = session.credentials_path,
		session_id = session.id,
		model = session.model,
		reasoning_effort = session.reasoning_effort,
		service_tier = session.service_tier,
		system_prompt = replay and session:get_system_prompt() or SUMMARIZATION_SYSTEM_PROMPT,
		messages = messages,
		-- Flattened summaries also need to disable provider-hosted tools.
		tool_choice = "none",
		checkpoint_instruction = replay and SUMMARIZATION_SYSTEM_PROMPT or nil,
		developer_guidance = replay,
		tool_scope = session.tool_scope,
		native_tool_pair_closure = session.native_tool_pair_closure,
	})

	return response.text
end

compaction._build_summary_prompt = build_summary_prompt

function compaction.compact(session, opts)
	opts = opts or {}
	if not opts.force and not opts.bypass_threshold and not compaction.should_compact(session.messages) then
		return false
	end
	if #session.messages == 0 then
		return false
	end

	local cut_index
	if opts.force then
		cut_index = #session.messages + 1
	else
		cut_index = compaction.find_cut_point(session.messages, opts.keep_recent_tokens)
	end

	-- During an active agent turn, never summarize only part of that turn. Keep the
	-- latest human message and every assistant/tool message that follows it intact.
	if opts.preserve_active_turn then
		for i = #session.messages, 1, -1 do
			local message = session.messages[i]
			if is_human_user_message(message) then
				cut_index = math.min(cut_index, i)
				break
			end
		end
	end

	-- Nothing worth summarizing
	if cut_index <= 1 then
		return false
	end

	local messages_to_summarize = {}
	for i = 1, cut_index - 1 do
		messages_to_summarize[#messages_to_summarize + 1] = session.messages[i]
	end
	local file_details = compaction.file_operations(messages_to_summarize, session.compaction_details)
	operational_state.refresh_jobs(session)

	local summary = compaction.generate_summary(
		messages_to_summarize,
		session.compaction_summary,
		session
	)
	summary = append_file_operations(summary, file_details)

	-- Store summary for iterative updates
	session.compaction_summary = summary
	session.compaction_details = file_details

	-- Replace old messages with summary + kept messages
	local kept_messages = {}
	for i = cut_index, #session.messages do
		kept_messages[#kept_messages + 1] = session.messages[i]
	end

	local operational = operational_state.checkpoint(session)
	session.operational_checkpoint_pending = nil
	local goal_anchor = ""
	if type(session.goal) == "table" then
		local goal_mod = require("agent.goal")
		if goal_mod.is_active(session.goal) then
			goal_anchor = "\n\n" .. goal_mod.guidance(session.goal)
		end
	end
	session.messages = {}
	session.messages[1] = {
		role = "user",
		text = "[Context from previous conversation]\n\n" .. summary
			.. (operational ~= "" and "\n\n" .. operational or "")
			.. goal_anchor,
	}
	session.messages[2] = {
		role = "assistant",
		text = "Understood. I have the context from our previous conversation. How can I help?",
	}
	for _, msg in ipairs(kept_messages) do
		session.messages[#session.messages + 1] = msg
	end
	-- Provider usage referred to the replaced message indices and token prefix. It
	-- cannot safely seed estimates for the compacted transcript.
	session.last_usage = nil

	return true, #messages_to_summarize, compaction.estimate_total(session.messages)
end

return compaction
