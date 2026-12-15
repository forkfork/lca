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

-- Omit only clean, successful verbose test case lines before diagnostics/summary.
-- Keep all diagnostics, unknown formats, warnings and truncated results intact.
local function split_lines_keep_nl(text)
	local lines = {}
	for line in text:gmatch("[^\n]*\n?") do
		if line ~= "" then lines[#lines + 1] = line end
	end
	return lines
end

local function fold_unittest(text)
	local count = tonumber(text:match("\nRan (%d+) tests in [%d.]+s\n"))
	if not count or count < 10 then return nil end
	local kept, passed, listing = {}, 0, true
	for _, line in ipairs(split_lines_keep_nl(text)) do
		if line:match("^======") or line:match("^%-%-%-%-%-%-") then listing = false end
		if listing and line:match("^test_[%w_]+ %([%w_%.]+%) %.%.%. ok\n$") then
			passed = passed + 1
		else
			kept[#kept + 1] = line
		end
	end
	if passed < 10 or passed > count then return nil end
	return ("[unittest: %d passing cases omitted]\n"):format(passed) .. table.concat(kept)
end

local function fold_cargo_test(text)
	local count = tonumber(text:match("\ntest result: [^;\n]+%. (%d+) passed;"))
	if not count or count < 10 then return nil end
	local kept, passed, listing = {}, 0, true
	for _, line in ipairs(split_lines_keep_nl(text)) do
		if line:match("^failures:\n$") or line:match("^test result:") then listing = false end
		if listing and line:match("^test [%w_:%.%-]+ %.%.%. ok\n$") then
			passed = passed + 1
		else
			kept[#kept + 1] = line
		end
	end
	if passed < 10 or passed > count then return nil end
	return ("[cargo test: %d passing cases omitted]\n"):format(passed) .. table.concat(kept)
end

local function fold_pytest(text)
	local count = tonumber(text:match("(%d+) passed"))
	if not count or count < 10 or not text:find("test session starts", 1, true) then return nil end
	local kept, passed, listing = {}, 0, true
	for _, line in ipairs(split_lines_keep_nl(text)) do
		if line:match("^===+ FAILURES ===+") or line:match("^===+ ERRORS ===+") or line:match("^===+ short test summary") then
			listing = false
		end
		if listing and line:match("^[^%s].*::[^%s]+ PASSED%s*%[.*%]\n$") then
			passed = passed + 1
		else
			kept[#kept + 1] = line
		end
	end
	if passed < 10 or passed > count then return nil end
	return ("[pytest: %d passing cases omitted]\n"):format(passed) .. table.concat(kept)
end

local function fold_go_test(text)
	if not (text:match("\nPASS\n") or text:match("\nFAIL\n") or text:match("\nok%s+")) then return nil end
	local lines = split_lines_keep_nl(text)
	local kept, passed, i = {}, 0, 1
	while i <= #lines do
		local name = lines[i]:match("^=== RUN%s+([^%s]+)\n$")
		local next_name = name and lines[i + 1] and lines[i + 1]:match("^%-%-%- PASS: ([^%s]+) %([%d%.]+s%)\n$")
		if name and next_name == name then
			passed = passed + 1
			i = i + 2
		else
			kept[#kept + 1] = lines[i]
			i = i + 1
		end
	end
	if passed < 10 then return nil end
	return ("[go test: %d passing cases omitted]\n"):format(passed) .. table.concat(kept)
end

function verification.output(result)
	local text = result.content or ""
	if not (result.summary or ""):match("^exit %d+$") then return text end
	return fold_unittest(text)
		or fold_cargo_test(text)
		or fold_pytest(text)
		or fold_go_test(text)
		or text
end

return verification
