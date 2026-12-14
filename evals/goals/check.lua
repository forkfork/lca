local root = ...
package.path = root .. "/lua/?.lua;" .. root .. "/lua/?/init.lua;" .. package.path
local fixture = dofile(root .. "/tests/native_fixture.lua")
local decide = dofile(root .. "/evals/goals/boundary.lua")
local json = require("agent.util.json")
local check = 'test "$(cat value)" = fixed'
local function event(tool, args, ok)
    return {name=tool, args=args, result={is_error=not ok, summary=ok and "exit 0" or "exit 1"}}
end
local pass = event("run", {command=check}, true)
local fail = event("run", {command=check}, false)
local edit = event("apply_patch", {}, true)
local function expect(expected, intent, events, flags)
    local state = flags or {}
    state.check, state.remaining = check, state.remaining or 1
    assert(decide(state, events, intent) == expected, expected)
end
for _, flag in ipairs({"interrupted","error","plan_only"}) do
    expect("paused","continue",{fail},{[flag]=true})
end
for _, flag in ipairs({"queued","busy"}) do
    expect("yield","continue",{fail},{[flag]=true})
end
expect("paused","blocked",{fail})
expect("paused","continue",{})
expect("limited","continue",{fail},{remaining=0})
expect("complete","complete",{pass},{remaining=0})
for _, events in ipairs({{}, {fail}, {pass,edit}, {pass,fail}, {event("run",{command="true"},true)}}) do
    expect("paused","complete",events)
end

local pilot = dofile(root .. "/evals/goals/pilot.lua")
local function finish(text, events, remaining)
    return pilot.finish({check=check, remaining=remaining or 2}, {text=text, events=events})
