local json = require("agent.util.json")
local http = require("agent.net.http_transport")
local oauth = require("agent.codex_oauth")
local base64 = require("agent.util.base64")
assert(base64.encode("\251\255") == "+/8=")
assert(base64.decode_url("-_8") == "\251\255" and not base64.decode_url("!"))

-- Python hashlib/base64 vectors for bytes 0..31 and a nested account claim.
local verifier = "AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8"
local challenge = "6oZqdX5MOLq_qBJ8vppAnT4fk6AP8UiP9zX8-Rev_9A"
local token = "header.eyJodHRwczovL2FwaS5vcGVuYWkuY29tL2F1dGgiOnsib3RoZXIiOjEsImNoYXRncHRfYWNjb3VudF9pZCI6ImFjY3QifX0.signature"
local function run(args, response)
	local url, output, form
	local env = setmetatable({
		arg = args,
		print = function(line)
			if line:match("^https://") then url = line else output = line end
		end,
		os = {
			getenv = function() return nil end, time = function() return 1700000000 end,
			execute = function(cmd) assert(cmd:match("^%(xdg%-open ")) end,
			exit = function() error("unexpected exit") end,
		},
		io = { stderr = { write = function(_, msg) error(msg) end } },
		require = function(name)
			if name == "luv" then return { random = function(n)
				local bytes = {}
				for i = 0, n - 1 do bytes[i + 1] = string.char(i) end
				return table.concat(bytes)
			end } end
			if name == "agent.net.local_http" then return function(_, callback)
				assert(url:find("code_challenge=" .. challenge .. "&", 1, true))
				local state = assert(url:match("&state=(%x+)&"))
				assert(#state == 32)
				assert(callback("GET /auth/callback?state=bad&code=x HTTP/1.1") == "400 Bad Request")
				local status, _, code = callback("GET /auth/callback?state=" .. state .. "&code=a%2Bb HTTP/1.1")
				assert(status == "200 OK")
				return code
			end end
			return require(name)
		end,
	}, { __index = _G })
	local load_module = env.require
	env.require = function(name)
		if name == "agent.auth" then return assert(loadfile("lua/agent/auth.lua", "t", env))() end
		return load_module(name)
	end
	http.request = function(req)
		assert(req.host == "auth.openai.com" and req.path == "/oauth/token" and req.verify ~= false)
		form = req.body
		local body = json.encode(response)
		req.on_body_chunk(body:sub(1, 10))
		req.on_body_chunk(body:sub(11))
		return { status = 200 }
	end
	assert(loadfile("scripts/auth.lua", "t", env))()
	local credentials = json.decode(output)
	assert(credentials.access == token and credentials.accountId == "acct")
	assert(credentials.expires == 1700000060000)
	return credentials.refresh, form
end

local refresh, form = run({ "login" }, { access_token = token, refresh_token = "new", expires_in = 60 })
assert(refresh == "new" and form:find("code=a%2Bb&code_verifier=" .. verifier .. "&", 1, true))
refresh, form = run({ "refresh", "old&token" }, { access_token = token, expires_in = 60 })
assert(refresh == "old&token" and form:find("refresh_token=old%26token", 1, true))
assert(not pcall(oauth.exchange, "code", verifier), "initial login requires a refresh token")
http.request = function(req)
	req.on_body_chunk("sensitive response")
	return { status = 401 }
end
local ok, err = pcall(oauth.refresh, "old")
assert(not ok and err:find("HTTP 401") and not err:find("sensitive"))
print("ok - native OAuth login, PKCE, refresh and error redaction")
