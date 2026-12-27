-- If the ordinary two-line contexts fit, optional context must not displace
-- an original search hit, even at the end of a multi-file result.
package.path = "./lua/?.lua;" .. package.path
require("luarocks.loader")
local uv = require("luv")
local evidence = require("agent.tools.source_evidence")
local root = assert(uv.fs_mkdtemp("/tmp/lca-grep-XXXXXX"))
local files = {}

local function fixture(name, contents)
	local path = root .. "/" .. name
	local f = assert(io.open(path, "w"))
	f:write(contents)
	f:close()
	files[#files + 1] = path
	return path
end

local function check(hits)
	local raw = {}
	for i, hit in ipairs(hits) do
		raw[i] = string.format("%s:%d:%s", hit.path, hit.line, hit.text)
	end
	local output, count = evidence.enrich_grep(table.concat(raw, "\n"), root)
	assert(count == #hits)
	for _, hit in ipairs(hits) do
		local expected = hit.line .. ": " .. hit.text
		assert(output:find(expected, 1, true), "missing " .. expected:sub(1, 45))
	end
	assert(#output <= 20000)
end

local function exercise()
	local body = ("    label = '" .. string.rep("x", 62) .. "'\n"):rep(40) .. "    return label\n"
	local wide = {}
	for i = 1, 8 do
		local text = "def MATCH_" .. i .. "():"
		local path = fixture(i .. ".py", text .. "\n" .. body)
		wide[i] = { path = path, line = 1, text = text }
	end
	check(wide)

	-- Eleven separated ranges leave room for each hit and its context,
	-- but not for an extra 40-line body before them.
	local first = "def MATCH_first():"
	local lines = {}
	local dense = { { line = 1, text = first } }
	for n = 43, 152 do
		local match = n >= 60 and n % 10 == 0
		local text = (match and "MATCH_" or "OTHER_") .. n .. " = '" .. string.rep("z", 350) .. "'"
		lines[#lines + 1] = text
		if match then dense[#dense + 1] = { line = n, text = text } end
	end
	-- body ends in a newline, so concatenate it directly after the first line.
	local path = fixture("dense.py", first .. "\n" .. body .. table.concat(lines, "\n"))
	for _, hit in ipairs(dense) do hit.path = path end
	check(dense)
end

local ok, message = pcall(exercise)
for _, path in ipairs(files) do assert(uv.fs_unlink(path)) end
assert(uv.fs_rmdir(root))
assert(ok, message)
print("grep preserves later matches")
