local serve = require("agent.net.local_http")
local oauth = require("agent.codex_oauth")
local crypto = require("agent.crypto")
local base64 = require("agent.util.base64")
local json = require("agent.util.json")
local uv = require("luv")
local auth = {}

local AUTHORIZE_URL = "https://auth.openai.com/oauth/authorize"
local SCOPE = "openid profile email offline_access"
local JWT_CLAIM_PATH = "https://api.openai.com/auth"
local CALLBACK_HOST = os.getenv("PI_OAUTH_CALLBACK_HOST") or "127.0.0.1"
local CALLBACK_TIMEOUT_SECONDS = tonumber(os.getenv("PI_OAUTH_CALLBACK_TIMEOUT_SECONDS") or "120")

local function shell_quote(value)
	return "'" .. tostring(value):gsub("'", "'\\''") .. "'"
end

local function trim(value)
	return (value:gsub("^%s+", ""):gsub("%s+$", ""))
end

local function html_response(title, message)
	return "<!doctype html><html><head><meta charset=\"utf-8\"><title>"
		.. title
		.. "</title></head><body><h1>"
		.. title
		.. "</h1><p>"
		.. message
		.. "</p></body></html>"
end

local function parse_query(raw)
	local params = {}
	for key, value in raw:gmatch("([^&=?]+)=([^&]*)") do
		value = value:gsub("+", " "):gsub("%%(%x%x)", function(hex)
			return string.char(tonumber(hex, 16))
		end)
		params[key] = value
	end
	return params
end

local function wait_for_callback(expected_state)
	local code = serve({
		host = CALLBACK_HOST, port = 1455, client_ms = 2000, timeout = CALLBACK_TIMEOUT_SECONDS,
		ready = function()
			print("Waiting for callback on http://" .. CALLBACK_HOST .. ":1455/auth/callback")
			print("If the browser callback cannot connect, paste the final redirect URL/code after the callback wait expires.")
			io.stdout:flush()
		end,
	}, function(request)
		local path = request:match("^GET%s+([^%s]+)")
		local route, raw_query = (path or ""):match("^([^?]*)%??(.*)$")
		local params = parse_query(raw_query or "")
		if route ~= "/auth/callback" then
			return "404 Not Found", html_response("Authentication failed", "Callback route not found.")
		elseif params.state ~= expected_state then
			return "400 Bad Request", html_response("Authentication failed", "State mismatch.")
		elseif not params.code or params.code == "" then
			return "400 Bad Request", html_response("Authentication failed", "Missing authorization code.")
		end
		return "200 OK", html_response("Authentication successful", "OpenAI authentication completed. You can close this window."), params.code
	end)
	if code then return code end
	io.write("Paste the authorization code or full redirect URL: ")
	local input = trim(io.read("*l") or "")
	if input == "" then error("missing authorization code") end
	return input:match("[?&]code=([^&#]+)") or input:match("^([^#]+)#" .. expected_state .. "$") or input
end

local function account_id_from_access_token(access_token)
	local payload_part = access_token:match("^[^.]+%.([^.]+)%.[^.]+$")
	if not payload_part then
		error("access token is not a JWT")
	end
	local ok, payload = pcall(json.decode, base64.decode_url(payload_part))
	if not ok or type(payload) ~= "table" then error("invalid access token payload") end
	local claim = payload[JWT_CLAIM_PATH]
	local account_id = type(claim) == "table" and claim.chatgpt_account_id or payload.chatgpt_account_id
	if type(account_id) ~= "string" or account_id == "" then
		error("failed to extract accountId from token")
	end
	return account_id
end

local function credentials(tokens)
	return {
		access = tokens.access, refresh = tokens.refresh,
		expires = math.floor((os.time() + tokens.expires_in) * 1000),
		accountId = account_id_from_access_token(tokens.access),
	}
end

function auth.refresh(token)
	return credentials(oauth.refresh(token))
end

function auth.login(originator)
	local verifier = base64.encode(assert(uv.random(32)), true)
	local challenge = base64.encode(crypto.sha256(verifier), true)
	local state = (assert(uv.random(16)):gsub(".", function(c) return string.format("%02x", c:byte()) end))
	local url = AUTHORIZE_URL
		.. "?"
		.. oauth.form_body({
			{ "response_type", "code" },
			{ "client_id", oauth.client_id },
			{ "redirect_uri", oauth.redirect_uri },
			{ "scope", SCOPE },
			{ "code_challenge", challenge },
			{ "code_challenge_method", "S256" },
			{ "state", state },
			{ "id_token_add_organizations", "true" },
			{ "codex_cli_simplified_flow", "true" },
			{ "originator", originator or "lca" },
		})

	print("Open this URL:")
	print(url)
	os.execute("(xdg-open " .. shell_quote(url) .. " >/dev/null 2>&1 &) || true")
	local code = wait_for_callback(state)
	return credentials(oauth.exchange(code, verifier))
end

return auth