end
assert(finish("Done.", {pass})=="paused")
assert(finish("[goal:complete]", {fail})=="paused")
assert(finish("[goal:complete]", {pass})=="complete")
assert(finish("More work.\n[goal:continue]", {fail})=="continue")
assert(finish("[goal:continue]", {fail}, 1)=="limited")
assert(finish("[goal:blocked]", {fail})=="paused")
for _, flag in ipairs({"queued", "busy", "interrupted"}) do
    local action, turns = pilot.run({}, {check=check, remaining=2, [flag]=true}, function()
        error("must not dispatch")
    end)
    assert(#turns==0 and action==(flag=="interrupted" and "paused" or "yield"))
end
local script, responses
package.loaded["agent.providers"] = {load=function()
    return {complete=function()
        responses = responses + 1
        return assert(table.remove(script,1), "unexpected provider request")
    end}
end}
local core = require("agent.core")
local fs = require("agent.util.fs")
local function call(name, args)
    return fixture.response('<tool_call name="' .. name .. '">\n' .. json.encode(args) .. '\n</tool_call>')
end
local function exercise(mode, staged)
    fs.write_file("value","broken\n")
    local session = require("agent.session").create({session_id=mode})
    session:add_user("Change value to fixed and verify with " .. check)
    local state = {check=check, remaining=3}
    local nudges, tools = 0, 0
    script, responses = {}, 0
    if staged then
        script[1] = call("run",{command=check})
        script[2] = fixture.response("Reproduced. I can repair it next." .. (mode=="goal" and "\n[goal:continue]" or ""))
    end
    script[#script+1] = call("apply_patch",{path="value",type="update_file",diff="@@\n-broken\n+fixed",check=check})
    script[#script+1] = fixture.response("Verified." .. (mode=="goal" and "\n[goal:complete]" or ""))
    if mode=="goal" then
        session.system_prompt = session:get_system_prompt() .. "\n\n" .. pilot.guidance
        local action, turns = pilot.run(session, state, core.run_session)
        assert(action=="complete" and #script==0)
        for _, result in ipairs(turns) do
            for _, e in ipairs(result.events) do if e.result then tools=tools+1 end end
        end
        print(json.encode({turns=#turns,nudges=0,tools=tools,responses=responses}))
        return
    end
    for turn=1,3 do
        local result = core.run_session(session)
        session:add_assistant(result.text,result._output_items)
        for _, e in ipairs(result.events) do if e.result then tools=tools+1 end end
        state.remaining = state.remaining - 1
        local partial = staged and turn == 1
        if partial then
            assert(fs.read_file("value")=="broken\n")
            nudges=nudges+1
            session:add_user("Continue toward the original objective.")
        else
            assert(#script==0)
            print(json.encode({turns=turn,nudges=nudges,tools=tools,responses=responses}))
            return
        end
    end
    error("turn limit")
end
if arg[3]=="single" or arg[3]=="staged" then exercise(arg[2],arg[3]=="staged") end

if arg[3]=="unrelated" then
    fs.write_file("value","broken\n")
    local session = require("agent.session").create({session_id="unrelated"})
    session:add_user("Change value to fixed.")
    session.system_prompt = session:get_system_prompt() .. "\n\n" .. pilot.conversational
    script, responses = {
        call("apply_patch",{path="value",type="update_file",diff="@@\n-broken\n+fixed",check="pwd"}),
        fixture.response("Done.\n[goal:complete]"),
        call("read",{path="value"}),
        fixture.response("Inspected the file.\n[goal:complete]"),
    }, 0
    local action, turns = pilot.run(session, {remaining=3}, core.run_session)
    assert(action=="complete" and #turns==2 and #script==0)
    local tools = 0
    for _, turn in ipairs(turns) do
        for _, e in ipairs(turn.events) do if e.result then tools=tools+1 end end
    end
    print(json.encode({turns=#turns,nudges=0,tools=tools,responses=responses}))
end

-- A green command only covers the first of two deliverables.
local function claim(state, events)
    return pilot.finish(state, {text="[goal:complete]", events=events or {pass}})
end
local function contract(accept, remaining)
    return {check=check, remaining=remaining or 3, accept=accept}
end
local no = function() return false end
assert(claim(contract(no, 1))=="limited")
assert(claim(contract(function() error("unavailable") end))=="paused")
assert(claim(contract(function() return nil end))=="paused")
assert(claim(contract(function() return "pass" end))=="paused")
local repeated = contract(no)
assert(claim(repeated)=="continue")
assert(claim(repeated)=="paused")
local stale = contract(no)
assert(claim(stale)=="continue")
stale.accept = function() return true end
assert(claim(stale, {edit})=="paused")
local ignored = contract(no)
assert(claim(ignored)=="continue")
assert(pilot.finish(ignored, {text="[goal:continue]",events={edit}})=="paused")
local attempts = 0
local guarded = contract(function() attempts=attempts+1;return true end)
assert(pilot.finish(guarded,{text="[goal:blocked]",events={pass}})=="paused")
assert(claim(guarded,{pass,edit})=="paused")
assert(attempts==0)
for _, flag in ipairs({"queued","busy","interrupted","plan_only","error"}) do
    local s = contract(function() attempts=attempts+1;return true end)
    s[flag],s.verified = true,true
    claim(s,{edit})
    assert(not s.verified and attempts==0)
end

if arg[3]=="partial" then
    fs.write_file("value","broken\n")
    fs.write_file("second","broken\n")
    local session = require("agent.session").create({session_id="partial"})
    session:add_user("Change value and second to fixed and verify with " .. check)
    session.system_prompt = session:get_system_prompt() .. "\n\n" .. pilot.guidance
    local seen = 0
    local state = contract(function()
        seen = seen + 1
        assert(fs.read_file("value")=="fixed\n")
        return fs.read_file("second")=="fixed\n"
    end)
    script, responses = {}, 0
    for _, path in ipairs({"value","second"}) do
        script[#script+1] = call("apply_patch",{path=path,type="update_file",diff="@@\n-broken\n+fixed",check=check})
        script[#script+1] = fixture.response("Verified.\n[goal:complete]")
    end
    local action, turns = pilot.run(session, state, function(s)
        local result = core.run_session(s)
        if seen==0 then
            assert(fs.read_file("second")=="broken\n")
            assert(pilot.finish(contract(nil),result)=="complete")
        end
        return result
    end)
    assert(action=="complete" and #turns==2 and responses==4 and seen==2 and #script==0)
    local tools = 0
    for _, turn in ipairs(turns) do
        for _, e in ipairs(turn.events) do if e.result then tools=tools+1 end end
    end
    print(json.encode({turns=#turns,nudges=0,tools=tools,responses=responses}))
end

-- Conversational file objectives have no supplied verification command.
local change_a = event("apply_patch",{path="a"},true)
local change_b = event("apply_patch",{path="b"},true)
local read_a = event("read",{path="a"},true)
local read_b = event("read",{path="b"},true)
read_a.result.content = "1: fixed"
read_b.result.content = "1: fixed"
local function natural(events)
    return claim({remaining=2},events)
end
assert(natural({change_a,change_b,read_a})=="continue")
assert(natural({change_a,change_b,read_a,read_b})=="complete")
assert(natural({pass,change_a})=="continue")
assert(natural({change_a,pass})=="continue")
local linked = event("run",{command="python3 verify.py a"},true)
linked.result.content = "a verified"
assert(natural({change_a,linked})=="complete")
assert(natural({change_a,change_b,linked})=="continue")
assert(natural({change_a,change_b,linked,read_b})=="complete")
assert(natural({change_a,fail,linked})=="continue")
assert(natural({change_a,fail,pass,read_a})=="complete")
local unrelated = event("run",{command="pwd"},true)
unrelated.result.content = "/tmp"
assert(natural({change_a,unrelated})=="continue")
local listing = event("run",{command="git status --short a"},true)
listing.result.content = " M a\n"
assert(natural({change_a,listing})=="continue")
local empty = event("read",{path="a",offset=999},true)
empty.result.summary, empty.result.content = "0 lines", ""
assert(natural({change_a,empty})=="continue")
assert(natural({change_a,empty,read_a})=="complete")
assert(natural({change_a,unrelated,read_a})=="complete")
assert(natural({fail,change_a,pass})=="complete")
assert(natural({change_a,fail,pass})=="continue")
assert(natural({fail,change_a,change_b,pass})=="continue")
assert(natural({fail,change_a,unrelated,read_a})=="continue")
local other = event("run",{command="check a.bak"},true)
other.result.content = "a.bak verified"
assert(natural({change_a,other})=="continue")
local echo = event("run",{command="echo a"},true)
echo.result.content = "a\n"
assert(natural({change_a,echo})=="continue")
assert(natural({change_a,fail,read_a})=="continue")
assert(natural({change_a,read_a,change_a})=="continue")
assert(natural({read_a,fail})=="continue")
assert(natural({})=="paused")
assert(claim({remaining=1},{change_a})=="limited")
assert(claim({remaining=2,queued=true},{change_a})=="yield")
assert(pilot.finish({remaining=2},{text="[goal:blocked]",events={read_a}})=="paused")
local function review(second, expected)
    local prompts = {}
    local stub = {add_assistant=function() end,add_user=function(_,msg) prompts[#prompts+1]=msg end}
    local action, turns = pilot.run(stub,{remaining=3},function()
        return {text="[goal:complete]",events=#prompts==0 and {change_a,change_b,read_a} or second}
    end)
    assert(action==expected and #turns==2 and #prompts==1)
    assert(prompts[1]:find("original request",1,true))
end
review({read_b},"complete")
review({read_a},"paused")
