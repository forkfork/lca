package.path='./lua/?.lua;./lua/?/init.lua;'..package.path
local shell=require('agent.util.shell')
local uv=require('luv')
for _,case in ipairs({{'--help',0},{'help',0},{'not-a-command',2}}) do
 local stdout,stderr=os.tmpname(),os.tmpname()
 local ok,_,code=os.execute(shell.quote(uv.exepath())..' bin/lca '..shell.quote(case[1])..' >'..shell.quote(stdout)..' 2>'..shell.quote(stderr))
 local out=assert(io.open(stdout)):read('*a');local err=assert(io.open(stderr)):read('*a')
 os.remove(stdout);os.remove(stderr)
 assert((ok and 0 or code)==case[2],'incorrect CLI exit for '..case[1])
 if case[2]==0 then assert(out:find('Usage:',1,true) and err=='') else assert(err:find('Usage:',1,true)) end
end
print('PASS explicit help succeeds; invalid command fails')

-- No interpreter, LuaRocks, or sibling launchers are available on PATH.
for _,args in ipairs({'run', 'repl --invalid', '--invalid', 'auth', 'login --help'}) do
 local result=shell:run('PATH=/nonexistent '..shell.quote(uv.exepath())..' bin/lca '..args, {timeout=5000})
 assert(result.code==2 and result.output:lower():find('usage:',1,true),args..': '..result.output)
end

local launcher=shell.quote(uv.exepath())..' bin/lca sandbox '
assert(os.execute(launcher..'--help >/dev/null 2>&1'))
local ok,_,code=os.execute(launcher..'--invalid >/dev/null 2>&1')
assert(not ok and code==2,'sandbox rejects unknown options before provisioning')
