package.path = './lua/?.lua;./lua/?/init.lua;' .. package.path
pcall(require,'luarocks.loader')
local uv = require('luv')
local store = require('agent.trace_log')
local json = require('agent.util.json')
local fs = require('agent.util.fs')
local root = assert(uv.fs_mkdtemp('/tmp/lca-trace-store-XXXXXX'))
local target = root .. '/trace.log'
local function event(writer, n, kind)
	writer:event({sequence=n, event=kind or 'log_open', turn_id=0, data={}})
end
local first=store.open(target);event(first,1);first:text('old text\n');first:close()
local prefix=fs.read_file(target .. '.jsonl')
local second=store.open(target);assert(second.id~=first.id);event(second,1);second:close()
assert(fs.read_file(target .. '.jsonl'):sub(1,#prefix)==prefix)
assert(fs.read_file(target)=='old text\n')
-- A torn record is retained as evidence and isolated from the next run's JSON.
local torn=assert(io.open(target .. '.jsonl','a'));torn:write('{"broken":');torn:close()
local third=store.open(target);assert(third.recovered_tail);event(third,1);third:close()
local content=fs.read_file(target .. '.jsonl')
assert(content:find('{"broken":\n',1,true))
assert(json.decode(content:match('([^\n]+)\n$')).trace_id==third.id)
assert(uv.fs_stat(target).mode & 511 == tonumber('600',8))
assert(uv.fs_stat(target .. '.jsonl').mode & 511 == tonumber('600',8))
-- Only semantic boundaries force a disk sync; wire chunks remain cheap.
local old_sync=uv.fs_fsync;local syncs=0
uv.fs_fsync=function(...) syncs=syncs+1;return old_sync(...) end
local fourth=store.open(root .. '/sync.log');syncs=0
event(fourth,1,'transport_chunk');assert(syncs==0)
event(fourth,2,'model_request');assert(syncs==1)
fourth:event({sequence=3,event='tool_event',data={event={name='read',phase='finish',result={}}}});assert(syncs==1)
fourth:event({sequence=4,event='tool_event',data={event={name='write',phase='finish',result={}}}});assert(syncs==2)
event(fourth,5,'tool_batch_end');assert(syncs==3)
fourth:close();assert(syncs==5)
uv.fs_fsync=old_sync
-- Storage failures remain visible and descriptors can still be closed.
local fifth=store.open(root .. '/failure.log')
uv.fs_fsync=function() return nil,'injected sync failure' end
local ok,err=pcall(event,fifth,1,'model_response');assert(not ok and tostring(err):find('injected',1,true))
uv.fs_fsync=old_sync;fifth:close()
-- Default-path behavior is tested with an injected environment, not the real home.
local old_getenv=os.getenv
os.getenv=function(name) if name=='XDG_STATE_HOME' then return root .. '/state' end;return old_getenv(name) end
local generated=store.default_path();assert(generated:find(root .. '/state/lca/logs/',1,true)==1)
assert(uv.fs_stat(root .. '/state/lca/logs').mode & 511 == tonumber('700',8))
os.getenv=old_getenv
-- Kill a separate writer without close: its complete synced records survive.
local script=root .. '/child.lua'
fs.write_file(script, 'package.path="./lua/?.lua;./lua/?/init.lua;"..package.path; pcall(require,"luarocks.loader"); local w=require("agent.trace_log").open(arg[1]); w:event({sequence=1,event="log_open",turn_id=0,data={}}); w:event({sequence=2,event="model_request",turn_id=1,data={}}); io.write("ready\\n"); io.flush(); require("luv").sleep(60000)')
local ready='';local out=uv.new_pipe(false)
local child
child=assert(uv.spawn('lua5.5',{args={script,root .. '/killed.log'},stdio={nil,out,nil}},function() child:close();if not out:is_closing() then out:close() end end))
out:read_start(function(err,data) assert(not err);if data then ready=ready..data;if ready:find('ready',1,true) then child:kill('sigkill') end end end)
uv.run();assert(ready:find('ready',1,true))
local survived=fs.read_file(root .. '/killed.log.jsonl');local count=0
for line in survived:gmatch('[^\n]+') do json.decode(line);count=count+1 end
assert(count==2)
local function remove(dir)
	local scan=assert(uv.fs_scandir(dir));while true do local name,kind=uv.fs_scandir_next(scan);if not name then break end;local p=dir..'/'..name;if kind=='directory' then remove(p) else assert(uv.fs_unlink(p)) end end;assert(uv.fs_rmdir(dir))
end
remove(root)
print('trace persistence, append, torn-tail recovery, permissions, fsync failures and SIGKILL: PASS')
