package.path="trial/lua/?.lua;"..package.path
local r=require('agent.tool_registry')
local batch=require('agent.parallel')
assert(not r.get('recall'))
r.install_recall("verified observation")
assert(r.execute('recall',{id='../untrusted'},{}).is_error)
local actions={{name='grep',args={path='src/sds.c',pattern='sdssubstr'}},{name='recall',args={id='m2'}}}
local results=batch.execute_batch(actions,{cwd=assert(require('luv').fs_realpath("trial/evals/scenarios/valkey_sds_slice/fixture"))})
assert(results[1].content:find('sdssubstr') and results[2].content=='verified observation')
assert(r.execute('recall',{id='m1'},{}).content:find('Tcl'))
assert(r.execute('recall',{id='m3'},{}).content:find('GoogleTest'))
print("batch smoke passed")
