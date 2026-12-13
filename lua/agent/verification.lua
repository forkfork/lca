-- Only explicit caller or native patch arguments supply commands. Never extract commands from messages.
local verification = {}

function verification.prompt(prompt, command)
	if not command then return prompt end
	assert(command:find("%S") and not command:find("%z"), "verification command required")
	return prompt .. "\n\nAutomatic verification is enabled for this task. After each successful file-edit batch without shell or job actions, LCA runs the following check and returns its result with the edit. Do not repeat a check already run on the current changes. If a check fails, diagnose it before finishing.\n" .. command
end

function verification.after(batch, results, mutations, reads)
	local last
	for i, call in ipairs(batch) do
		if not results[i] or results[i].is_error then return end
		if mutations[call.name] then
			last = i
		elseif not reads[call.name] and call.name ~= "update_plan" then
			return
		end
	end
	return last
end

-- Omit only full, successful unittest case lines before the summary.
-- Keep all diagnostics, unknown formats and truncated results intact.
function verification.output(result)
	local text = result.content or ""
	if not (result.summary or ""):match("^exit %d+$") then return text end
	local count = tonumber(text:match("\nRan (%d+) tests in [%d.]+s\n"))
	if not count or count < 10 then return text end
	local kept, passed = {}, 0
	local listing = true
	for line in text:gmatch("[^\n]*\n?") do
		if line:match("^======") or line:match("^%-%-%-%-%-%-") then listing = false end
		if listing and line:match("^test_[%w_]+ %([%w_%.]+%) %.%.%. ok\n$") then
			passed = passed + 1
		else
			kept[#kept + 1] = line
		end
	end
	if passed < 10 or passed > count then return text end
	return ("[unittest: %d passing cases omitted]\n"):format(passed) .. table.concat(kept)
end

return verification
