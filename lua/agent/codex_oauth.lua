local json = require("agent.util.json")
local transport = require("agent.net.http_transport")
local uv = require("luv")

local oauth = {}

oauth.client_id = "app_EMoamEEZ73f0CkXaXp7hrann"
oauth.redirect_uri = "http://localhost:1455/auth/callback"
local TOKEN_HOST = "auth.openai.com"
local TOKEN_PATH = "/oauth/token"

local function url_encode(value)
	return tostring(value):gsub("([^A-Za-z0-9%-_%.~])", function(char)
		return string.format("%%%02X", string.byte(char))
	end)
end

function oauth.form_body(values)
	local fields = {}
	for _, pair in ipairs(values) do
		fields[#fields + 1] = url_encode(pair[1]) .. "=" .. url_encode(pair[2])
	end
	return table.concat(fields, "&")
end

local function request_tokens(operation, fields, refresh_token)
	local label = "Codex token " .. operation
	local chunks = {}
	local result, request_err = transport.request({
		host = TOKEN_HOST,
		path = TOKEN_PATH,
		body = oauth.form_body(fields),
		user_agent = "lca-auth/" .. operation,
		headers = {
			{ "Content-Type", "application/x-www-form-urlencoded" },
			{ "Accept", "application/json" },
		},
		limits = { body_tail_bytes = 16384 },
		on_body_chunk = function(chunk)
			chunks[#chunks + 1] = chunk
		end,
	})
	if not result then
		error(label .. " transport failed: " .. tostring(request_err and request_err.detail or request_err))
	end
	local response_body = table.concat(chunks)
	if result.status < 200 or result.status >= 300 then
		error(label .. " failed (HTTP " .. tostring(result.status) .. ")")
	end
	local ok, response = pcall(json.decode, response_body)
	if not ok or type(response) ~= "table" then
		error(label .. " returned invalid JSON")
	end
	if type(response.access_token) ~= "string" or response.access_token == ""
		or type(response.expires_in) ~= "number"
	then
		error(label .. " response is missing access_token or expires_in")
	end
	if type(response.refresh_token) == "string" and response.refresh_token ~= "" then
		refresh_token = response.refresh_token
	end
	if not refresh_token then error(label .. " response is missing refresh_token") end
	return {
		access = response.access_token,
		refresh = refresh_token,
		expires_in = response.expires_in,
	}
end

function oauth.refresh(refresh_token)
	if not refresh_token or refresh_token == "" then
		error("Codex credentials do not contain a refresh token; run lca login")
	end
	return request_tokens("refresh", {
		{ "grant_type", "refresh_token" },
		{ "refresh_token", refresh_token },
		{ "client_id", oauth.client_id },
	}, refresh_token)
end

function oauth.exchange(code, verifier)
	return request_tokens("exchange", {
		{ "grant_type", "authorization_code" },
		{ "client_id", oauth.client_id },
		{ "code", code },
		{ "code_verifier", verifier },
		{ "redirect_uri", oauth.redirect_uri },
	})
end

-- Create a private sibling before writing any secrets, then publish atomically.
function oauth.write_credentials(path, body)
	local fd, tmp = uv.fs_mkstemp(path .. ".XXXXXX")
	if not fd then return nil, tmp end
	local written, err = uv.fs_write(fd, body, 0)
	local closed, close_err = uv.fs_close(fd)
	if written ~= #body or not closed then
		uv.fs_unlink(tmp)
		return nil, err or close_err or "short credentials write"
	end
	local ok, rename_err = uv.fs_rename(tmp, path)
	if not ok then uv.fs_unlink(tmp); return nil, rename_err end
	return true
end

return oauth
