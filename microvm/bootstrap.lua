-- Lifecycle readiness only. LCA starts later from AWS's shell, with fresh TLS
-- state and credentials. No model, RPC, workspace or execution service here.
local serve = require("agent.net.local_http")
serve({
    host = "0.0.0.0", port = 9000, client_ms = 5000,
    ready = function()
        print("LCA environment ready; waiting for AWS shell ingress")
        io.stdout:flush()
    end,
}, function(request)
    local method, path = request:match("^(%S+) (%S+)")
    local ready = method == "POST" and
        path == "/aws/lambda-microvms/runtime/v1/ready"
    local resumed = method == "POST" and path == "/aws/lambda-microvms/runtime/v1/resume"
    if resumed then
        local root='/tmp/lca-handoff'
        if require('luv').fs_stat(root) then
            require('agent.background').atomic(root..'/resumed.json',{time=os.time()})
        end
    end
    return (ready or resumed) and "200 OK" or "404 Not Found"
end)
