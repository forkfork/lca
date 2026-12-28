-- Local durable goal lifecycle, evidence verification, and idle-boundary dispatch.
local goal = {}

goal.DEFAULT_MAX_TURNS = 12
goal.MAX_TURNS_LIMIT = 100
goal.MIN_TURNS_LIMIT = 1

local FILE_MUTATION_TOOLS = {
	apply_patch = true,
	write = true,
	edit = true,
	multi_edit = true,
}

local READ_ONLY_TOOLS = {
	read = true,
	grep = true,
	find = true,
	ls = true,
	update_plan = true,
}

local function trim(value)
	return (tostring(value or ""):gsub("^%s+", ""):gsub("%s+$", ""))
end

local function compact_text(value, limit)
	value = trim(tostring(value or ""):gsub("[\r\n]+", " "):gsub("%s+", " "))
	limit = limit or 80
	if #value > limit then
		return value:sub(1, math.max(1, limit - 3)) .. "..."
	end
	return value
end

local function parse_token_count(raw)
	if type(raw) == "number" then
		return raw > 0 and math.floor(raw) or nil
	end
	if type(raw) ~= "string" then return nil end
	local num, suffix = raw:lower():match("^(%d+%.?%d*)([km]?)$")
	if not num then return nil end
	local value = tonumber(num)
	if not value or value <= 0 then return nil end
	if suffix == "k" then value = value * 1000
	elseif suffix == "m" then value = value * 1000000 end
	return math.floor(value)
end

local function parse_duration_minutes(raw)
	if type(raw) == "number" then
		return raw > 0 and raw or nil
	end
	if type(raw) ~= "string" then return nil end
	local num, suffix = raw:lower():match("^(%d+%.?%d*)([smh]?)$")
	if not num then return nil end
	local value = tonumber(num)
	if not value or value <= 0 then return nil end
	if suffix == "s" then return value / 60
	elseif suffix == "h" then return value * 60
	else return value end
end

local function format_duration(seconds)
	seconds = math.max(0, math.floor(tonumber(seconds) or 0))
	if seconds < 60 then return tostring(seconds) .. "s" end
	local minutes = math.floor(seconds / 60)
	local rem = seconds % 60
	if minutes < 60 then
		return rem > 0 and (tostring(minutes) .. "m " .. tostring(rem) .. "s") or (tostring(minutes) .. "m")
	end
	local hours = math.floor(minutes / 60)
	local rem_m = minutes % 60
	return rem_m > 0 and (tostring(hours) .. "h " .. tostring(rem_m) .. "m") or (tostring(hours) .. "h")
end

local function format_tokens(tokens)
	tokens = math.max(0, math.floor(tonumber(tokens) or 0))
	if tokens >= 1000000 then
		return string.format("%.1fM", tokens / 1000000)
	elseif tokens >= 1000 then
		return string.format("~%dk", math.floor((tokens + 500) / 1000))
	end
	return tostring(tokens)
end

