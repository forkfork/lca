-- Turn-local observation only. Keep complete evidence for a small FIFO of runs.
local progress = {}
local limit = 16

local function fingerprint(result)
	local output = result.content
	if not result.is_error or not (result.summary or ""):match("^exit %d+$")
		or type(output) ~= "string" or #output > 32768 or not output:find("%S") then return end
	-- Preserve assertion values, failure counts, test names and source locations.
	output = output:gsub("\27%[[%d;]*m", "")
		:gsub("(%d%d%d%d%-%d%d%-%d%d[T ])%d%d:%d%d:%d%d%.?%d*", "%1<time>")
		:gsub("([Pp][Ii][Dd][ :=]+)%d+", "%1<pid>")
		:gsub("/tmp/tmp%.[%w_%-]+/", "/tmp/<dir>/")
		:gsub("%(%d+%.?%d*ms%)", "(<ms>)")
		:gsub("%(%d+%.?%d*s%)", "(<s>)")
		:gsub(" in %d+%.?%d*s%f[%A]", " in <s>")
	if not output:find("%a") then return end
	return result.summary .. "\n" .. output
end

function progress.new()
	local runs, order, revision = {}, {}, 0
	return function(batch, results, mutations, emit)
		local changed, counts = false, {}
		for i, call in ipairs(batch) do
			local command = call.name == "run" and call.args and call.args.command
			if type(command) == "string" then counts[command] = (counts[command] or 0) + 1 end
			if mutations[call.name] and results[i] and not results[i].is_error then
				changed = true
			end
		end
		if changed then revision = revision + 1 end
		for i, call in ipairs(batch) do
			local command = call.name == "run" and call.args and call.args.command
			if type(command) == "string" and #command <= 4096 then
				local previous = runs[command]
				-- Parallel siblings cannot establish an edit-before-test order.
				local key = not changed and counts[command] == 1 and fingerprint(results[i] or {})
				if not key then
					runs[command] = nil
					if previous then
						for j, name in ipairs(order) do
							if name == command then table.remove(order, j) break end
						end
					end
				elseif previous and previous.key == key then
					if revision > previous.revision then
						previous.revision = revision
						previous.cycles = previous.cycles + 1
						if previous.cycles == 2 then
							emit("progress_observation", {
								kind = "unchanged_failure_after_edits", cycles = previous.cycles,
								baseline_call_id = previous.first, previous_call_id = previous.last,
								call_id = call.runtime_call_id,
							})
						end
						previous.last = call.runtime_call_id
					end
				else
					runs[command] = { key = key, revision = revision, cycles = 0,
						first = call.runtime_call_id, last = call.runtime_call_id }
				end
				if key and not previous then
					order[#order+1] = command
					if #order > limit then runs[table.remove(order, 1)] = nil end
				end
			end
		end
	end
end

return progress
