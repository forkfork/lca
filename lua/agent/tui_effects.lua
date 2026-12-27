local effects = {}
local squall = require("agent.effects.squall")
local NAMES = { "drift", "mycelium", "cytoplasm", "ink", "duet", "contours", "squall", "kaomoji", "nightfall" }
local NATIVE = { drift = true, contours = true }
local KNOWN = {}
for _, name in ipairs(NAMES) do KNOWN[name] = true end

local function clamp(value, low, high)
	return math.max(low, math.min(high, value))
end

local function rgb(r, g, b, attrs)
	return { fg = { r, g, b }, attrs = attrs or {} }
end

local function hash(value)
	value = tostring(value or "")
	local result = 23
	for index = 1, #value do result = (result * 37 + value:byte(index)) % 104729 end
	return result
end

local function actor_style(scene, actor, quiet)
	if actor and actor.failed or scene.failed then return rgb(226, 69, 106, quiet and { "dim" } or { "bold" }) end
	if actor and actor.resolved or scene.proof and scene.proof > 0 then return rgb(76, 211, 162, quiet and { "dim" } or { "bold" }) end
	if scene.listening then return rgb(52, 137, 145, { "dim" }) end
	return rgb(112, 102, 190, quiet and { "dim" } or {})
end

local function plot_line(buffer, x1, y1, x2, y2, glyph, style, phase)
	local dx, dy = x2 - x1, y2 - y1
	local steps = math.max(1, math.abs(dx), math.abs(dy) * 3)
	for step = 0, steps do
		local fraction = step / steps
		local x = clamp(math.floor(x1 + dx * fraction + 0.5), 1, buffer.width)
		local y = clamp(math.floor(y1 + dy * fraction + 0.5), 1, buffer.height)
		if not phase or (step + phase) % 3 ~= 0 then buffer:set(y, x, glyph, style) end
	end
end

local function render_mycelium(buffer, context)
	local scene, time = context.scene, context.time
	local actors = scene.vortices or {}
	local root_x = math.floor(buffer.width * (0.46 + math.sin(time * 0.31) * 0.035))
	local root_y = clamp(math.floor((buffer.height + 1) / 2 + 0.5), 1, buffer.height)
	local quiet = actor_style(scene, nil, true)

	-- A persistent, breathing root system remains visible while listening.
	for branch = 1, math.max(5, math.floor(buffer.width / 24)) do
		local seed = hash("root-" .. branch)
		local reach = 8 + seed % math.max(9, math.floor(buffer.width / 5))
		local direction = branch % 2 == 0 and 1 or -1
		local tip_x = clamp(root_x + direction * reach, 1, buffer.width)
		local tip_y = clamp(root_y + (seed % buffer.height) - math.floor(buffer.height / 2), 1, buffer.height)
		plot_line(buffer, root_x, root_y, tip_x, tip_y, "·", quiet, branch + math.floor(time * 2))
		if (branch + math.floor(time * 3)) % 3 == 0 then buffer:set(tip_y, tip_x, "⠂", quiet) end
	end

	for index, actor in ipairs(actors) do
		local ax = clamp(math.floor(actor.x or (hash(actor.id) % buffer.width + 1)), 1, buffer.width)
		local ay = clamp(math.floor(actor.y or (hash(actor.id .. "y") % buffer.height + 1)), 1, buffer.height)
		local bend_x = math.floor((root_x + ax) / 2)
		local bend_y = clamp(root_y + ((hash(actor.id) % 3) - 1), 1, buffer.height)
		local style = actor_style(scene, actor, true)
		plot_line(buffer, root_x, root_y, bend_x, bend_y, actor.failed and "╳" or "╌", style, index)
		plot_line(buffer, bend_x, bend_y, ax, ay, actor.failed and "╱" or "·", style, index + 1)
		local travel = (time * (actor.resolved and 7 or 4) + hash(actor.id) * 0.01) % 1
		local px = math.floor(root_x + (ax - root_x) * travel + 0.5)
		local py = math.floor(root_y + (ay - root_y) * travel + 0.5)
		buffer:set(clamp(py, 1, buffer.height), clamp(px, 1, buffer.width), actor.failed and "×" or actor.resolved and "◆" or "◇", actor_style(scene, actor, false))
		buffer:set(ay, ax, actor.failed and "╳" or actor.resolved and "✦" or "◉", actor_style(scene, actor, false))
	end

	buffer:set(root_y, root_x, scene.failed and "╳" or scene.proof and scene.proof > 0 and "✦" or "◆", actor_style(scene, nil, false))
end

