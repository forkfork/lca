local uv = require("luv")
local registry = require("agent.tool_registry")
local path_util = require("agent.util.path")
local shell_util = require("agent.util.shell")
local ls_tool = require("agent.tools.ls")
local find_tool = require("agent.tools.find")
local grep_tool = require("agent.tools.grep")
local apply_patch_tool = require("agent.tools.apply_patch")

local parallel = {}

local SHELL_TOOLS = {
	ls = true,
	find = true,
	grep = true,
}

local FILE_MUTATION_TOOLS = {
	apply_patch = true,
	edit = true,
	multi_edit = true,
	write = true,
}

local FILE_READ_TOOLS = {
	index = true,
	read = true,
}

local JOB_CONTROL_TOOLS = {
	wait = true, stop = true,
	job_output = true,
	job_status = true,
	job_stop = true,
	job_wait = true,
}

local START_EVENT_TOOLS = {
	wait = true, stop = true,
	apply_patch = true,
	edit = true,
	multi_edit = true,
	find = true,
	grep = true,
	job_output = true,
	job_start = true,
	job_status = true,
	job_stop = true,
	job_wait = true,
	ls = true,
	run = true,
	shell = true,
	update_plan = true,
	write = true,
}

local function event_call_id(tc, index)
	return tc.runtime_call_id or tc.native_call_id or (index and ("batch-" .. tostring(index)) or nil)
end

local function emit_start(on_tool, tc, index)
	if on_tool and START_EVENT_TOOLS[tc.name] then
		on_tool({ type = "tool", phase = "start", call_id = event_call_id(tc, index), model_index = index, name = tc.name, args = tc.args })
	end
end

local function execute_tool(tc, index, context, on_tool)
	if (tc.name ~= "run" and tc.name ~= "job_wait" and tc.name ~= "wait") or not on_tool then
		return registry.execute(tc.name, tc.args, context)
	end
	local tool_context = setmetatable({
		progress = function(progress)
			on_tool({
				type = "tool",
				phase = "progress",
				call_id = event_call_id(tc, index),
				model_index = index,
				name = tc.name,
				args = tc.args,
				progress = progress,
			})
		end,
	}, { __index = context })
	return registry.execute(tc.name, tc.args, tool_context)
end

local function file_mutation_target(tc, context)
	if not FILE_MUTATION_TOOLS[tc.name] then
		return nil
	end
	local args = tc.args or {}
	if not args.path or args.path == "" then
		return nil
	end
	return path_util.resolve(args.path, context.cwd or ".")
end

local function file_read_target(tc, context)
	if not FILE_READ_TOOLS[tc.name] then
		return nil
	end
	local args = tc.args or {}
	if not args.path or args.path == "" then
		return nil
	end
	return path_util.resolve(args.path, context.cwd or ".")
end

local function stale_batch_result(path)
	return {
		is_error = true,
		content = "A previous tool call in this batch already modified " .. path .. ". Re-read the file before editing or writing it again.",
		summary = "stale batch mutation",
	}
end

local function dependent_batch_result(path)
	return {
		is_error = true,
		ui_state = "deferred",
		content = "This batch both reads and modifies " .. path .. ". Tool results from the same assistant message are not available to later tool calls; read the file first, then edit or write it in the next turn.",
		summary = "dependent batch mutation",
	}
end


local function collect_read_targets(other_batch, context)
	local targets = {}
	for _, item in ipairs(other_batch) do
		local target = file_read_target(item.tc, context)
		if target then
			targets[target] = true
		end
	end
	return targets
end

local function collect_write_targets(other_batch, context)
	local targets = {}
	for _, item in ipairs(other_batch) do
		if item.tc.name == "write" then
			local target = file_mutation_target(item.tc, context)
			if target then
				targets[target] = true
			end
		end
	end
	return targets
end

local function path_exists(path)
	local stat = uv.fs_stat(path)
	return stat ~= nil
end

local function tool_to_command(name, args, context)
	if name == "ls" then
		return ls_tool.command(args, context)
	elseif name == "find" then
		return find_tool.command(args, context)
	elseif name == "grep" then
		return grep_tool.command(args, context)
	end

	return nil
end

local MAX_BYTES = 20000
local MAX_READ_BATCH_BYTES = 24000

