#!/usr/bin/env lua

local script_dir = arg[0]:match("^(.*)/[^/]+$") or "."
local project_dir = script_dir .. "/.."
package.path = project_dir .. "/lua/?.lua;" .. project_dir .. "/lua/?/init.lua;" .. project_dir .. "/lua/?/?.lua;" .. package.path
pcall(require, "luarocks.loader")

local uv = require("luv")
local transport = require("agent.net.websocket_transport")

-- The kernel accepts the TCP connection, but the peer never answers TLS.
for _, kind in ipairs({ "cancelled", "timeout" }) do
	local listener, peer = uv.new_tcp(), uv.new_tcp()
	assert(listener:bind("127.0.0.1", 0))
	local port = listener:getsockname().port
	local closed = false
	assert(listener:listen(1, function(err)
		assert(not err, err)
		assert(listener:accept(peer))
		assert(peer:read_start(function(reason, data)
			if not data then closed = true; peer:read_stop() end
		end))
	end))
	local waited = false
	local conn, failure = transport.connect({
		host = "127.0.0.1", port = port,
		deadlines = { connect = 1, tls = kind == "timeout" and 0.08 or 1 },
		on_wait = function(phase) waited = waited or phase == "tls" end,
		cancelled = function() return kind == "cancelled" and waited end,
	})
	local limit = uv.new_timer()
	limit:start(1000, 0, function() limit:stop() end)
	while not closed and limit:is_active() do uv.run("once") end
	limit:close()
	listener:close()
	peer:close()
	assert(not conn and failure.phase == "tls" and failure.kind == kind, failure.kind)
	assert(waited and closed, "TLS setup must yield and close the socket")
	print("ok - websocket TLS setup: " .. kind)
end
