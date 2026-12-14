-- Local eval only. The caller owns dispatch and may supply an exact check.
local decide = dofile(assert(debug.getinfo(1, "S").source:match("^@(.+)/")) .. "/boundary.lua")
local M = {}

local status = [[
Local objective mode. Work toward the user's objective, checking the evidence
before claiming completion. End your final answer with exactly one line:
[goal:complete] if the objective is verified
[goal:continue] if useful authorized work remains and you can do it yourself
[goal:blocked] if you need user input or cannot proceed safely.
]]
M.guidance = status .. [[
Run any supplemental checks before the required verification command.
It must be the last shell command after all edits, since later commands
can change the files. Explain any blocker. Do not stop early just to request another turn.]]

M.conversational = status .. "Check your work before finishing. Explain any blocker."

function M.finish(state, result)
    state.remaining = state.remaining - 1
    local text = result.text or ""
    local intent = ("\n" .. text):match("\n%[goal:(%a+)%]%s*$")
    if result._cancelled or result.error or not intent then
        state.verified = false
        return "paused"
    end
    local action = decide(state, result.events or {}, intent)
    if action == "review" then
        state.repair_sent = true
        return "continue", "Completion evidence is incomplete. Use read to inspect each edited file against the original request. Resolve any failed verification within scope. Fix only confirmed gaps and respect all restrictions."
    end
    if state.repair_sent and action == "continue" then action = "paused" end
    if action == "paused" or action == "yield" then state.verified = false end
    if action ~= "complete" or not state.accept then return action end

    -- Only a trusted caller can supply this read-only artifact check.
    -- An unavailable verdict must never authorize more work.
    local ok, accepted = pcall(state.accept)
    if ok and accepted == true then return "complete" end
    state.verified = false
    if not ok or accepted ~= false or state.repair_sent then return "paused" end
    if state.remaining <= 0 then return "limited" end
    state.repair_sent = true
    return "continue", "The required command passed, but the finished files do not satisfy the objective. Review the original requirements, fix any gaps within scope and rerun the required check."
end

-- Synchronous local sessions only. The caller owns cancellation and queue flags.
function M.run(session, state, run_turn)
    assert(state.check == nil or (type(state.check) == "string" and state.check:find("%S")))
    assert(state.check or not state.accept, "artifact predicate requires an exact check")
    assert(math.type(state.remaining) == "integer" and state.remaining > 0)
    local turns = {}
    while state.remaining > 0 do
        if state.queued or state.busy then return "yield", turns end
        if state.interrupted or state.plan_only or state.error then return "paused", turns end
        local result = run_turn(session)
        turns[#turns + 1] = result
        if not result._cancelled and not result.error then
            session:add_assistant(result.text, result._output_items)
        end
        local action, followup = M.finish(state, result)
        if action ~= "continue" then return action, turns end
        session:add_user(followup or "Continue toward the original objective.")
    end
end

return M