local function truncate(output)
	if #output <= MAX_BYTES then
		return output, false
	end
	return output:sub(1, MAX_BYTES) .. "\n[truncated at " .. MAX_BYTES .. " bytes]", true
end

local function count_lines(output)
	local count = 0
	for _ in output:gmatch("[^\n]+") do
		count = count + 1
	end
	return count
end

local function format_result(name, args, output, exit_code, context)
	if name == "grep" then
		return grep_tool.format_result(output, exit_code, context)
	end
	if exit_code == 127 then
		return {
			is_error = true,
			content = output ~= "" and output or "command not found",
			summary = "spawn failed",
		}
	end

	local truncated
	output, truncated = truncate(output)
	local count = count_lines(output)

	if name == "ls" then
		if exit_code ~= 0 then
			local target = args and args.path or "path"
			return {
				is_error = false,
				content = tostring(target) .. " does not exist",
				summary = "missing",
			}
		end
		return {
			is_error = false,
			content = output ~= "" and output or "(empty directory)",
			summary = tostring(count) .. " entries",
		}
	elseif name == "find" then
		local summary = tostring(count) .. " files"
		if truncated then summary = summary .. ", truncated" end
		return {
			is_error = false,
			content = output ~= "" and output or "(no files)",
			summary = summary,
		}
	end

	return { is_error = true, content = "unknown tool", summary = "error" }
end

local function normalized_number(value, fallback)
	local number = tonumber(value)
	if not number then
		number = fallback
	end
	return tostring(math.floor(number or 0))
end

local function read_call_key(tc, context)
	if tc.name ~= "read" then
		return nil
	end
	local args = tc.args or {}
	if not args.path or args.path == "" then
		return nil
	end
	local target = path_util.resolve(args.path, context.cwd or ".")
	return table.concat({
		target,
		normalized_number(args.offset, 1),
		normalized_number(args.limit, -1),
	}, "\0")
end

local function duplicate_read_result(original_index)
	return {
		is_error = false,
		content = "Duplicate read skipped; same result as tool call #" .. tostring(original_index) .. ".",
		summary = "duplicate read",
	}
end

local function already_read_result(info)
	local where = info and info.message_index and ("message #" .. tostring(info.message_index)) or "recent context"
	return {
		is_error = false,
		ui_state = "deferred",
		content = "Read skipped; this exact file range is already visible in " .. where .. ". Use the existing read result unless the file changed.",
		summary = "already in context",
	}
end

local function read_budget_result(max_bytes)
	return {
		is_error = false,
		ui_state = "deferred",
		content = "Read batch output budget reached (" .. tostring(max_bytes) .. " bytes). Use a smaller targeted read in the next turn.",
		summary = "read budget reached",
		harness_policy = {
			name = "shared_read_output_cap",
			strategy = "sequential_model_order_shared_budget",
			rationale = "bound total source returned by one model tool batch while exposing deferred reads",
			max_bytes = max_bytes,
		},
	}
end

local function missing_creation_read_result(path)
	return {
		is_error = false,
		ui_state = "deferred",
		content = path .. " does not exist yet; skipped same-batch read because this batch also creates it with write.",
		summary = "new file pending",
	}
end

local function skipped_run_after_failed_mutation_result()
	return {
		is_error = true,
		ui_state = "deferred",
		content = "Skipped run because an earlier file mutation in this batch failed. Re-read or fix the failed mutation before running verification.",
		summary = "skipped after failed mutation",
	}
end

local function pending_job_id_result()
	return {
		is_error = false,
		ui_state = "deferred",
		content = "Skipped same-batch job control because job ids are assigned at execution time. Use the returned job_N id in the next turn.",
		summary = "job id pending",
	}
end

local function atomic_patch_aborted_result(path, failed_path)
	return {
		is_error = true,
		ui_state = "deferred",
		content = "Aborted patch to " .. tostring(path) .. " because another patch in this batch failed validation (" .. tostring(failed_path) .. "); no files were modified.",
		summary = "atomic batch aborted",
	}
end

