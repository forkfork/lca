local uv = require("luv")
local serve = require("agent.net.local_http")
local host = "127.0.0.1"
local stalled = uv.new_tcp()
local responses = {}
local function request(port, path, next_path)
	local client = uv.new_tcp()
	assert(client:connect(host, port, function(err)
		assert(not err, err)
		local response = ""
		client:read_start(function(reason, data)
			assert(not reason, reason)
			if data then response = response .. data; return end
			client:close()
			responses[path] = response
			if next_path then request(port, next_path) end
		end)
		client:write("GET " .. path .. " HTTP/1.1\r\n", function()
			client:write("Host: localhost\r\n\r\n")
		end)
	end))
end
local value = serve({
	host = host, port = 0, client_ms = 1000, timeout = 2,
	ready = function(port)
		assert(stalled:connect(host, port, function() request(port, "/bad", "/ok") end))
	end,
}, function(line)
	if line == "GET /ok HTTP/1.1" then return "200 OK", "accepted", "code" end
	return "400 Bad Request", "rejected"
end)
stalled:close()
uv.run()
assert(value == "code")
assert(responses['/bad']:match('^HTTP/1.1 400') and responses['/bad']:match('rejected$'))
assert(responses['/ok']:match('^HTTP/1.1 200') and responses['/ok']:match('accepted$'))
assert(serve({host = host, port = 0, timeout = 0.01, client_ms = 50}, error) == nil)
assert(not uv.run('nowait'))
print('ok - local HTTP handles stalled clients, retries, completion and timeout')
