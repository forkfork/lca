local root = (arg[0]:match("^(.*)/[^/]+$") or ".") .. "/.."
package.path = root .. "/lua/?.lua;" .. root .. "/lua/?/init.lua;" .. package.path
pcall(require, "luarocks.loader")
local fixture = dofile(root .. "/tests/native_fixture.lua")
local verify = require("agent.verification")
local json = require("agent.util.json")
local fs = require("agent.util.fs")
local uv = require("luv")

local listing = string.rep("test_ok (tests.C.test_ok) ... ok\n", 12)
local failure = "======\nFAIL: test_bad\nAssertionError: mismatch\nRan 13 tests in 0.002s\nFAILED (failures=1)"
local text = listing .. failure
local report = verify.output({summary="exit 1", content=text})
assert(report == "[unittest: 12 passing cases omitted]\n" .. failure)
for _, raw in ipairs({listing, failure, "arbitrary\ntext", "Ran 21 tests in 0.02s\nOK"}) do
	assert(verify.output({summary="exit 0", content=raw}) == raw)
end
assert(verify.output({summary="exit 1, truncated", content=text}) == text)
assert(not pcall(verify.prompt, "task", "  "))
assert(verify.prompt("ordinary", nil) == "ordinary")

local response
package.loaded["agent.providers"] = {load=function()
	return {complete=function() return fixture.response(table.remove(response, 1) or "done") end}
end}
local core = require("agent.core")
local sessions = require("agent.session")
local path = os.tmpname()
local function call(name, args)
	return '<tool_call name="' .. name .. '">\n' .. json.encode(args) .. '\n</tool_call>'
end
local function edit(old, new, command)
	return call("apply_patch", {type="update_file",path=path,check=command,diff="@@\n-"..old.."\n+"..new})
end
local function exercise(steps, command, cancel_after_edit)
	fs.write_file(path, "one\n")
	response = steps
	local session = sessions.create({})
	session:add_user(verify.prompt("Edit the fixture", command))
	local runs, cancelled = {}, false
	core.run_session(session, nil, function(event)
		if not event.result then return end
		if event.name == "run" then runs[#runs+1] = event end
		if cancel_after_edit and event.name == "apply_patch" then cancelled = true end
	end, nil, nil, {verify_command=command, cancelled=function() return cancelled end})
	local messages = {}
	for _, m in ipairs(session.messages) do messages[#messages+1] = m.text or "" end
	return runs, table.concat(messages, "\n")
end
local patch = edit("one","two")
local check = "grep -q three " .. require("agent.util.shell").quote(path)
local runs, history = exercise({patch, edit("two","three")}, check)
assert(#runs == 2 and runs[1].result.is_error and not runs[2].result.is_error)
assert(history:find("[Automatic verification: exit 1]",1,true))
assert(history:find("[Automatic verification: exit 0]",1,true))
assert(#exercise({patch}, nil) == 0)
assert(#exercise({edit("missing","two")}, check) == 0)
assert(#exercise({patch}, check, true) == 0)
assert(#exercise({call("read", {path=path})}, check) == 0)
local explicit = exercise({patch .. "\n" .. call("run",{command=check})}, check)
assert(#explicit == 1 and not explicit[1].call_id:match("^verify%-"))
local ready = edit("one", "two", check)
runs, history = exercise({ready, edit("two", "three", check)})
assert(#runs == 2 and runs[1].result.is_error and not runs[2].result.is_error)
assert(history:find("[Automatic verification: exit 1]", 1, true))
assert(history:find("[Automatic verification: exit 0]", 1, true))
assert(#exercise({edit("missing", "two", check)}) == 0)
assert(#exercise({ready}, nil, true) == 0)
assert(#exercise({edit("one", "two", " ")}) == 0)
assert(#exercise({ready .. "\n" .. edit("two", "three")}) == 0)
runs = exercise({ready .. "\n" .. call("run", {command=check})})
assert(#runs == 1 and not runs[1].call_id:match("^verify%-"))
runs = exercise({ready}, "true")
assert(#runs == 1 and runs[1].args.command == "true")
assert(uv.fs_unlink(path))
print("Post-edit verification tests passed")
