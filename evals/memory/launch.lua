-- Isolated local pilot. No changes to the standard entrypoints or cloud sessions.
local here = assert(arg[0]:match("(.+)/launch.lua$"))
local root = here .. "/../.."
package.path = root .. "/lua/?.lua;" .. root .. "/lua/?/init.lua;" .. package.path
local cmd = arg[1]
if not cmd or cmd:sub(1, 2) == "--" then cmd = "repl" else table.remove(arg, 1) end
if cmd ~= "run" and cmd ~= "repl" then
    error("Use lca-memory [repl] or lca-memory run 'prompt'")
end
local core = require("agent.core")
dofile(here .. "/memory.lua").install(core)
if cmd == "run" and arg[1] and arg[1] ~= "--help" then
    core.set_transcript(require("agent.trace_log").default_path())
end
arg[0] = root .. "/bin/" .. (cmd == "run" and "agent.lua" or "repl.lua")
dofile(arg[0])
