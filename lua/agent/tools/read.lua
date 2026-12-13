local fs = require("agent.util.fs")
local path = require("agent.util.path")

local read = {}

local DEFAULT_LIMIT = 160
local MAX_LIMIT = 300
local MAX_BYTES = 12000

local function split_lines(text)
	local lines = {}
	text = text:gsub("\r\n", "\n"):gsub("\r", "\n")
	for line in (text .. "\n"):gmatch("(.-)\n") do
		lines[#lines + 1] = line
	end
	return lines
end

read.split_lines = split_lines

function read.execute(args, context)
	if not args.path or args.path == "" then
		return {
			is_error = true,
			content = "path is required",
			summary = "missing path",
		}
	end

	local target = path.resolve(args.path, context.cwd)
	local ok, content = pcall(fs.read_file, target)
	if not ok then
		local msg = tostring(content)
		msg = msg:gsub("^.-:%d+:%s*", "")
		return {
			is_error = true,
			content = msg,
			summary = "failed",
		}
	end
	if not content then
		return {
			is_error = true,
			content = "could not read: " .. target,
			summary = "failed",
		}
	end

	local lines = split_lines(content)
	local offset = math.floor(math.max(1, tonumber(args.offset) or 1))
	local requested_limit = math.floor(math.max(1, tonumber(args.limit) or DEFAULT_LIMIT))
	local limit = math.floor(math.min(MAX_LIMIT, requested_limit))
	local last = math.min(#lines, offset + limit - 1)
	local output = {}
	local bytes = 0
	local limit_capped = requested_limit > MAX_LIMIT
	local byte_capped = false
	if offset > #lines then
		last = offset - 1
	end
	for index = offset, last do
		local line = string.format("%d: %s", index, lines[index])
		if #output > 0 and bytes + #line + 1 > MAX_BYTES then
			last = index - 1
			byte_capped = true
			break
		end
		output[#output + 1] = line
		bytes = bytes + #line + 1
	end

	local suffixes = {}
	if last < #lines then
		suffixes[#suffixes + 1] = "[truncated: showing lines " .. offset .. "-" .. last .. " of " .. #lines .. "]"
	end
	if limit_capped then
		suffixes[#suffixes + 1] = "[read capped: requested " .. requested_limit .. " lines, max " .. MAX_LIMIT .. "]"
	end
	if byte_capped then
		suffixes[#suffixes + 1] = "[read capped: output reached " .. MAX_BYTES .. " bytes; use smaller offset/limit chunks]"
	end
	local suffix = #suffixes > 0 and ("\n" .. table.concat(suffixes, "\n")) or ""
	local shown_lines = math.max(0, last - offset + 1)
	local capped = limit_capped or byte_capped

	return {
		is_error = false,
		content = table.concat(output, "\n") .. suffix,
		summary = tostring(shown_lines) .. " lines" .. (capped and ", capped" or ""),
	}
end

return read
