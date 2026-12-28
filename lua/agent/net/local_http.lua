-- Small, header-only HTTP listener for OAuth redirects and lifecycle hooks.
local uv = require("luv")

local function serve(options, handle)
	local server = uv.new_tcp()
	local clients = {}
	local count = 0
	local deadline, result, failure, stopped
	local function drop(client)
		local timer = clients[client]
		if not timer then return end
		clients[client] = nil
		count = count - 1
		timer:close()
		client:close()
	end
	local function stop(err)
		if stopped then return end
		stopped, failure = true, err
		server:close()
		if deadline then deadline:close() end
		for client in pairs(clients) do drop(client) end
	end
	local function accept(err)
		if err then return stop(err) end
		local client = uv.new_tcp()
		if not server:accept(client) or count >= 16 or result then return client:close() end
		local timer = uv.new_timer()
		clients[client] = timer
		count = count + 1
		local request = ""
		local function finish()
			drop(client)
			if result then stop() end
		end
		timer:start(options.client_ms, 0, function() drop(client) end)
		local started = client:read_start(function(reason, data)
			if reason or not data then return drop(client) end
			request = request .. data
			if #request > 16384 then return drop(client) end
			if not request:find("\r?\n\r?\n") then return end
			client:read_stop()
			if result then return drop(client) end
			local ok, status, body, value = pcall(handle, request:match("^[^\r\n]*"))
			if not ok then return stop(status) end
			if value then
				result = value
				timer:start(options.client_ms, 0, finish)
			end
			body = body or ""
			local response = "HTTP/1.1 " .. status .. "\r\nContent-Type: text/html; charset=utf-8\r\nContent-Length: "
				.. #body .. "\r\nConnection: close\r\n\r\n" .. body
			local done = value and finish or function() drop(client) end
			if not client:write(response, done) then done() end
		end)
		if not started then drop(client) end
	end
	local bound, err = server:bind(options.host, options.port)
	if bound then bound, err = server:listen(32, accept) end
	if not bound then server:close(); error(err) end
	if options.timeout then
		deadline = uv.new_timer()
		deadline:start(math.max(0, math.floor(options.timeout * 1000)), 0, function() stop() end)
	end
	if options.ready then options.ready(server:getsockname().port) end
	while not stopped do uv.run("once") end
	if failure then error(failure) end
	return result
end

return serve
