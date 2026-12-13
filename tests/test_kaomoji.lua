package.path = './lua/?.lua;./lua/?/init.lua;' .. package.path
local ui = require("agent.ui")
local effects = require("agent.tui_effects")
local tui = require("agent.tui")
local function frame(w, h, t, scene, seed)
	local b = ui.Buffer.new(w, h)
	effects.render("kaomoji", b, {time=t, seed=seed, scene=scene or {listening=true}})
	local rows = {}
	for y=1,h do
		rows[y] = b:plain_line(y)
		assert(ui.width.string(rows[y]) <= w)
	end
	return table.concat(rows, "\n")
end
local opening = frame(80, 4, 0)
assert(opening:find("(╯°□°)╯",1,true))
assert(opening == frame(80,4,0) and opening ~= frame(80,4,1))
assert(frame(40,3,1,{failed=true}):find("(╥_╥)",1,true))
-- Session-specific choreography remains reproducible across out-of-order redraws.
local reel = {}
for tick=0,300 do
	local image = frame(80,4,tick/5)
	assert(not image:find("YEET",1,true) and not image:find("bonk",1,true))
	reel[#reel+1] = image
end
local montage = table.concat(reel)
for _,gesture in ipairs({"(¬‿¬)", "(-o-)", "ᓚᘏᗢ", "┻━┻", "(×_×)", "╰(•o•╰)", "(╯•o•)╯"}) do
	assert(montage:find(gesture,1,true),gesture)
end
assert(frame(80,4,0) == opening)
assert(frame(80,4,0,nil,"another") ~= opening)
assert(frame(80,4,1,{celebrating=true}):find("╰(≧▽≦)╯",1,true))
assert(frame(80,4,1,{failed=true}):find("u ok?",1,true))
for w=1,100 do for h=1,5 do frame(w,h,w/10) end end
local app = tui.App.new({effect="kaomoji"})
assert(app.effect == "kaomoji" and not app.effect_auto)
assert(app:set_effect("drift") and app:set_effect("kaomoji"))

local working = {active=true, work={"read","grep","apply_patch","run","update_plan"}}
local desks = frame(100,4,0,working)
for _,prop in ipairs({"≡","◎","└[","[ >_","✎"}) do
	assert(desks:find(prop,1,true),prop)
end
assert(desks ~= frame(100,4,0.55,working))
assert(frame(40,4,0,{active=true,streaming=true}):find("└[",1,true))
assert(frame(40,4,0,{active=true}):find("[ ]°",1,true))
app.state:submit("find things")
app.state:tool_event({phase="start",call_id="scan",name="grep",args={pattern="x",path="."}})
app:advance(0.04)
assert(app.frame.scene.work[1] == "grep")

-- Parallel tool labels must leave the desks intact in the composed strip.
local strip = tui.App.new({effect="kaomoji",backend={
	size=function() return 96,24 end, write=function() end,
}})
local screen
strip.renderer = {set_cursor=function(self) return self end, draw=function(_,b) screen=b end}
strip.state:submit("inspect")
for _,name in ipairs({"grep","read","run","apply_patch"}) do
	strip.state:tool_event({phase="start",call_id=name,name=name,args={pattern="x",path="."}})
end
strip:advance(0.04)
strip:draw()
local props = screen:plain_line(5)
for _,prop in ipairs({"└[","[ >_","≡","─┬──┬─┬──┬─"}) do
	assert(props:find(prop,1,true),props)
end

app.state:tool_event({phase="finish",call_id="scan",name="grep",result={}})
app:advance(0.04)
assert(app.frame.scene.handoff.desk == 1)
local pass = {active=true, work={"read","grep"}, handoff={desk=2, age=0.4}}
local launch = frame(40,4,0,pass)
assert(launch:find("✦",1,true))
pass.handoff.age = 1.1
assert(frame(40,4,0,pass):find("♡",1,true))
local cameos = {}
for tick=0,400 do cameos[tick+1] = frame(40,4,tick/10,{active=true}) end
local office = table.concat(cameos)
assert(office:find("ᓚᘏᗢ",1,true) and office:find("✴",1,true))
