-- Append-only local evidence. Action boundaries are fsynced; hot-path chunks are not.
local uv = require('luv')
local json = require('agent.util.json')
local M = {}
local CHECKPOINTS = {log_open=true, log_close=true, turn_start=true, turn_end=true,
	model_request=true, model_response=true, model_error=true, tool_batch=true, tool_batch_end=true}
local READ_ONLY = {read=true, grep=true, find=true, ls=true, glob=true, job_status=true, job_list=true}
local function parent(path) return path:match('^(.*)/[^/]+$') or '.' end
local function check(value, err) assert(value, err); return value end
local function sync_dir(path)
	local fd = check(uv.fs_open(path, 'r', 0))
	local ok, err = uv.fs_fsync(fd)
	local closed, close_err = uv.fs_close(fd)
	check(ok, err); check(closed, close_err)
end
local function mkdirs(path)
	if uv.fs_stat(path) then return end
	local up = parent(path)
	if up ~= path then mkdirs(up) end
	local ok, err, code = uv.fs_mkdir(path, tonumber('700', 8))
	if not ok and code ~= 'EEXIST' then error(err) end
	if ok then sync_dir(up) end
end
local function id()
	return (check(uv.random(16)):gsub('.', function(c) return string.format('%02x', c:byte()) end))
end
local function write(fd, text)
	local offset = 1
	while offset <= #text do
		local n = check(uv.fs_write(fd, text:sub(offset), -1))
		assert(n > 0, 'zero-byte trace write')
		offset = offset + n
	end
end
local function open_append(path)
	local fd = check(uv.fs_open(path, 'a+', tonumber('600', 8)))
	local ok, err = pcall(function()
		local stat = check(uv.fs_fstat(fd))
		if stat.type == 'file' then check(uv.fs_fchmod(fd, tonumber('600', 8))) end
		local tail = false
		if stat.type == 'file' and stat.size > 0 then
			tail = check(uv.fs_read(fd, 1, stat.size - 1)) ~= '\n'
			if tail then write(fd, '\n') end -- preserve torn bytes, never truncate evidence
		end
		return tail
	end)
	if not ok then uv.fs_close(fd); error(err, 0) end
	return fd, err
end
function M.open(path)
	local text_fd = open_append(path)
	local ok, data_fd, tail = pcall(open_append, path .. '.jsonl')
	if not ok then uv.fs_close(text_fd); error(data_fd, 0) end
	local writer = {id=id(), path=path, recovered_tail=tail, text_fd=text_fd, data_fd=data_fd}
	function writer:text(text) write(self.text_fd, text) end
	function writer:event(record)
		record.version, record.trace_id = 2, self.id
		write(self.data_fd, json.encode(record) .. '\n')
		local tool = record.event == 'tool_event' and record.data.event
		local mutation_finished = tool and tool.result ~= nil and not READ_ONLY[tool.name]
		if CHECKPOINTS[record.event] or mutation_finished then check(uv.fs_fsync(self.data_fd)) end
	end
	function writer:close()
		local first_error
		for _, key in ipairs({'text_fd', 'data_fd'}) do
			local fd = self[key]; self[key] = nil
			if fd then
				local synced, sync_err = uv.fs_fsync(fd)
				local closed, close_err = uv.fs_close(fd)
				first_error = first_error or (not synced and sync_err) or (not closed and close_err)
			end
		end
		if first_error then error(first_error, 0) end
	end
	local synced, sync_err = pcall(sync_dir, parent(path))
	if not synced then pcall(writer.close, writer); error(sync_err, 0) end
	return writer
end
function M.default_path()
	local state = os.getenv('XDG_STATE_HOME')
	if not state or state:sub(1,1) ~= '/' then state = require('agent.config').home() .. '/.local/state' end
	local directory = state .. '/lca/logs'
	mkdirs(directory)
	return directory .. '/lca-' .. os.date('%Y%m%d-%H%M%S') .. '-' .. uv.getpid() .. '-' .. id():sub(1,8) .. '.log'
end
function M.publish_latest(path)
	-- A durable pointer beside the log; compatibility pointer is best effort only.
	local directory = parent(path)
	local tmp = directory .. '/.latest-' .. id()
	local fd = check(uv.fs_open(tmp, 'wx', tonumber('600',8)))
	local ok, err = pcall(function() write(fd, path .. '\n'); check(uv.fs_fsync(fd)) end)
	local closed, close_err = uv.fs_close(fd)
	if not ok or not closed then uv.fs_unlink(tmp); error(err or close_err,0) end
	check(uv.fs_rename(tmp, directory .. '/latest')); sync_dir(directory)
	local legacy = '/tmp/lca.log'
	local st = uv.fs_lstat(legacy)
	if not st or st.type == 'link' then
		if st then uv.fs_unlink(legacy) end
		uv.fs_symlink(path, legacy)
	end
end
return M
