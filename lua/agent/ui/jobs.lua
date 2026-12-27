-- Presentation follows the process lifetime, independently of tool calls.
local jobs = require("agent.jobs")
local width = require("agent.ui.width")
local uv = require("luv")
local panel = {}

function panel.outcome(job)
	if job.supervisor_lost then return "error", "lost supervisor" end
	if job.status == "starting" or job.status == "running" then return "running", "running" end
	if job.status == "stopped" then return "cancelled", "stopped" end
	if job.status == "timed_out" then return "error", "timed out" end
	if job.exit_code == 0 and job.status == "exited" then return "ok", "done" end
	if job.exit_code then return "error", "exit " .. tostring(math.tointeger(job.exit_code)) end
	return "error", job.status == "failed_to_start" and "start failed" or "lost"
end

local function size(path)
	local stat = path and uv.fs_stat(path)
	return stat and stat.size or 0
end

-- Keep the run tool active until it actually returns. A handoff keeps
-- this same row and start time, then switches to polling durable state.
function panel.progress(rows, tool, progress)
	local key = progress.job_id or ("run:" .. tool.id)
	tool.job_id = key
	local row = rows[key] or {
		id = progress.job_id or "run", command = tool.command or tool.args,
		start = tool.started_at, tool = tool, foreground = true,
		state = "running", label = "running",
	}
	row.bytes = tool.output_bytes
	row.timeout = progress.timeout or tool.timeout
	rows[key] = row
end

function panel.finish(rows, tool, now)
	local row = rows[tool.job_id]
	if not row or not row.foreground then return end
	row.finish = now
	row.state = tool.status
	if tool.status == "cancelled" or tool.result == "cancelled" then
		row.state, row.label = "cancelled", "cancelled"
	elseif tool.status == "error" then
		row.label = tool.result:match("^exit %d+") or (tool.result:find("timed out") and "timed out" or "failed")
	else
		row.label = "done"
	end
	tool.tail = nil
end

function panel.observe(rows, job, now, tool)
	local row = rows[job.id]
	local state, label = panel.outcome(job)
	if not row then
		local age = math.max(0, os.time() - (jobs.parse_iso(job.started_at) or os.time()))
		row = { id = job.id, command = job.command or "", start = tool and tool.started_at or now - age, tool = tool }
		rows[job.id] = row
	end
	row.foreground = nil
	row.state, row.label = state, label
	row.bytes = size(job.stdout) + size(job.stderr)
	row.timeout = job.timeout
	if state ~= "running" and not row.finish then
		row.finish = now
		local started, finished = jobs.parse_iso(job.started_at), jobs.parse_iso(job.finished_at)
		if started and finished and not row.tool then row.start = now - math.max(0, finished - started) end
	end
	if row.tool then
		row.tool.status = state
		row.tool.result = row.id .. " · " .. label
		row.tool.result_detail = row.tool.result
		row.tool.job_id = row.id
	end
	return state
end

function panel.advance(rows, cwd, now)
	local visible = {}
	for id, row in pairs(rows) do
		if cwd and not row.foreground and not row.finish and now >= (row.next_poll or 0) then
			row.next_poll = now + 0.5
			local job = jobs.status(cwd, id)
			if job then panel.observe(rows, job, now)
			else rows[id] = nil end
		end
		if row.finish and now - row.finish >= (row.state == "error" and 15 or 7) then
			rows[id] = nil
		end
		if rows[id] then visible[#visible + 1] = row end
	end
	table.sort(visible, function(a, b)
		if (not a.finish) ~= (not b.finish) then return not a.finish end
		if a.finish and a.finish ~= b.finish then return a.finish > b.finish end
		return a.start < b.start or (a.start == b.start and a.id < b.id)
	end)
	return visible
end

local spin = { "⠋", "⠙", "⠹", "⠸", "⠼", "⠴", "⠦", "⠧", "⠇", "⠏" }
local icons = { ok = "✓", cancelled = "■", error = "×" }
local colors = { running = {105,222,222}, ok = {122,218,168}, cancelled = {226,175,104}, error = {255,122,143} }

local function bytes(n)
	if n >= 1048576 then return string.format("%.1f MB", n / 1048576) end
	if n >= 1024 then return string.format("%.1f KB", n / 1024) end
	return tostring(n) .. " B"
end

function panel.draw(screen, first, count, rows, now, rgb, duration, clean)
	if count == 0 then return end
	local w = screen.width
	local id_width, time_width, label_width, byte_width = 0, 0, 7, 0
	local lines = {}
	for index = 1, count do
		local row = rows[index]
		local elapsed = (row.finish or now) - row.start
		local timing = duration(elapsed)
		if not row.finish and row.timeout and w >= 80 then
			local limit = row.timeout % 3600000 == 0 and jobs.short_age(row.timeout / 1000)
				or duration(row.timeout / 1000):gsub("m 0s$", "m")
			timing = timing .. " / " .. limit
		end
		local volume = w >= 64 and row.bytes > 0 and bytes(row.bytes) or ""
		lines[index] = { timing = timing, volume = volume }
		id_width = math.max(id_width, width.string(row.id))
		time_width = math.max(time_width, width.string(timing))
		label_width = math.max(label_width, width.string(row.label))
		byte_width = math.max(byte_width, width.string(volume))
	end
	local extra = #rows - count
	local overflow = extra > 0 and ("  +" .. extra) or ""
	local right = w - #overflow
	local label = right - time_width - label_width - 2
	local command = 5 + id_width + 2
	local room = label - command - 2 - (byte_width > 0 and byte_width + 3 or 0)
	local quiet = rgb(135, 154, 170)
	for index = 1, count do
		local row, y = rows[index], first + index - 1
		local c = colors[row.state]
		local accent = rgb(c[1], c[2], c[3], { "bold" })
		local icon = icons[row.state] or spin[math.floor(now * 9) % #spin + 1]
		local text = clean(row.command, 300):gsub("%s+", " ")
		if width.string(text) > room then text = width.truncate(text, math.max(0, room - 1)) .. "…" end
		local volume, timing = lines[index].volume, lines[index].timing
		screen:write(y, 2, icon, accent)
		screen:write(y, 5, row.id, quiet, math.max(0, label - 6))
		if room > 0 then screen:write(y, command, text, rgb(214, 222, 232), room) end
		if volume ~= "" then screen:write(y, label - #volume - 3, volume, quiet) end
		screen:write(y, label, row.label, accent)
		screen:write(y, right - #timing, timing, quiet)
		if index == count then screen:write(y, right, overflow, quiet) end
	end
end

return panel
