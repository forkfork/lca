package.path = './lua/?.lua;./lua/?/init.lua;' .. package.path
pcall(require,'luarocks.loader')
local fixture = dofile('tests/native_fixture.lua')
local active, calls
package.loaded['agent.providers'] = {load=function() return {complete=function(messages)
 calls=calls+1
 if calls==1 then
  return fixture.response({text='<tool_call name="'..active..'">\n{"id":"job_22"}\n</tool_call>'})
 end
 assert(calls==2,'unexpected extra model call')
 local found=false
 for _,message in ipairs(messages.messages) do
  if (message.text or ''):find('status: exited',1,true) then found=true end
 end
 assert(found,'model did not receive job result')
 return {text='Review findings: the test job exited successfully. The project still needs review of error handling.'}
end} end}
for _,name in ipairs({'job_status','job_output','job_wait','job_stop'}) do
 require('agent.tools.'..name).execute=function()
  return {content='id: job_22\nstatus: exited\nexit_code: 0',summary='exited',is_error=false}
 end
end
local core=require('agent.core')
local sessions=require('agent.session')
local log_path=os.tmpname()
core.set_transcript(log_path)
for _,name in ipairs({'job_status','job_output','job_wait','job_stop'}) do
 active,calls=name,0
 local session=sessions.create({})
 session:add_user('review the quality of this project lca')
 local result=core.run_session(session)
 assert(calls==2,name..' terminated the review')
 assert(result.text:find('Review findings:',1,true),name..' returned job metadata as the answer')
end
local jobs = require("agent.jobs")
local original_status, original_snapshot = jobs.status, jobs.snapshot
local session = sessions.create({})
session.pending_jobs = { job_23 = true, job_24 = true }
jobs.status = function(_, id)
 if id == "job_23" then return { id=id, status="exited", exit_code=7 } end
 return { id=id, status="running" }
end
jobs.snapshot = function(_, id) return { id=id, status="running" } end
active,calls="job_status",0
session:add_user("review the quality of this project lca")
core.run_session(session)
jobs.status, jobs.snapshot = original_status, original_snapshot
assert(session.pending_jobs.job_24 and not session.pending_jobs.job_23)
core.set_transcript(nil)
local seen = {}
for line in io.lines(log_path..".jsonl") do
 local event = require("cjson").decode(line)
 if event.event == "job_observation" then seen[event.data.source] = event.data.job end
end
assert(seen.notice.id == "job_23" and seen.notice.exit_code == 7)
assert(seen.turn_end.id == "job_24" and seen.turn_end.status == "running")
local log_file=assert(io.open(log_path))
local log_text=log_file:read('*a')
log_file:close()
os.remove(log_path)
os.remove(log_path..'.jsonl')
for _,name in ipairs({'job_status','job_output','job_wait','job_stop'}) do
 assert(log_text:find('--- TOOL RESULT: '..name..' ---',1,true),'missing readable result for '..name)
end
assert(log_text:find('exit_code: 0',1,true),'missing job exit status in readable log')
print('Job tools return results to the model instead of ending the task: PASS')