-- Shell-style flag tokenizer for /goal arguments. Stops at the first non-flag token
-- so the objective text preserves its exact original quoting and spacing.
local function next_arg(text, pos)
	local len = #text
	while pos <= len and text:sub(pos, pos):match("%s") do pos = pos + 1 end
	if pos > len then return nil, pos end
	local quote = text:sub(pos, pos)
	if quote == '"' or quote == "'" then
		local i = pos + 1
		local chars = {}
		while i <= len do
			local ch = text:sub(i, i)
			if ch == "\\" and quote == '"' and i < len then
				chars[#chars + 1] = text:sub(i + 1, i + 1)
				i = i + 2
			elseif ch == quote then
				return table.concat(chars), i + 1
			else
				chars[#chars + 1] = ch
				i = i + 1
			end
		end
		return nil, pos, "unterminated quote in /goal arguments"
	end
	local token, next_pos = text:match("^(%S+)()", pos)
	return token, next_pos
end

local function parse_flags(text)
	local opts = {}
	local pos = 1
	local len = #text
	while pos <= len do
		while pos <= len and text:sub(pos, pos):match("%s") do pos = pos + 1 end
		if pos > len then break end
		if text:sub(pos, pos + 1) ~= "--" then break end
		local token, after_token, err = next_arg(text, pos)
		if err then return nil, nil, err end
		if token == "--" then
			pos = after_token
			break
		end
		local flag, inline_val = token:match("^%-%-([%w_-]+)=(.*)$")
		if not flag then
			flag = token:match("^%-%-([%w_-]+)$")
		end
		if not flag then
			return nil, nil, "invalid flag: " .. tostring(token)
		end
		local value = inline_val
		if value == nil then
			value, after_token, err = next_arg(text, after_token)
			if err then return nil, nil, err end
			if not value or value == "" then
				return nil, nil, "flag --" .. flag .. " requires a value"
			end
		end
		if flag == "turns" or flag == "max-turns" then
			local n = tonumber(value)
			if not n or n ~= math.floor(n) or n < goal.MIN_TURNS_LIMIT or n > goal.MAX_TURNS_LIMIT then
				return nil, nil, "--turns must be an integer between " .. goal.MIN_TURNS_LIMIT .. " and " .. goal.MAX_TURNS_LIMIT
			end
			opts.max_turns = n
		elseif flag == "minutes" or flag == "max-minutes" or flag == "time" then
			local mins = parse_duration_minutes(value)
			if not mins then
				return nil, nil, "--minutes must be a positive duration (e.g. 30, 45m, 2h)"
			end
			opts.max_minutes = mins
		elseif flag == "tokens" or flag == "max-tokens" then
			local tok = parse_token_count(value)
			if not tok then
				return nil, nil, "--tokens must be a positive token count (e.g. 500k, 2m)"
			end
			opts.max_tokens = tok
		elseif flag == "check" or flag == "verify" then
			if not value:find("%S") or value:find("%z") then
				return nil, nil, "--check requires a non-empty shell command"
			end
			opts.check = value
		else
			return nil, nil, "unknown flag: --" .. flag
		end
		pos = after_token
	end
	local remainder = trim(text:sub(pos))
	return opts, remainder
end

function goal.parse_command(rest)
	rest = trim(rest or "")
	if rest == "" or rest == "status" then
		return { action = "status" }
	end
	if rest == "help" then
		return { action = "help" }
	end
	if rest == "pause" then
		return { action = "pause" }
	end
	if rest == "stop" or rest == "cancel" then
		return { action = "stop" }
	end
	if rest == "clear" or rest == "reset" then
		return { action = "clear" }
	end
	local sub, tail = rest:match("^(%S+)%s*(.*)$")
	tail = trim(tail or "")
	if sub == "resume" then
		local opts, note, err = parse_flags(tail)
		if err then return nil, err end
		return { action = "resume", opts = opts, note = note ~= "" and note or nil }
	end
	if sub == "budget" then
		local opts, extra, err = parse_flags(tail)
		if err then return nil, err end
		if extra ~= "" then
			return nil, "usage: /goal budget [--turns N] [--minutes N] [--tokens N]"
		end
		if not opts.max_turns and not opts.max_minutes and not opts.max_tokens then
			return nil, "usage: /goal budget [--turns N] [--minutes N] [--tokens N]"
		end
		return { action = "budget", opts = opts }
	end
	if sub == "check" or sub == "verify" then
		if tail == "" then
			return nil, "usage: /goal check <shell command> | /goal check off"
		end
		if tail == "off" or tail == "none" or tail == "clear" then
			return { action = "check", check = false }
		end
		if tail:find("%z") then
			return nil, "invalid verification command"
		end
		return { action = "check", check = tail }
	end

	local opts, objective, err = parse_flags(rest)
	if err then return nil, err end
	if objective == "" then
		return nil, "usage: /goal [--turns N] [--minutes N] [--tokens N] [--check \"cmd\"] <objective>"
	end
	return { action = "start", objective = objective, opts = opts }
end

function goal.new(objective, opts)
	opts = opts or {}
	assert(type(objective) == "string" and objective:find("%S"), "goal objective is required")
	local max_turns = tonumber(opts.max_turns) or goal.DEFAULT_MAX_TURNS
	max_turns = math.max(goal.MIN_TURNS_LIMIT, math.min(goal.MAX_TURNS_LIMIT, math.floor(max_turns)))
	local now = opts.now or os.time()
	return {
		version = 1,
		objective = trim(objective),
		status = "active", -- active | paused | completed | limited | cancelled
		check = type(opts.check) == "string" and opts.check:find("%S") and opts.check or nil,
		max_turns = max_turns,
		turns_used = 0,
		max_minutes = tonumber(opts.max_minutes) or nil,
		max_tokens = tonumber(opts.max_tokens) or nil,
		created_at = now,
		updated_at = now,
		elapsed_seconds = 0,
		verified = false,
		repair_sent = false,
		pending = {},
		failed_command = nil,
		pause_reason = nil,
		steering_notes = {},
		usage = {
			input_tokens = 0,
			cached_tokens = 0,
			output_tokens = 0,
			total_tokens = 0,
			tool_calls = 0,
			responses = 0,
		},
	}
end

function goal.is_active(state)
	return type(state) == "table" and state.status == "active"
end

function goal.remaining_turns(state)
	if type(state) ~= "table" then return 0 end
	return math.max(0, (tonumber(state.max_turns) or 0) - (tonumber(state.turns_used) or 0))
end

-- Evidence of inspection is not a semantic correctness verdict.
-- A path in a command alone could be a different file or an unchecked
-- argument. Require a matching result line with more than a bare filename.
local function mentions(text, path)
	if type(text) ~= "string" or type(path) ~= "string" or path == "" then return false end
	local escaped = path:gsub("(%W)", "%%%1")
	return (" " .. text .. " "):find("[^%w_./-]" .. escaped .. "[^%w_./-]") ~= nil
end

local function linked(command, output, path)
	-- A status listing identifies dirty paths without checking their contents.
	if command:match("%f[%w]git%s+status%f[%W]") then return false end
	if not mentions(command, path) then return false end
	for line in tostring(output or ""):gmatch("[^\n]+") do
		if mentions(line, path) and line:match("^%s*(.-)%s*$") ~= path then return true end
	end
	return false
end

local function observe_conversational(state, e)
	local args = e.args or {}
	local path = args.path
	local result = e.result or {}
	if e.name == "run" then
		local command = args.command or ""
		local passed = not result.is_error and
			(result.summary == "exit 0" or result.summary == "exit 0, truncated")
		local recovered = passed and state.failed_command == command
		if not passed then
			state.failed_command = command
		elseif recovered then
			state.failed_command = nil
		end
		if passed and type(state.pending) == "table" then
			-- A failing check can turn green without printing source paths.
			-- Only credit the sole pending file edited after that failure.
			local first = next(state.pending)
			local single = first and not next(state.pending, first)
			for file, prior_failure in pairs(state.pending) do
				if (single and recovered and prior_failure == command)
					or linked(command, result.content or "", file) then
					state.pending[file] = nil
				end
			end
		end
		state.verified = passed and not state.failed_command and
			(type(state.pending) ~= "table" or not next(state.pending))
	elseif FILE_MUTATION_TOOLS[e.name] and path and not result.is_error then
		state.verified = false
		state.pending = type(state.pending) == "table" and state.pending or {}
		if e.name == "apply_patch" and args.type == "delete_file" then
			-- Deleted files cannot be reread; clear any pending entry for them
			-- while still leaving verified=false until a check or read runs.
			state.pending[path] = nil
		else
			state.pending[path] = state.failed_command or true
		end
	elseif e.name == "read" and path and not result.is_error
		and (result.content or ""):find("%S") and not (result.summary or ""):match("^0 lines") then
		if type(state.pending) == "table" then state.pending[path] = nil end
		state.verified = not state.failed_command and (type(state.pending) ~= "table" or not next(state.pending))
	elseif not READ_ONLY_TOOLS[e.name] then
		state.verified = false
	end
end

function goal.parse_intent(text)
	if type(text) ~= "string" then return nil end
	local intent = ("\n" .. text):match("\n%[goal:(%a+)%]%s*$")
	if intent then return intent:lower() end
	return nil
end

function goal.strip_marker(text)
	if type(text) ~= "string" then return "" end
	local stripped = text:gsub("\r?\n?%[goal:%a+%]%s*$", "")
	return (stripped:gsub("%s+$", ""))
end

function goal.guidance(state)
	local lines = {
		"<goal-mode>",
		"Local objective mode is active. Work thoroughly toward the user's objective, verifying evidence before claiming completion.",
		"Original objective: " .. tostring(state.objective),
	}
	if type(state.steering_notes) == "table" and #state.steering_notes > 0 then
		lines[#lines + 1] = "User updates:"
		for _, note in ipairs(state.steering_notes) do
			lines[#lines + 1] = "- " .. tostring(note)
		end
	end
	lines[#lines + 1] = "End your final answer with exactly one status line:"
	lines[#lines + 1] = "[goal:complete] if the objective is fully satisfied and verified"
	lines[#lines + 1] = "[goal:continue] if useful authorized work remains and you can continue yourself"
	lines[#lines + 1] = "[goal:blocked] if you need user input, a decision, or cannot proceed safely."
	if state.check then
		lines[#lines + 1] = "Required verification command: " .. state.check
		lines[#lines + 1] = "Run any supplemental checks before the required verification command. It must be the last shell command after all edits, since later commands can change files. Explain any blocker. Do not stop early just to request another turn."
	else
		lines[#lines + 1] = "Check your work before finishing (re-read edited files or run relevant verification). Explain any blocker. Do not stop early just to request another turn."
	end
	lines[#lines + 1] = "</goal-mode>"
	return table.concat(lines, "\n")
end

function goal.start_prompt(state)
	return state.objective .. "\n\n" .. goal.guidance(state)
end

function goal.resume_prompt(state, note)
	local parts = {}
	if note and note ~= "" then
		parts[#parts + 1] = note
	else
		parts[#parts + 1] = "Resume working toward the original objective."
	end
	parts[#parts + 1] = goal.guidance(state)
	return table.concat(parts, "\n\n")
end

local function pending_paths_list(state)
	local paths = {}
	for path in pairs(type(state.pending) == "table" and state.pending or {}) do
		paths[#paths + 1] = path
	end
	table.sort(paths)
	return paths
end

local function review_followup(state)
	local parts = {
		"Completion evidence is incomplete.",
	}
	local pending = pending_paths_list(state)
	if #pending > 0 then
		parts[#parts + 1] = "Unverified edited files: " .. table.concat(pending, ", ") .. "."
	end
	if state.failed_command then
		parts[#parts + 1] = "Unresolved failed command: " .. state.failed_command .. "."
	end
	parts[#parts + 1] = "Use read to inspect each edited file against the original request and resolve any failed verification within scope. Fix only confirmed gaps, respect all restrictions, and end with [goal:complete], [goal:continue], or [goal:blocked]."
	return table.concat(parts, " ")
end

local function accumulate_usage(state, result, elapsed_seconds)
	state.usage = type(state.usage) == "table" and state.usage or {
		input_tokens = 0, cached_tokens = 0, output_tokens = 0,
		total_tokens = 0, tool_calls = 0, responses = 0,
	}
	local usage = type(result) == "table" and (result._turn_usage or result._usage) or nil
	if type(usage) == "table" then
		local input = tonumber(usage.prompt_tokens or usage.input_tokens or usage.input) or 0
		local cached = tonumber(usage.cached_tokens or usage.cache_read) or 0
		local output = tonumber(usage.output_tokens or usage.output) or 0
		local total = tonumber(usage.total_tokens) or (input + output)
		state.usage.input_tokens = (state.usage.input_tokens or 0) + input
		state.usage.cached_tokens = (state.usage.cached_tokens or 0) + cached
		state.usage.output_tokens = (state.usage.output_tokens or 0) + output
		state.usage.total_tokens = (state.usage.total_tokens or 0) + total
		state.usage.responses = (state.usage.responses or 0) + (tonumber(usage.responses) or 1)
	end
	local tool_count = 0
	for _, e in ipairs(type(result) == "table" and result.events or {}) do
		if e.result and (e.phase == nil or e.phase == "finish") then
			tool_count = tool_count + 1
		end
	end
	state.usage.tool_calls = (state.usage.tool_calls or 0) + tool_count
	if type(elapsed_seconds) == "number" and elapsed_seconds > 0 then
		state.elapsed_seconds = (state.elapsed_seconds or 0) + elapsed_seconds
	end
end

local function budget_exceeded(state)
	if goal.remaining_turns(state) <= 0 then
		return "turn budget reached (" .. tostring(state.turns_used) .. "/" .. tostring(state.max_turns) .. ")"
	end
	if state.max_minutes and (state.elapsed_seconds or 0) >= state.max_minutes * 60 then
		return "time budget reached (" .. format_duration(state.elapsed_seconds) .. "/" .. format_duration(state.max_minutes * 60) .. ")"
	end
	if state.max_tokens and ((state.usage and state.usage.total_tokens) or 0) >= state.max_tokens then
		return "token budget reached (" .. format_tokens(state.usage.total_tokens) .. "/" .. format_tokens(state.max_tokens) .. ")"
	end
	return nil
end

-- Pure idle-boundary decision function (mirrors and extends evals/goals/boundary.lua).
function goal.decide(state, events, intent, flags)
	flags = flags or {}
	if flags.interrupted or flags.cancelled or flags.error or flags.plan_only then
		return "paused"
	end
	if flags.queued or flags.busy then
		return "yield"
	end
	local used, edited, failed_check = false, false, false
	for _, e in ipairs(events or {}) do
		if e.result and (e.phase == nil or e.phase == "finish") then
			used = true
			if not state.check then
				observe_conversational(state, e)
			elseif e.name == "run" then
				failed_check = edited and e.args and e.args.command == state.check
					and type(e.call_id) == "string" and e.call_id:match("^verify%-")
					and e.result.is_error and (e.result.summary or ""):match("^exit [1-9]%d*$")
				state.verified = (e.args and e.args.command == state.check)
					and (e.result.summary == "exit 0" or e.result.summary == "exit 0, truncated")
					and not e.result.is_error
			elseif not READ_ONLY_TOOLS[e.name] then
				failed_check = false
				if FILE_MUTATION_TOOLS[e.name] and not e.result.is_error then edited = true end
				state.verified = false
			end
		end
	end
	if intent == "complete" and state.verified then
		return "complete"
	end
	local limit_reason = budget_exceeded(state)
	if limit_reason then
		return "limited", limit_reason
	end
	if (not state.check or failed_check) and intent == "complete" and used and not state.repair_sent then
		return "review"
	end
	if intent ~= "continue" or not used then
		return "paused"
	end
	return "continue"
end

-- Evaluate a completed turn at the idle boundary and update goal state.
-- Returns: action ("continue"|"complete"|"paused"|"limited"|"yield"), followup_text_or_nil, reason_or_nil
function goal.finish(state, result, flags)
	flags = flags or {}
	state.turns_used = (state.turns_used or 0) + 1
	state.updated_at = flags.now or os.time()
	accumulate_usage(state, result, flags.elapsed_seconds)

	if flags.cancelled or flags.interrupted or (type(result) == "table" and result._cancelled) then
		state.verified = false
		state.status = "paused"
		state.pause_reason = "interrupted by user"
		return "paused", nil, state.pause_reason
	end
	if flags.error or (type(result) == "table" and result.error) then
		state.verified = false
		state.status = "paused"
		state.pause_reason = "turn error: " .. compact_text(flags.error or result.error, 120)
		return "paused", nil, state.pause_reason
	end

	local text = type(result) == "table" and result.text or ""
	local intent = goal.parse_intent(text)
	local events = type(result) == "table" and result.events or {}

	-- Still observe tool events even if queued or missing marker so evidence state stays accurate.
	if flags.queued or flags.busy then
		-- Observe events without advancing status out of active; yield to queued input.
		goal.decide(state, events, intent, {})
		state.verified = false
		return "yield", nil, "yielding to queued user input"
	end

	if not intent then
		goal.decide(state, events, nil, {})
		state.verified = false
		state.status = "paused"
		state.pause_reason = "no goal status marker in response"
		return "paused", nil, state.pause_reason
	end

	local action, limit_reason = goal.decide(state, events, intent, flags)

	if action == "review" then
		state.repair_sent = true
		state.pause_reason = nil
		if state.check then
			return "continue",
				"The required check exited unsuccessfully after an edit. Review the failure before claiming completion. "
					.. "Fix only authorized issues and verify the final changes. End with [goal:complete] if verified or [goal:blocked] if blocked or awaiting permission.",
				"reviewing failed required check"
		end
		return "continue", review_followup(state), "verifying completion evidence"
	end

	if state.repair_sent and action == "continue" then
		state.verified = false
		state.status = "paused"
		state.pause_reason = "verification still incomplete after review"
		return "paused", nil, state.pause_reason
	end

	if action == "complete" then
		if type(state.accept) == "function" then
			local ok, accepted = pcall(state.accept)
			if ok and accepted == true then
				state.status = "completed"
				state.pause_reason = nil
				return "complete", nil, "objective verified"
			end
			state.verified = false
			if not ok or accepted ~= false or state.repair_sent then
				state.status = "paused"
				state.pause_reason = not ok and ("acceptance check failed: " .. compact_text(accepted, 100))
					or "acceptance check did not confirm completion"
				return "paused", nil, state.pause_reason
			end
			local after_limit = budget_exceeded(state)
			if after_limit then
				state.status = "limited"
				state.pause_reason = after_limit
				return "limited", nil, after_limit
			end
			state.repair_sent = true
			return "continue",
				"The required command passed, but the finished files do not satisfy the objective. Review the original requirements, fix any gaps within scope and rerun the required check.",
				"acceptance check requested repair"
		end
		state.status = "completed"
		state.pause_reason = nil
		return "complete", nil, "objective verified"
	end

	if action == "limited" then
		state.status = "limited"
		state.pause_reason = limit_reason or "budget reached"
		return "limited", nil, state.pause_reason
	end

	if action == "paused" then
		state.verified = false
		state.status = "paused"
		if intent == "blocked" then
			state.pause_reason = "blocked — waiting for user input"
		elseif intent == "complete" and not state.verified then
			state.pause_reason = state.check
				and ("required check not verified: " .. compact_text(state.check, 60))
				or "completion claim lacks verification evidence"
		elseif intent == "continue" then
			state.pause_reason = "stopped after tool-free continuation"
		else
			state.pause_reason = "paused"
		end
		return "paused", nil, state.pause_reason
	end

	-- action == "continue"
	state.pause_reason = nil
	return "continue",
		"Continue toward the original objective. End your response with [goal:complete], [goal:continue], or [goal:blocked].",
		"continuing"
end

function goal.pause(state, reason)
	if type(state) ~= "table" then return end
	state.status = "paused"
	state.verified = false
	state.pause_reason = reason or "paused by user"
	state.updated_at = os.time()
end

function goal.stop(state, reason)
	if type(state) ~= "table" then return end
	state.status = "cancelled"
	state.verified = false
	state.pause_reason = reason or "stopped by user"
	state.updated_at = os.time()
end

function goal.resume(state, opts, note)
	if type(state) ~= "table" then return false, "no goal in this session" end
	opts = opts or {}
	if opts.max_turns then
		state.max_turns = math.max(state.turns_used + 1, opts.max_turns)
	elseif state.status == "limited" and goal.remaining_turns(state) <= 0 then
		-- Extending a turn-limited goal adds a fresh slice of turns automatically.
		state.max_turns = math.min(goal.MAX_TURNS_LIMIT, state.turns_used + goal.DEFAULT_MAX_TURNS)
	end
	if opts.max_minutes then
		state.max_minutes = opts.max_minutes
	elseif state.status == "limited" and state.max_minutes and (state.elapsed_seconds or 0) >= state.max_minutes * 60 then
		state.max_minutes = math.ceil((state.elapsed_seconds or 0) / 60) + 30
	end
	if opts.max_tokens then
		state.max_tokens = opts.max_tokens
	elseif state.status == "limited" and state.max_tokens and ((state.usage and state.usage.total_tokens) or 0) >= state.max_tokens then
		state.max_tokens = (state.usage.total_tokens or 0) + 250000
	end
	if opts.check then
		state.check = opts.check
		state.verified = false
	end
	if note and note ~= "" then
		state.steering_notes = type(state.steering_notes) == "table" and state.steering_notes or {}
		state.steering_notes[#state.steering_notes + 1] = note
	end
	state.status = "active"
	state.repair_sent = false
	state.pause_reason = nil
	state.updated_at = os.time()
	return true
end

function goal.record_steering(state, text)
	if type(state) ~= "table" or type(text) ~= "string" then return end
	text = trim(text)
	if text == "" then return end
	state.steering_notes = type(state.steering_notes) == "table" and state.steering_notes or {}
	state.steering_notes[#state.steering_notes + 1] = compact_text(text, 240)
	if #state.steering_notes > 12 then
		table.remove(state.steering_notes, 1)
	end
	state.repair_sent = false
	state.updated_at = os.time()
end

function goal.serialize(state)
	if type(state) ~= "table" then return nil end
	local pending = {}
	for k, v in pairs(type(state.pending) == "table" and state.pending or {}) do
		pending[k] = v
	end
	local notes = {}
	for i, v in ipairs(type(state.steering_notes) == "table" and state.steering_notes or {}) do
		notes[i] = v
	end
	local usage = type(state.usage) == "table" and state.usage or {}
	return {
		version = 1,
		objective = state.objective,
		status = state.status,
		check = state.check,
		max_turns = state.max_turns,
		turns_used = state.turns_used,
		max_minutes = state.max_minutes,
		max_tokens = state.max_tokens,
		created_at = state.created_at,
		updated_at = state.updated_at,
		elapsed_seconds = state.elapsed_seconds or 0,
		verified = state.verified == true,
		repair_sent = state.repair_sent == true,
		pending = pending,
		failed_command = state.failed_command,
		pause_reason = state.pause_reason,
		steering_notes = notes,
		usage = {
			input_tokens = usage.input_tokens or 0,
			cached_tokens = usage.cached_tokens or 0,
			output_tokens = usage.output_tokens or 0,
			total_tokens = usage.total_tokens or 0,
			tool_calls = usage.tool_calls or 0,
			responses = usage.responses or 0,
		},
	}
end

function goal.restore(data)
	if type(data) ~= "table" or type(data.objective) ~= "string" or not data.objective:find("%S") then
		return nil
	end
	local restored = goal.serialize(data)
	-- Always restore active goals as paused after restart; files may have changed
	-- outside this process and automatic work should require explicit /goal resume.
	if restored.status == "active" then
		restored.status = "paused"
		restored.verified = false
		restored.pause_reason = "restored after restart (use /goal resume)"
	end
	return restored
end

function goal.badge(state)
	if type(state) ~= "table" then return nil end
	if state.status == "active" then
		local turn_str = tostring(state.turns_used) .. "/" .. tostring(state.max_turns)
		return "GOAL " .. turn_str .. " · active"
	elseif state.status == "paused" then
		return "GOAL " .. tostring(state.turns_used) .. "/" .. tostring(state.max_turns) .. " · paused"
	elseif state.status == "limited" then
		return "GOAL " .. tostring(state.turns_used) .. "/" .. tostring(state.max_turns) .. " · limit reached"
	end
	return nil
end

function goal.summary_line(state)
	if type(state) ~= "table" then return nil end
	local parts = {
		"goal " .. tostring(state.status),
		tostring(state.turns_used or 0) .. "/" .. tostring(state.max_turns or 0) .. " turns",
	}
	if (state.elapsed_seconds or 0) > 0 then
		parts[#parts + 1] = format_duration(state.elapsed_seconds)
	end
	if state.usage and (state.usage.total_tokens or 0) > 0 then
		parts[#parts + 1] = format_tokens(state.usage.total_tokens) .. " tokens"
	end
	if state.pause_reason then
		parts[#parts + 1] = state.pause_reason
	end
	return table.concat(parts, " · ")
end

function goal.format_status(state)
	if type(state) ~= "table" then
		return table.concat({
			"No active goal in this session.",
			"",
			"Usage:",
			"  /goal <objective>                          start an autonomous local goal",
			"  /goal --turns 20 --minutes 60 <objective>  set turn/time/token budgets",
			"  /goal --check \"make test\" <objective>      require an exact verification command",
			"  /goal status | pause | resume [note] | stop | clear",
			"  /goal check <command|off> | /goal budget [--turns N] [--minutes N] [--tokens N]",
		}, "\n")
	end
	local usage = state.usage or {}
	local lines = {
		"goal · " .. tostring(state.status) .. (state.pause_reason and (" (" .. state.pause_reason .. ")") or ""),
		"  objective: " .. tostring(state.objective),
		"  turns:     " .. tostring(state.turns_used or 0) .. "/" .. tostring(state.max_turns or 0),
		"  elapsed:   " .. format_duration(state.elapsed_seconds or 0)
			.. (state.max_minutes and (" / " .. format_duration(state.max_minutes * 60)) or ""),
		"  usage:     " .. format_tokens(usage.total_tokens or 0) .. " total ("
			.. format_tokens(usage.input_tokens or 0) .. " in, "
			.. format_tokens(usage.cached_tokens or 0) .. " cached, "
			.. format_tokens(usage.output_tokens or 0) .. " out, "
			.. tostring(usage.tool_calls or 0) .. " tools)"
			.. (state.max_tokens and (" / " .. format_tokens(state.max_tokens) .. " budget") or ""),
	}
	if state.check then
		lines[#lines + 1] = "  check:     " .. state.check .. " (" .. (state.verified and "verified" or "unverified") .. ")"
	else
		local pending = pending_paths_list(state)
		local evidence = state.verified and "verified" or "pending inspection"
		if #pending > 0 then
			evidence = evidence .. " · unverified edits: " .. table.concat(pending, ", ")
		end
		if state.failed_command then
			evidence = evidence .. " · unresolved failure: " .. compact_text(state.failed_command, 60)
		end
		lines[#lines + 1] = "  evidence:  " .. evidence
	end
	if type(state.steering_notes) == "table" and #state.steering_notes > 0 then
		lines[#lines + 1] = "  updates:   " .. tostring(#state.steering_notes) .. " user note" .. (#state.steering_notes == 1 and "" or "s")
	end
	if state.status == "active" then
		lines[#lines + 1] = "  controls:  /goal pause · /goal stop · /goal budget --turns N"
	elseif state.status == "paused" or state.status == "limited" then
		lines[#lines + 1] = "  controls:  /goal resume [note] · /goal stop · /goal clear"
	else
		lines[#lines + 1] = "  controls:  /goal <new objective> · /goal clear"
	end
	return table.concat(lines, "\n")
end

-- Compaction helper: renders durable goal anchor so compaction preserves exact wording.
function goal.compaction_block(state)
	if type(state) ~= "table" or type(state.objective) ~= "string" then return nil end
	local lines = {
		"<durable-goal>",
		"Status: " .. tostring(state.status),
		"Original user objective (preserve exact wording and constraints): " .. state.objective,
	}
	if state.check then
		lines[#lines + 1] = "Required verification command: " .. state.check
	end
	if type(state.steering_notes) == "table" and #state.steering_notes > 0 then
		lines[#lines + 1] = "Subsequent user instructions:"
		for _, note in ipairs(state.steering_notes) do
			lines[#lines + 1] = "- " .. tostring(note)
		end
	end
	lines[#lines + 1] = "Progress so far: " .. tostring(state.turns_used or 0) .. "/" .. tostring(state.max_turns or 0)
		.. " turns, " .. format_tokens((state.usage and state.usage.total_tokens) or 0) .. " tokens."
	lines[#lines + 1] = "</durable-goal>"
	return table.concat(lines, "\n")
end

-- Synchronous local runner (used by `lca run --goal` and tests).
function goal.run(session, state, run_turn, opts)
	opts = opts or {}
	local turns = {}
	local clock = opts.clock or os.time
	while goal.is_active(state) and not budget_exceeded(state) do
		if opts.is_queued and opts.is_queued() then
			return "yield", turns, "yielding to queued user input"
		end
		if opts.is_cancelled and opts.is_cancelled() then
			goal.pause(state, "interrupted by user")
			return "paused", turns, state.pause_reason
		end
		local started = clock()
		local ok, result = pcall(run_turn, session, state)
		local elapsed = math.max(0, clock() - started)
		if not ok then
			local action, _, reason = goal.finish(state, nil, { error = tostring(result), elapsed_seconds = elapsed, now = clock() })
			return action, turns, reason
		end
		turns[#turns + 1] = result
		if not result._cancelled and not result.error then
			session:add_assistant(result.text, result._output_items)
		end
		local action, followup, reason = goal.finish(state, result, {
			cancelled = result._cancelled or (opts.is_cancelled and opts.is_cancelled()),
			queued = opts.is_queued and opts.is_queued(),
			elapsed_seconds = elapsed,
			now = clock(),
		})
		if opts.on_turn then
			opts.on_turn(state, result, action, reason)
		end
		if action ~= "continue" then
			return action, turns, reason
		end
		session:add_user(followup or "Continue toward the original objective.")
	end
	local limit_reason = budget_exceeded(state)
	if limit_reason and state.status == "active" then
		state.status = "limited"
		state.pause_reason = limit_reason
		return "limited", turns, limit_reason
	end
	return state.status, turns, state.pause_reason
end

return goal
