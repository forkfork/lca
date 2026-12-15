local root = assert(require('luv').cwd())
package.path = root .. '/lua/?.lua;' .. root .. '/lua/?/init.lua;' .. package.path
require('luarocks.loader')
local json = require('agent.util.json')
local state = require('agent.operational_state')
local compaction = require('agent.compaction')
local session = require('agent.session').create({})
local provider = require('agent.providers.codex')
local function observe(command, id)
 local args = {command = command}
 state.observe(session, {phase='start', name='run', args=args, call_id=id})
 state.observe(session, {phase='finish', name='run', args=args, call_id=id, result={summary='exit 0',content='check passed'}})
end
local function body()
 return json.decode(provider._request_body({model='gpt-6-astra',system_prompt='Test',tool_scope='none',messages=state.request_messages(session)}))
end
session:add_user('Verify the change.')
observe('check-before-compaction', 'one')
-- Ordinary history must not acquire a changing synthetic tail.
assert(#state.request_messages(session) == 1)
local original = compaction.generate_summary
compaction.generate_summary = function() return 'Verification remains relevant.' end
assert(compaction.compact(session,{force=true}))
local first = body()
assert(session.messages[1].text:find('check-before-compaction',1,true))
local frozen = session.messages[1].text
session:add_assistant('I will inspect the result.')
session:add_user('Inspection found no changes.')
observe('inspect-after-compaction','two')
local second = body()
for i, item in ipairs(first.input) do
 assert(json.encode(item) == json.encode(second.input[i]), 'serialized prior request changed at item ' .. i)
end
assert(session.messages[1].text == frozen)
assert(state.tokens(session) == 0, 'persisted snapshot must not be counted twice')
assert(compaction.compact(session,{force=true}))
assert(session.messages[1].text:find('inspect-after-compaction',1,true))
local _, snapshots = session.messages[1].text:gsub('<operational%-state>','')
assert(snapshots == 1, 'compaction must replace the checkpoint rather than accumulate snapshots')
compaction.generate_summary = original
-- Cache-aligned slimming: crossing 60k tokens below compaction threshold must
-- keep the serialized prefix strictly append-only; exceeding threshold with no
-- prior completed turns falls back to a coarse epoch slim.
do
	local core = require('agent.core')
	local providers = require('agent.providers')
	local orig_load = providers.load
	local calls = 0
	local inputs = {}
	providers.load = function()
		return {
			complete = function(req)
				calls = calls + 1
				local decoded = json.decode(provider._request_body(req))
				inputs[calls] = decoded.input
				if calls <= 4 then
					local cid = 'c_' .. calls
					return {
						text = '',
						_native_tool_calls = { { name = 'ls', args = { path = '.' }, native_call_id = cid } },
						_output_items = { { type = 'function_call', call_id = cid, name = 'ls', arguments = '{"path":"."}' } },
					}
				end
				return { text = 'done', _native_tool_calls = {}, _output_items = {} }
			end,
		}
	end
	local s = require('agent.session').create({ model = 'gpt-6.3-astra', context_compaction_threshold = 150000 })
	s:add_user('inspect')
	-- Seed a large >60k-token tool result inside the active turn (below 150k threshold)
	s:add_tool_result('run', '<tool_result name="run" status="ok" command="check">' .. string.rep('x', 260000) .. '</tool_result>')
	local ok, err = pcall(core.run_session, s)
	providers.load = orig_load
	assert(ok, err)
	assert(#inputs == 5)
	for step = 2, #inputs do
		for i, item in ipairs(inputs[step - 1]) do
			assert(json.encode(item) == json.encode(inputs[step][i]),
				'prefix mutated at step ' .. step .. ' item ' .. i)
		end
	end
end
print('PASS operational cache: immutable serialized prefix, updated compaction snapshot, no transient tail')
