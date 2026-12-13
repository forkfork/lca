package.path = './lua/?.lua;./lua/?/init.lua;' .. package.path
local progress = require("agent.progress")
local observe, events = progress.new(), {}
local function emit(event, data)
	assert(event == "progress_observation" and data.kind == "unchanged_failure_after_edits")
	events[#events+1] = data
end
local mutations = {apply_patch=true}
local edit = {name="apply_patch"}
local function patch(failed)
	observe({edit}, {{is_error=failed}}, mutations, emit)
end
local function run(id, text, summary, command)
	observe({{name="run", args={command=command or "make test"}, runtime_call_id=id}},
		{{is_error=summary ~= "ok", summary=summary or "exit 1", content=text or "FAIL x"}}, mutations, emit)
end

run(1, "FAIL x (0.1s) pid=42 /tmp/tmp.abc/x")
patch(true)
run(2, "FAIL x (0.2s) pid=44 /tmp/tmp.tmp/x")
patch()
patch()
run(3, "FAIL x (0.3s) pid=45 /tmp/tmp.x/x")
run(4, "FAIL x (0.4s) pid=45 /tmp/tmp.x/x")
assert(#events == 0)
patch()
run(5, "FAIL x (0.5s) pid=46 /tmp/tmp.y/x")
assert(#events == 1 and events[1].baseline_call_id == 1 and events[1].previous_call_id == 3
	and events[1].call_id == 5 and events[1].cycles == 2)
patch()
run(6, "FAIL x (0.6s) pid=47 /tmp/tmp.z/x")
assert(#events == 1)

for _,reset in ipairs({
	function() run(3, "FAIL y") end,
	function() run(3, "FAIL x", "exit 2") end,
	function() run(3, "PASS", "ok") end,
	function() run(3, "FAIL x", "exit 1, truncated") end,
	function() run(3, "") end,
	function() for i=1,16 do run(i,nil,nil,"check "..i) end end,
	function()
		local check = {name="run",args={command="make test"}}
		local failure = {is_error=true,summary="exit 1",content="FAIL x"}
		observe({check,edit},{failure,{}},mutations,emit)
	end,
}) do
	observe, events = progress.new(), {}
	run(1)
	patch()
	run(2)
	patch()
	reset()
	patch()
	run(4)
	assert(#events == 0)
	patch()
	run(5)
	run(6,nil,nil,"different")
	assert(#events == 0)
	patch()
	run(7)
	assert(#events == 1)
end
