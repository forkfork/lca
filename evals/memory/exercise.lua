-- Drive the real local engine offline with scripted native calls in an isolated fixture.
local root, action, id, prompt, command, broken, fixed = ...
package.path = root .. "/lua/?.lua;" .. root .. "/lua/?/init.lua;" .. package.path
local fs = require("agent.util.fs")
local json = require("agent.util.json")
local fixture = dofile(root .. "/tests/native_fixture.lua")
local function call(name, args)
    return fixture.response('<tool_call name="' .. name .. '">\n' .. json.encode(args) .. '\n</tool_call>')
end
local calls = {}
if action ~= "probe" then
    fs.write_file("regression.c", fs.read_file(broken))
    calls[1] = call("run", {command=command})
    local diff = "@@\n-" .. fs.read_file(broken):gsub("\n$", ""):gsub("\n","\n-")
        .. "\n+" .. fs.read_file(fixed):gsub("\n$", ""):gsub("\n","\n+")
    calls[2] = call("apply_patch", {type="update_file",path="regression.c",diff=diff,
        check=action=="attached" and command or nil})
    if action ~= "attached" then calls[3] = call("run",{command=command}) end
end
local prompts, events = {}, {}
package.loaded["agent.providers"] = {load=function()
    return {complete=function(request)
        prompts[#prompts+1] = request.system_prompt:match("Prior local observation[^\n]*") or ""
        return calls[#prompts] or fixture.response("Done.")
    end}
end}
local core = require("agent.core")
dofile(root .. "/evals/memory/memory.lua").install(core)
local session = require("agent.session").create({session_id=id})
session:add_user(prompt)
local result = core.run_session(session,nil,function(e)
    if e.result then events[#events+1]={e.name,e.result.summary,e.result.content:sub(1,400)} end
end)
assert(result.text=="Done.")
assert(not session:get_system_prompt():find("Prior local observation",1,true))
print(json.encode({prompts=prompts,events=events}))
