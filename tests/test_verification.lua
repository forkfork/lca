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
-- Generalized folding: cargo test, pytest, go test (preserving all diagnostics & logs)
do
	local cargo_ok = ""
	for i = 1, 12 do cargo_ok = cargo_ok .. string.format("test mod::case_%d ... ok\n", i) end
	local cargo_fail = "test mod::broken ... FAILED\n\nfailures:\n---- mod::broken stdout ----\nassert failed\n\ntest result: FAILED. 12 passed; 1 failed; 0 ignored\n"
	local cargo_folded = verify.output({summary="exit 1", content="\nrunning 13 tests\n" .. cargo_ok .. cargo_fail})
	assert(cargo_folded == "[cargo test: 12 passing cases omitted]\n\nrunning 13 tests\n" .. cargo_fail)

	local pytest_head = "============================= test session starts ==============================\n"
	local pytest_ok = ""
	for i = 1, 12 do pytest_ok = pytest_ok .. string.format("tests/test_a.py::test_%d PASSED [ %2d%%]\n", i, i * 7) end
	local pytest_fail = "tests/test_a.py::test_bad FAILED [100%]\n=== FAILURES ===\nassert 1 == 2\n1 failed, 12 passed in 0.10s\n"
	local pytest_folded = verify.output({summary="exit 1", content=pytest_head .. pytest_ok .. pytest_fail})
	assert(pytest_folded == "[pytest: 12 passing cases omitted]\n" .. pytest_head .. pytest_fail)

	local go_ok = ""
	for i = 1, 12 do go_ok = go_ok .. string.format("=== RUN   TestCase%d\n--- PASS: TestCase%d (0.00s)\n", i, i) end
	local go_logged = "=== RUN   TestWithLog\n    a_test.go:10: diagnostic note\n--- PASS: TestWithLog (0.00s)\n"
	local go_fail = "=== RUN   TestBad\n    a_test.go:20: fail\n--- FAIL: TestBad (0.00s)\nFAIL\n"
	local go_folded = verify.output({summary="exit 1", content=go_ok .. go_logged .. go_fail})
	assert(go_folded == "[go test: 12 passing cases omitted]\n" .. go_logged .. go_fail)
end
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
local function exercise(steps, command, cancel_after_edit, scope)
	fs.write_file(path, "one\n")
	response = steps
	local session = sessions.create({tool_scope=scope})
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
-- Removing hosted search leaves local patch checks and cancellation intact.
runs = exercise({ready}, nil, false, "local_only")
assert(#runs == 1 and runs[1].args.command == check and runs[1].result.is_error)
assert(#exercise({ready}, nil, true, "local_only") == 0)
assert(#exercise({ready}, nil, false, "none") == 0)
assert(#exercise({ready}, nil, false, "web_only") == 0)
assert(uv.fs_unlink(path))
print("Post-edit verification tests passed")
