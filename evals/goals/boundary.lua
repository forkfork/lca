-- Evidence of inspection is not a semantic correctness verdict.
-- A path in a command alone could be a different file or an unchecked
-- argument. Require a matching result line with more than a bare filename.
local function mentions(text, path)
    local escaped = path:gsub("(%W)", "%%%1")
    return (" " .. text .. " "):find("[^%w_./-]" .. escaped .. "[^%w_./-]") ~= nil
end

local function linked(command, output, path)
    -- A status listing identifies dirty paths without checking their contents.
    if command:match("%f[%w]git%s+status%f[%W]") then return false end
    if not mentions(command, path) then return false end
    for line in output:gmatch("[^\n]+") do
        if mentions(line, path) and line:match("^%s*(.-)%s*$") ~= path then return true end
    end
    return false
end

local function observe(state, e)
    local path = e.args and e.args.path
    if e.name == "run" then
        local command = e.args and e.args.command or ""
        local passed = not e.result.is_error and
            (e.result.summary == "exit 0" or e.result.summary == "exit 0, truncated")
        local recovered = passed and state.failed_command == command
        if not passed then
            state.failed_command = command
        elseif recovered then
            state.failed_command = nil
        end
        if passed and state.pending then
            -- A failing check can turn green without printing source paths.
            -- Only credit the sole pending file edited after that failure.
            local first = next(state.pending)
            local single = first and not next(state.pending, first)
            for file, prior_failure in pairs(state.pending) do
                if (single and recovered and prior_failure == command)
                    or linked(command, e.result.content or "", file) then
                    state.pending[file] = nil
                end
            end
        end
        state.verified = passed and not state.failed_command and
            (not state.pending or not next(state.pending))
    elseif e.name == "apply_patch" and path and not e.result.is_error then
        state.verified = false
        state.pending = state.pending or {}
        state.pending[path] = state.failed_command or true
    elseif e.name == "read" and path and not e.result.is_error
        and (e.result.content or ""):find("%S") and not (e.result.summary or ""):match("^0 lines") then
        if state.pending then state.pending[path] = nil end
        state.verified = not state.failed_command and (not state.pending or not next(state.pending))
    elseif e.name ~= "grep" and e.name ~= "find" and e.name ~= "update_plan" then
        state.verified = false
    end
end

return function(state, events, intent)
    if state.interrupted or state.error or state.plan_only then return "paused" end
    if state.queued or state.busy then return "yield" end
    local used = false
    for _, e in ipairs(events) do
        if e.result then
            used = true
            if not state.check then
                observe(state, e)
            elseif e.name == "run" then
                state.verified = e.args.command == state.check and
                    e.result.summary == "exit 0" and not e.result.is_error
            elseif e.name ~= "read" and e.name ~= "grep" and e.name ~= "find" then
                state.verified = false
            end
        end
    end
    if intent == "complete" and state.verified then return "complete" end
    if state.remaining <= 0 then return "limited" end
    if not state.check and intent == "complete" and used and not state.repair_sent then
        return "review"
    end
    if intent ~= "continue" or not used then return "paused" end
    return "continue"
end