local function stage_atomic_patches(other_batch, read_targets, context)
	local candidates = {}
	local seen_targets = {}
	for _, item in ipairs(other_batch) do
		local tc = item.tc
		if tc.name == "apply_patch" then
			local target = file_mutation_target(tc, context)
			if not target or read_targets[target] or seen_targets[target] then
				return nil
			end
			seen_targets[target] = true
			candidates[#candidates + 1] = { item = item, target = target }
		elseif FILE_MUTATION_TOOLS[tc.name] or tc.name == "run" then
			-- Stop scanning if a non-patch mutation or shell command precedes patches.
			if #candidates == 0 then return nil end
		end
	end
	if #candidates < 2 then return nil end

	local plans = {}
	local errors = {}
	local first_failed_path = nil
	for _, entry in ipairs(candidates) do
		local plan, err = apply_patch_tool.prepare(entry.item.tc.args or {}, context)
		if plan then
			plans[entry.item.index] = plan
		else
			errors[entry.item.index] = err
			if not first_failed_path then
				first_failed_path = (entry.item.tc.args and entry.item.tc.args.path) or entry.target
			end
		end
	end
	return {
		plans = plans,
		errors = errors,
		first_failed_path = first_failed_path,
		committed = {},
		aborted = first_failed_path ~= nil,
	}
end

local function execute_flat_batch(tool_calls, context, on_tool)
	local shell_batch = {}
	local other_batch = {}
	local function is_cancelled()
		if type(context.cancelled) == "function" then
			return context.cancelled() == true
		end
		return false
	end

	for i, tc in ipairs(tool_calls) do
		if SHELL_TOOLS[tc.name] then
			local cmd = tool_to_command(tc.name, tc.args, context)
			if cmd then
				shell_batch[#shell_batch + 1] = { index = i, tc = tc, cmd = cmd }
			else
				other_batch[#other_batch + 1] = { index = i, tc = tc }
			end
		else
			other_batch[#other_batch + 1] = { index = i, tc = tc }
		end
	end

	local deduped_shell_batch = {}
	local shell_seen = {}
	for _, item in ipairs(shell_batch) do
		local key = item.tc.name .. "\0" .. item.cmd
		local existing = shell_seen[key]
		if existing then
			existing.duplicates = existing.duplicates or {}
			existing.duplicates[#existing.duplicates + 1] = item.index
		else
			shell_seen[key] = item
			deduped_shell_batch[#deduped_shell_batch + 1] = item
		end
	end
	shell_batch = deduped_shell_batch

	local results = {}
	local deduped_other_batch = {}
	local read_seen = {}
	local recent_read_keys = context.recent_read_keys or {}
	for _, item in ipairs(other_batch) do
		local key = read_call_key(item.tc, context)
		if key and read_seen[key] then
			results[item.index] = duplicate_read_result(read_seen[key])
		elseif key and recent_read_keys[key] then
			results[item.index] = already_read_result(recent_read_keys[key])
		else
			if key then
				read_seen[key] = item.index
			end
			deduped_other_batch[#deduped_other_batch + 1] = item
		end
	end
	other_batch = deduped_other_batch

	local write_targets = collect_write_targets(other_batch, context)
	local runnable_other_batch = {}
	for _, item in ipairs(other_batch) do
		local target = file_read_target(item.tc, context)
		if target and write_targets[target] and not path_exists(target) then
			results[item.index] = missing_creation_read_result(target)
		else
			runnable_other_batch[#runnable_other_batch + 1] = item
		end
	end
	other_batch = runnable_other_batch

	local pending_shell = 0
	if #shell_batch > 1 then
		pending_shell = #shell_batch

		for _, item in ipairs(shell_batch) do
			emit_start(on_tool, item.tc, item.index)
			local executor = context.executor or shell_util
			local function collected(execution)
				local result = format_result(item.tc.name, item.tc.args, execution.output, execution.code, context)
				results[item.index] = result
				for _, duplicate_index in ipairs(item.duplicates or {}) do
					results[duplicate_index] = result
				end
				if on_tool then
					on_tool({ type = "tool", call_id = event_call_id(item.tc, item.index), model_index = item.index, name = item.tc.name, args = item.tc.args, result = result })
				end
				pending_shell = pending_shell - 1
			end
			if executor.run_async then
				executor:run_async(item.cmd, {}, collected)
			else
				collected(executor:run(item.cmd, {}))
			end
		end
		while pending_shell > 0 do
			uv.run("once")
			if is_cancelled() then break end
		end
	elseif #shell_batch == 1 then
		local item = shell_batch[1]
		emit_start(on_tool, item.tc, item.index)
		local result = execute_tool(item.tc, item.index, context, on_tool)
		results[item.index] = result
		for _, duplicate_index in ipairs(item.duplicates or {}) do
			results[duplicate_index] = result
		end
		if on_tool then
			on_tool({ type = "tool", call_id = event_call_id(item.tc, item.index), model_index = item.index, name = item.tc.name, args = item.tc.args, result = result })
		end
	end

	local mutated_targets = {}
	local read_targets = collect_read_targets(other_batch, context)
	local read_batch_bytes = 0
	local max_read_batch_bytes = tonumber(context.session and context.session.read_batch_bytes)
		or MAX_READ_BATCH_BYTES
	max_read_batch_bytes = math.max(1000, math.floor(max_read_batch_bytes))
	local mutation_failed = false
	local pending_job_start = false
	local atomic_patches = stage_atomic_patches(other_batch, read_targets, context)
	for _, item in ipairs(other_batch) do
		-- Check cancellation between sequential tool executions
		if is_cancelled() then break end
		local tc = item.tc
		local mutation_target = file_mutation_target(tc, context)
		local result
		if tc.name == "run" and mutation_failed then
			result = skipped_run_after_failed_mutation_result()
		elseif JOB_CONTROL_TOOLS[tc.name] and pending_job_start then
			result = pending_job_id_result()
		elseif mutation_target and read_targets[mutation_target] then
			result = dependent_batch_result(mutation_target)
		elseif mutation_target and mutated_targets[mutation_target] then
			result = stale_batch_result(mutation_target)
		elseif FILE_READ_TOOLS[tc.name] and read_batch_bytes >= max_read_batch_bytes then
			result = read_budget_result(max_read_batch_bytes)
		elseif atomic_patches and (atomic_patches.plans[item.index] or atomic_patches.errors[item.index]) then
			emit_start(on_tool, tc, item.index)
			if atomic_patches.errors[item.index] then
				result = atomic_patches.errors[item.index]
			elseif atomic_patches.aborted then
				result = atomic_patch_aborted_result((tc.args and tc.args.path) or mutation_target, atomic_patches.first_failed_path)
			else
				local plan = atomic_patches.plans[item.index]
				result = apply_patch_tool.commit(plan, context)
				if result and not result.is_error then
					atomic_patches.committed[#atomic_patches.committed + 1] = plan
					if mutation_target then mutated_targets[mutation_target] = true end
				else
					atomic_patches.aborted = true
					atomic_patches.first_failed_path = (tc.args and tc.args.path) or mutation_target
					for j = #atomic_patches.committed, 1, -1 do
						apply_patch_tool.rollback(atomic_patches.committed[j])
					end
					atomic_patches.committed = {}
				end
			end
		else
			emit_start(on_tool, tc, item.index)
			result = execute_tool(tc, item.index, context, on_tool)
			if mutation_target and result and not result.is_error then
				mutated_targets[mutation_target] = true
			end
		end
		if result and not result.is_error and (tc.name == "job_start" or (tc.name == "run" and result.job)) then
			pending_job_start = true
		end
		if FILE_MUTATION_TOOLS[tc.name] and result and result.is_error then
			mutation_failed = true
		end
		if FILE_READ_TOOLS[tc.name] and result and not result.is_error and result.summary ~= "duplicate read" then
			read_batch_bytes = read_batch_bytes + #(result.content or "")
			if read_batch_bytes > max_read_batch_bytes then
				result = read_budget_result(max_read_batch_bytes)
			end
		end
		results[item.index] = result
		if on_tool then
			on_tool({ type = "tool", call_id = event_call_id(tc, item.index), model_index = item.index, name = tc.name, args = tc.args, result = result })
		end
	end

	while pending_shell > 0 do
		uv.run("once")
		if is_cancelled() then break end
	end

	return results
end

function parallel.execute_batch(tool_calls, context, on_tool)
	context = context or {}
	return execute_flat_batch(tool_calls, context, on_tool)
end

return parallel
