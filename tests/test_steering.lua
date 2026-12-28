package.path = "./lua/?.lua;./lua/?/init.lua;" .. package.path
pcall(require, "luarocks.loader")

local fixture = dofile("tests/native_fixture.lua")
local complete
package.loaded["agent.providers"] = {
	load = function() return { complete = function(req) return complete(req) end } end,
}
local core = require("agent.core")
local sessions = require("agent.session")
local tui = require("agent.tui")
local goal = require("agent.goal")

local function setup()
	local session = sessions.create({})
	session:add_user("Prepare the report")
	local app = tui.App.new()
	app.busy = true
	app.input = tui.Input.new(app.editor)
	app.commit_user = function() end
	return app, session
end

-- Corrections cannot jump over commands or turn their payload into a command.
local app, session = setup()
session.goal = goal.new("Prepare the report", { max_turns = 3 })
local saved
app.on_queue = function(queue) saved = #queue end
app.submitted = { "/goal pause", "/steer no edits", "/steer !literal", "later" }
assert(not app:take_steering(session))
table.remove(app.submitted, 1)
assert(app:take_steering(session))
assert(saved == 1 and app.submitted[1] == "later")
assert(session.messages[3].text == "!literal" and session.messages[3].role == "user")
assert(session.goal.steering_notes[1] == "no edits")
assert(not app:take_steering(session))

for _, scenario in ipairs({ "proposal", "answer", "after read", "cancel", "ordinary" }) do
	local a, s = setup()
	s.tool_scope = "local_only"
	local calls, results = 0, 0
	local function redirect()
		a:feed_input("/steer explain only\r")
	end
	complete = function(req)
		calls = calls + 1
		assert(req.tool_scope == "local_only")
		if calls == 1 then
			if scenario == "after read" then
				return fixture.response('<tool_call name="read">\n{"path":"README.md","limit":1}\n</tool_call>')
			elseif scenario == "ordinary" then
				a:feed_input("later\r")
				return fixture.response("finished")
			end
			redirect()
			if scenario == "cancel" then a:feed_input(string.char(3)) end
			if scenario == "answer" then return fixture.response("obsolete") end
			return fixture.response('<tool_call name="run">\n{"command":"echo obsolete"}\n</tool_call>')
		end
		assert(calls == 2)
		local last = req.messages[#req.messages]
		assert(last.role == "user" and last.text == "explain only")
		return fixture.response("revised")
	end
	local reply = core.run_session(s, nil, function(e)
		if not e.result then return end
		results = results + 1
		assert(e.name == "read" and not e.result.is_error)
		redirect()
	end, nil, nil, {
		take_steering = function() return a:take_steering(s) end,
		cancelled = function() return a.cancel_requested end,
	})
	if scenario == "cancel" then
		assert(calls == 1 and reply._cancelled and #s.messages == 1)
	elseif scenario == "ordinary" then
		assert(calls == 1 and reply.text == "finished" and a.submitted[1] == "later")
	else
		assert(reply.text == "revised" and reply._turn_usage.model_calls == 2)
		assert(#a.submitted == 0)
		if scenario == "after read" then
			assert(results == 1 and s.messages[3].native_call_id and s.messages[3].tool_name == "read")
		else
			assert(results == 0 and #s.messages == 2)
		end
	end
end
