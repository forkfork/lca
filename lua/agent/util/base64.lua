local base64 = {}
local alphabet = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local url = alphabet:sub(1, 62) .. "-_"
local digits = {}
for i = 1, 64 do digits[url:byte(i)] = i - 1 end

function base64.encode(data, url_safe)
	local chars = url_safe and url or alphabet
	local out, bits, count = {}, 0, 0
	for i = 1, #data do
		bits = (bits << 8) | data:byte(i)
		count = count + 8
		while count >= 6 do
			count = count - 6
			local index = ((bits >> count) & 63) + 1
			out[#out + 1] = chars:sub(index, index)
		end
	end
	if count > 0 then
		local index = ((bits << (6 - count)) & 63) + 1
		out[#out + 1] = chars:sub(index, index)
	end
	if not url_safe then out[#out + 1] = string.rep("=", (-#out) % 4) end
	return table.concat(out)
end

-- JWT payloads use unpadded Base64url.
function base64.decode_url(data)
	if #data % 4 == 1 then return nil end
	local out, bits, count = {}, 0, 0
	for i = 1, #data do
		local digit = digits[data:byte(i)]
		if not digit then return nil end
		bits = (bits << 6) | digit
		count = count + 6
		if count >= 8 then
			count = count - 8
			out[#out + 1] = string.char((bits >> count) & 255)
		end
	end
	if bits & ((1 << count) - 1) ~= 0 then return nil end
	return table.concat(out)
end

return base64