local function render_cytoplasm(buffer, context)
	local scene, time = context.scene, context.time
	local actors = scene.vortices or {}
	local centres = {}
	for _, actor in ipairs(actors) do
		centres[#centres + 1] = {
			x = clamp(actor.x or buffer.width * 0.5, 1, buffer.width),
			y = clamp(actor.y or (buffer.height + 1) / 2, 1, buffer.height),
			r = actor.radius and clamp(actor.radius, 5, 11) or 7,
			actor = actor,
		}
	end
	if #centres == 0 then
		centres[1] = {
			x = buffer.width * (0.5 + math.sin(time * 0.37) * 0.18),
			y = (buffer.height + 1) / 2 + math.sin(time * 0.71) * 0.55,
			r = scene.listening and 8 or 11,
			actor = {},
		}
	end

	local glyphs = { "·", "⠁", "⠂", "⠄", "⡀", "⠐" }
	for y = 1, buffer.height do
		for x = 1, buffer.width do
			local field, nearest = 0, centres[1]
			local nearest_distance = math.huge
			for _, centre in ipairs(centres) do
				local dx, dy = x - centre.x, (y - centre.y) * 3.2
				local distance2 = dx * dx + dy * dy
				field = field + centre.r * centre.r / (distance2 + centre.r * centre.r)
				if distance2 < nearest_distance then nearest, nearest_distance = centre, distance2 end
			end
			local membrane = field + math.sin(x * 0.17 + y * 1.9 - time * 1.4) * 0.045
			if membrane > 0.42 and membrane < 0.73 then
				local glyph = membrane > 0.58 and "⠤" or glyphs[(x + y * 3 + math.floor(time * 5)) % #glyphs + 1]
				buffer:set(y, x, glyph, actor_style(scene, nearest.actor, membrane < 0.58))
			end
		end
	end
	for _, centre in ipairs(centres) do
		local x, y = clamp(math.floor(centre.x + 0.5), 1, buffer.width), clamp(math.floor(centre.y + 0.5), 1, buffer.height)
		local actor = centre.actor
		buffer:set(y, x, actor.failed and "×" or actor.resolved and "◆" or "●", actor_style(scene, actor, false))
	end
end

local function render_ink(buffer, context)
	local scene, time = context.scene, context.time
	local actors = scene.vortices or {}
	local density = scene.listening and 7 or 11
	for ribbon = 1, density do
		local seed = hash("ink-" .. ribbon)
		local direction = ribbon % 3 == 0 and -1 or 1
		local speed = scene.failed and 16 or scene.listening and 4.5 or 9
		local head = (seed + direction * time * speed) % (buffer.width + 28) - 14
		for tail = 0, 18 do
			local x = math.floor(head - direction * tail + 0.5)
			if x >= 1 and x <= buffer.width and (tail + ribbon) % 3 ~= 1 then
				local wave = math.sin(x * 0.09 + seed * 0.013 - time * 1.7) + math.sin(x * 0.027 + ribbon)
				local y = clamp(math.floor((buffer.height + 1) / 2 + wave * buffer.height * 0.22 + 0.5), 1, buffer.height)
				local glyph = tail < 3 and "⠿" or tail < 9 and "⠤" or ({ "⠁", "⠂", "·" })[tail % 3 + 1]
				buffer:set(y, x, glyph, actor_style(scene, nil, tail > 5))
			end
		end
	end
	for _, actor in ipairs(actors) do
		local ax = clamp(math.floor(actor.x or buffer.width / 2), 1, buffer.width)
		local ay = clamp(math.floor(actor.y or buffer.height / 2), 1, buffer.height)
		for drop = 1, 6 do
			local distance = drop + math.floor((time * 5 + hash(actor.id)) % 5)
			local x = clamp(ax - distance, 1, buffer.width)
			local y = clamp(ay + ((drop + hash(actor.id)) % 3) - 1, 1, buffer.height)
			buffer:set(y, x, actor.failed and "╳" or actor.resolved and "✦" or "⠶", actor_style(scene, actor, drop > 2))
		end
	end
end

local mint, pink, violet = rgb(107, 255, 223), rgb(255, 99, 187), rgb(142, 101, 220)
local gold = rgb(255, 222, 112, {"bold"})
local crowd = {"(•ᴗ•)", "(ಠ_ಠ)", "(=^ω^=)", "(•_•)", "(ᵔᴥᵔ)"}
local props = {
	{ "┻━┻", "╱┃╲", "┬─┬", "╲┃╱" },
	{ "♡", "♥", "♡", "♥" },
	{ "✦", "✧", "★", "✧" },
	{ "◉", "◎", "○", "◎" },
}

-- Jitter the handoff times, not individual frames. Neighbouring beats
-- share a player, so even a skipped frame or a replay has the same cast.
local function cue(seed, n)
	local v = (seed + n * 0x9e3779b9) & 0xffffffff
	v = ((v ~ (v >> 16)) * 0x45d9f3b) & 0xffffffff
	return v ~ (v >> 16)
end

local desk_jobs = {
	read = "book", ls = "book", grep = "search", find = "search", web_search = "search",
	apply_patch = "type", write = "type", edit = "type", update_plan = "notes",
	run = "shell", shell = "shell", wait = "shell", stop = "shell", job_start = "shell", job_wait = "shell",
}
local pages = { "╭≡╮╭≡╮", "╭≡╮╱≡╮", "╭≡╲╭≡╮" }
local spinner = { "◴", "◷", "◶", "◵" }
local helpers = { "coffee", "notes", "think", "type" }

-- A finished tool passes a spark to its neighbour. Between results, a
-- pair occasionally gets distracted. Derive timing from the frame for replays.
local function desk_pair(t, seed, desks, handoff)
	if desks < 2 then return end
	if handoff and handoff.desk <= desks then
		local right = handoff.desk > 1
		return right and handoff.desk - 1 or 1, "spark", handoff.age / 1.3, right
	end
	local window = math.floor(t / 7)
	local roll = cue(seed, window + 701)
	local age = t % 7 - 1 - (roll % 3500) / 1000
	if age < 0 or age >= 2.3 then return end
	return 1 + (roll >> 12) % (desks - 1), roll % 2 == 0 and "cat" or "five", age / 2.3
end

-- The top rows stay clear for tool labels. Each desk has its own rhythm.
local function workbenches(stamp, w, h, t, scene, seed)
	local desks = math.max(1, w // 19)
	local function center(i) return math.floor((i - 0.5) * w / desks) + 1 end
	local pair, act, progress, reverse = desk_pair(t, seed, desks, scene.handoff)
	for i = 1, desks do
		local x = center(i)
		local tool = scene.work and scene.work[i]
		local job = tool and (desk_jobs[tool] or "think")
			or (i == 1 and (scene.streaming and "type" or "think"))
			or helpers[(i - 2) % #helpers + 1]
		local clock = t * (1 + cue(seed, i) % 31 / 100) + i * 0.73
		local beat = math.floor(clock * 5)
		local face, prop, dx = "(•_•)", "", 0
		if job == "type" then
			local rest = clock % 2.8 > 2.38
			face = rest and "(ᵔᴗᵔ)" or beat % 2 == 0 and "(•o•)ง" or "ง(•o•)"
			prop = rest and "└[=======]┘" or beat % 2 == 0 and "└[═╧═════]┘" or "└[═════╧═]┘"
		elseif job == "search" then
			dx = math.floor(3 * math.sin(clock * 2.5) + 0.5)
			face = dx < 0 and "◎⌐(•_•)" or "(•_•)¬◎"
			prop = "─┬──┬─┬──┬─"
		elseif job == "book" then
			face = beat % 6 < 3 and "( •_•)" or "(•_• )"
			prop = pages[math.max(1, beat % 9 - 5)]
		elseif job == "shell" then
			face = beat % 8 == 0 and "(-_-) " or "(⊙_⊙)"
			prop = "[ >_  " .. spinner[beat % 4 + 1] .. " ]"
		elseif job == "notes" then
			face = "(•ᴗ•)╯"
			local n = beat % 6
			prop = "└" .. string.rep("─", n) .. "✎" .. string.rep(" ", 5-n) .. "┘"
		elseif job == "coffee" then
			local sip = clock % 4 > 2.9
			face = sip and "(-ᴗ-)⊃[ ]°" or "(ᵔᴥᵔ)   ˚"
			prop = sip and "─────────" or "─────[ ]°"
		else
			face = clock % 3 > 2.65 and "(°o°) ✧" or "(¬_¬)  "
			prop = "╰─ " .. string.rep("·", beat // 2 % 3 + 1) .. " ─╯"
		end
		if pair and (i == pair or i == pair + 1) then
			local left = i == pair
			local dir = left and 1 or -1
			local lean = math.sin(math.pi * progress)
			if act == "spark" then
				local giving = left ~= reverse
				face = giving and (left and "(•ᴗ•)つ" or "⊂(•ᴗ•)") or
					(progress > 0.76 and "(*ᴗ*)♡" or (left and "(•o•)っ" or "ԅ(•o•)"))
				dx = dir
			elseif act == "cat" then
				face = progress < 0.45 and (left and "( •_•)" or "(•_• )") or "(˶ᵔᴗᵔ˶)"
				dx = dir * math.floor(lean * 2)
			else
				face = left and "(≧▽≦)ノ" or "ヽ(≧▽≦)"
				dx = dir * math.floor(lean^3 * (center(pair+1) - center(pair) - 7) / 2 + 0.5)
			end
		end
		stamp(x + dx, h - 1, face, i % 2 == 1 and mint or pink)
		stamp(x, h, prop, tool and gold or violet)
	end
	if not pair then return end
	local a, b = center(pair), center(pair + 1)
	local mid = (a + b) / 2
	if act == "spark" then
		local flight = clamp((progress - 0.15) / 0.61, 0, 1)
		if reverse then flight = 1 - flight end
		stamp(a + 5 + flight * (b - a - 10), h - 1, progress > 0.76 and "✧" or "✦", gold)
	elseif act == "cat" then
		local peek = progress < 0.16 or progress > 0.86
		stamp(mid, h, peek and "ᐱ ᐱ" or "ᓚᘏᗢ", gold)
		if progress > 0.52 and progress < 0.83 then stamp(mid, h - 1, "♡", pink) end
	elseif math.abs(progress - 0.5) < 0.07 then
		stamp(mid, h - 1, "✴", gold)
	end
end

function effects.kaomoji_working(scene)
	return scene.active and not scene.failed and not scene.celebrating and (scene.proof or 0) <= 0
end

local function render_kaomoji(buffer, context)
	local w, h, t = buffer.width, buffer.height, context.time
	local scene = context.scene
	local function stamp(x, y, text, style)
		local n = utf8.len(text)
		if n <= w and y >= 1 and y <= h then
			buffer:write(y, clamp(math.floor(x + 0.5) - n // 2, 1, w - n + 1), text, style)
		end
	end
	if effects.kaomoji_working(scene) then
		workbenches(stamp, w, h, t, scene, hash(context.seed or "kaomoji"))
		return buffer
	end
	if w < 26 or h < 3 then
		stamp((w + 1) / 2, h, scene.failed and "(╥_╥)" or (t % 3 < 2.8 and "(•ᴗ•)" or "(-ᴗ-)"), mint)
		return buffer
	end

	local count = math.max(2, w // 17)
	local stride = (w - 11) / (count - 1)
	local function seat(i)
		local drift = math.min(3, (stride - 14) * 0.5) * math.sin(t * 0.9 + i * 3.7)
		return clamp(6 + stride * i + drift, 6, w - 5)
	end
	local seed = hash(context.seed or "kaomoji")
	local function start(n)
		return n == 0 and 0 or n * 1.8 + (cue(seed, n) % 1250) / 1000
	end
	local n = math.floor(t / 1.8)
	if t < start(n) then n = n - 1 end
	local roll = cue(seed, n)
	local phase = (t - start(n)) / (start(n + 1) - start(n))
	local function player(k)
		-- In a duet, a purely random choice would spend half the time asleep.
		if count == 2 then return (k + (k + seed % 5) // 5) % 2 end
		return (cue(seed, k) >> 12) % count
	end
	local from, to = player(n), player(n + 1)
	if scene.failed then from, to = 0, 1 end
	local solo = from == to
	local dir = to > from and 1 or -1
	local kind = (roll >> 22) % #props + 1
	local prop = props[kind]
	local trick = (roll >> 25) % 4
	local windup = trick == 0 and 0.42 or trick == 1 and 0.06 or 0.2
	local flight = clamp((phase - windup) / (0.88 - windup), 0, 1)
	local function arc(u)
		local lift = 4 * u * (1 - u)
		if trick == 1 then lift = lift * 0.46
		elseif trick == 2 then lift = math.abs(math.sin(u * 2 * math.pi)) end
		return seat(from) + dir * 6 + (seat(to) - seat(from) - dir * 12) * u,
			h - math.max(math.abs(to - from) > 1 and u > 0.05 and u < 0.95 and 1 or 0, math.floor(lift * (h - 1) + 0.5))
	end
	local x, y = arc(flight)
	local party = scene.celebrating or (scene.proof or 0) > 0
	-- A skipping current under their feet keeps the stage anchored.
	for col = 1, w do
		local ripple = (col - math.floor(t * 6)) % 9
		buffer:set(h, col, ripple == 0 and "∿" or ripple < 4 and "·" or " ", violet)
	end
	for i = 0, count - 1 do
		local cx, row = seat(i), h
		local face = crowd[i % #crowd + 1]
		local color = i % 2 == 0 and mint or pink
		if scene.failed then
			face = i == from and "(╥_╥)" or i == to and "⊂(•ᴗ•⊂)" or "(ó_ò)"
			if i == to then stamp(cx, 1, "u ok?", pink) end
		elseif party then
			row = h - math.floor(1.7 * math.max(0, math.sin(t * 8 - i * 1.3)))
			face = "╰(≧▽≦)╯"
			stamp(cx, 1, "✧  ♡  ✧", gold)
		elseif solo then
			-- A conspicuous pause. One sleepy cat starts a contagious yawn.
			local age = phase - math.abs(i - from) * 0.12
			if age > 0 and age < 0.83 then
				face = i == from and "ᓚᘏᗢ" or "(-o-)"
				stamp(cx + 2, 1, age < 0.35 and "z" or "z Z", violet)
			else face = "(¬_¬)" end
		elseif i == from and flight < 0.44 then
			if trick == 0 and phase < windup then
				face = "(¬‿¬)"
				cx = cx - dir * math.floor(2 * phase / windup)
				if phase > 0.18 then stamp(cx, 1, "···", violet) end
			else
				face = dir == 1 and "(╯°□°)╯~" or "~╰(°□°╰)"
				cx = cx - dir * (flight > 0.18 and 1 or 0)
			end
		elseif i == to then
			if flight == 0 then
				face = trick == 0 and "(⊙_⊙)" or "(•_•)"
				if trick == 0 and phase < 0.19 then row = h - 1 end
			elseif flight < 1 then
				face = dir == 1 and "╰(•o•╰)" or "(╯•o•)╯"
				if flight > 0.65 and trick ~= 1 then row = h - 1 end
			else
				face = kind == 2 and "(˶ᵔ ᵕ ᵔ˶)" or trick == 1 and "(×_×)" or "(≧▽≦)"
				stamp(cx, h - 1, kind == 2 and "♡ ♡" or "✧ * ✧", pink)
			end
		elseif math.abs(x - cx) < 6 then
			face = "(>_<)"
			stamp(cx, 1, "!", gold)
		else
			local mood = cue(roll, i)
			local look = x < cx and -1 or 1
			cx = cx + look
			if math.abs(phase - (mood % 90) / 100) < 0.04 then face = "(-ᴗ-)"
			elseif mood % 4 == 0 then stamp(cx, 1, look < 0 and "« ✧" or "✧ »", violet) end
		end
		if row < h then stamp(cx, h, "╰─╯", violet) end
		stamp(cx, row, " " .. face .. " ", color)
	end
	if party and not scene.failed then
		for i = 1, count - 1 do
			stamp(seat(i) - stride / 2, 1 + math.floor(t * 6 + i * 2) % h, "✦", pink)
		end
	elseif scene.failed then
		stamp((seat(from) + seat(to)) / 2, h, "┬─┬", violet)
	elseif not solo then
		for i = 3, 1, -1 do
			local u = flight - i * 0.09
			if u > 0 and flight < 1 then
				local tx, ty = arc(u)
				stamp(tx, ty, i == 1 and "✧" or "·", violet)
			end
		end
		stamp(x, y, prop[1 + math.floor(flight * 4) % 4], gold)
	end
	return buffer
end

function effects.names()
	local result = {}
	for index, name in ipairs(NAMES) do result[index] = name end
	return result
end

function effects.known(name) return KNOWN[name] == true end
function effects.native(name) return NATIVE[name] == true end

-- Applied after labels, so illumination covers the river without erasing its text.
function effects.flash_style(name, time)
	if name == "squall" then return squall.flash_style(time) end
end

function effects.step_duet(state, dt, scene)
	return require("agent.effects.duet").step(state, dt, scene)
end

function effects.render(name, buffer, context)
	if name == "kaomoji" then return render_kaomoji(buffer, context) end
	if name == "duet" then return require("agent.effects.duet").render(buffer, context) end
	if name == "squall" then return squall.render(buffer, context) end
	if name == "nightfall" then return require("agent.effects.nightfall").render(buffer, context) end
	if NATIVE[name] then
		-- Select a paint mode without changing the simulation (including dissolves).
		local flow = setmetatable({ mode = name }, { __index = context.flow })
		return flow:render(buffer, context.scene)
	end
	if name == "mycelium" then render_mycelium(buffer, context)
	elseif name == "cytoplasm" then render_cytoplasm(buffer, context)
	elseif name == "ink" then render_ink(buffer, context)
	else error("unknown TUI effect: " .. tostring(name)) end
	return buffer
end

return effects
