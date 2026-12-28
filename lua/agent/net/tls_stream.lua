local new_tls = require("agent.tls")
local uv = require("luv")

-- Protocol adapters provide fail(kind, detail, phase) and own the stream
-- from before open() until close(), including partially completed setup.
local Stream = {}
Stream.__index = Stream

local function now()
	return uv.hrtime() / 1e9
end
Stream.now = now

local function close_handle(handle)
	if handle and not handle:is_closing() then
		handle:close()
	end
end

function Stream:is_cancelled()
	return self.cancel_fn and self.cancel_fn() or false
end

-- Keep callbacks limited to recording completion. Only this loop drives
-- the UI or raises errors, even when a cancelled request completes late.
function Stream:await(deadline, phase, ready)
	self.timer = self.timer or uv.new_timer()
	local wake = true
	while true do
		if self:is_cancelled() then self:fail("cancelled", phase, phase) end
		local remaining = math.ceil((deadline - now()) * 1000)
		if remaining <= 0 then self:fail("timeout", phase, phase) end
		if ready() then break end
		if wake then
			wake = false
			local delay = (self.on_wait or self.cancel_fn) and math.min(20, remaining) or remaining
			uv.update_time()
			self.timer:start(delay, 0, function() wake = true end)
		end
		uv.run("once")
		if wake and self.on_wait then pcall(self.on_wait, phase) end
	end
	self.timer:stop()
end

function Stream:ca_params()
	local cafile = self.cafile
	local capath = self.capath
	if cafile or capath then
		return cafile, capath
	end

	local candidates = {
		"/etc/ssl/certs/ca-certificates.crt",
		"/etc/pki/tls/certs/ca-bundle.crt",
		"/etc/ssl/cert.pem",
	}
	for _, path in ipairs(candidates) do
		local file = io.open(path, "r")
		if file then
			file:close()
			return path, nil
		end
	end
	return nil, "/etc/ssl/certs"
end

function Stream:open()
	if self:is_cancelled() then
		self:fail("cancelled", "connect", "connect")
	end
	self:connect()
	self:handshake()
	return self
end

function Stream:connect()
	local t0 = now()
	local deadline = t0 + self.deadlines.connect
	self.wait_phase, self.wait_mode = "connect", "dns"
	local addresses, lookup_error
	local resolver, err = uv.getaddrinfo(self.host, nil, { socktype = "stream" }, function(reason, results)
		-- luv invalidates completed requests before await checks cancellation.
		self.resolver = nil
		lookup_error, addresses = reason, results
	end)
	if not resolver then self:fail("connect", err, "connect") end
	self.resolver = resolver
	self:await(deadline, "connect", function() return addresses or lookup_error end)
	if lookup_error then self:fail("connect", lookup_error, "connect") end

	self.wait_mode = "tcp"
	local last_error = "no TCP addresses"
	for _, address in ipairs(addresses) do
		local tcp, create_err = uv.new_tcp()
		if not tcp then self:fail("socket", create_err, "connect") end
		self.tcp = tcp
		local done, failed
		local request, start_err = tcp:connect(address.addr, self.port, function(reason)
			done, failed = true, reason
		end)
		if request then self:await(deadline, "connect", function() return done end) end
		if request and not failed then
			self.timings.connect = now() - t0
			return
		end
		last_error = failed or start_err
		tcp:close()
		self.tcp = nil
	end
	self:fail("connect", last_error, "connect")
end

-- Drain after every TLS step, including reads (handshake/key updates).
-- Await each write and stop reading after one chunk to bound buffering.
function Stream:drive(operation, deadline, phase, ...)
	while true do
		if self:is_cancelled() then self:fail("cancelled", phase, phase) end
		if now() >= deadline then self:fail("timeout", phase, phase) end
		local result, err = operation(self.tls, ...)
		if not result and err ~= "wantread" and err ~= "wantwrite" then
			self.clean_shutdown = false
			return nil, err
		end
		local output = self.tls:drain()
		if output then
			self.wait_phase, self.wait_mode = phase, "write"
			local done, failed
			local req, reason = self.tcp:write(output, function(e) done, failed = true, e end)
			if not req then return nil, reason end
			self:await(deadline, phase, function() return done end)
			if failed then return nil, failed end
		end
		if result then return result end
		if err == "wantread" then
			self.wait_phase, self.wait_mode = phase, "read"
			local tcp = self.tcp
			local done, failed, input
			local started, reason = tcp:read_start(function(e, bytes)
				tcp:read_stop()
				done, failed, input = true, e, bytes
			end)
			if not started then return nil, reason end
			self:await(deadline, phase, function() return done end)
			if not input then return nil, failed or "unexpected EOF without TLS close_notify" end
			local ok, feed_err = self.tls:feed(input)
			if not ok then return nil, feed_err end
		elseif not output then
			return nil, "TLS write made no progress"
		end
	end
end

function Stream:write_all(data, deadline, phase)
	local index = 1
	while index <= #data do
		local sent, err = self:drive(self.tls.send, deadline, phase, data, index)
		if not sent then self:fail("write", err, phase) end
		index = index + sent
	end
end

function Stream:receive(n, deadline, phase)
	return self:drive(self.tls.receive, deadline, phase, n)
end

function Stream:handshake()
	local t0 = now()
	local cafile, capath = self:ca_params()
	local tls, err = new_tls(self.host, self.verify, cafile, capath)
	if not tls then self:fail("tls_wrap", err, "tls") end
	self.tls = tls
	local ok, reason = self:drive(tls.handshake, t0 + self.deadlines.tls, "tls")
	if not ok then self:fail("tls_handshake", reason, "tls") end
	self.clean_shutdown = true
	self.timings.tls = now() - t0
end

function Stream:close()
	if self.timer then
		pcall(function() self.timer:stop() end)
		close_handle(self.timer)
		self.timer = nil
	end
	if self.tls then
		if self.clean_shutdown then
			local alert = self.tls:shutdown()
			if alert then self.tcp:try_write(alert) end
		end
		self.tls:close()
		self.tls = nil
	end
	if self.resolver then
		self.resolver:cancel()
		self.resolver = nil
	end
	close_handle(self.tcp)
	self.tcp = nil
end

return Stream
