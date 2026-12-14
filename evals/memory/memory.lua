-- Local pilot for repeated standalone C linker recoveries. No log import.
local uv = require("luv")
local json = require("agent.util.json")
local crypto = require("agent.crypto")
local locks = require("agent.file_lock")
local M = {}
local TTL = 30 * 86400

local function digest(text)
    return (crypto.sha256(text):gsub(".", function(c) return ("%02x"):format(c:byte()) end))
end

local function read(path, limit)
    local st = uv.fs_lstat(path)
    if not st then return nil end
    assert(st.type == "file" and st.size <= limit)
    local f <close> = assert(io.open(path, "rb"))
    local bytes = f:read(limit + 1) or ""
    assert(#bytes == st.size)
    return bytes
end

local function mkdir(path)
    local st = uv.fs_lstat(path)
    if st then return assert(st.type == "directory") end
    mkdir(assert(path:match("(.+)/[^/]+$")))
    local ok, err, code = uv.fs_mkdir(path, 448)
    assert(ok or code == "EEXIST", err)
    assert(uv.fs_lstat(path).type == "directory")
end

local function location(session)
    if session.executor ~= require("agent.util.shell") or session.tool_scope then return end
    local root = uv.fs_realpath(session.cwd)
    local git = root and uv.fs_lstat(root .. "/.git")
    if not git or (git.type ~= "directory" and git.type ~= "file") then return end
    local state = os.getenv("XDG_STATE_HOME") or ""
    if state:sub(1,1) ~= "/" then state = require("agent.config").home() .. "/.local/state" end
    if state:sub(1,1) ~= "/" then return end
    local dir = state .. "/lca/link-memory"
    return {root=root, dir=dir, file=dir .. "/" .. digest(root .. ":" .. git.dev .. ":" .. git.ino)
        .. ".json", id=digest(assert(session.id))}
end

local function identifier(v)
    return type(v) == "string" and #v <= 64 and v:match("^[%a_][%w_]*$")
end

local function source(path)
    return type(path) == "string" and #path <= 128 and path:match("^[%w_/-]+%.c$")
        and not path:find("^/") and not path:find("//", 1, true)
end

-- Only the two-source, direct compile form. Ignore the temporary binary name.
local function build(command)
    local spec = command:match("%f[%w]gcc [^;\n&|]- %-o ") or command:match("%f[%w]clang [^;\n&|]- %-o ")
    if not spec or #spec > 1024 or spec:find("[^%w%._%s/+=,%-]") then return end
    local files = {}
    for path in spec:gmatch("%S+") do
        if path:match("%.c$") then files[#files+1] = path end
    end
    if #files ~= 2 or not source(files[1]) or not source(files[2]) then return end
    return digest(spec), files[1], files[2]
end

local function stamp(ctx, src)
    assert(source(src))
    local path = ctx.root .. "/" .. src
    if uv.fs_realpath(path) ~= path then return end
    local header = path:gsub("%.c$", ".h")
    local data = read(path, 1024*1024)
    if not data then return end
    local h = read(header, 512*1024)
    return digest(digest(data) .. (h and digest(h) or "-")), data
end

local function load(ctx)
    local data = read(ctx.file, 65536)
    local rows = data and json.decode(data) or {}
    assert(type(rows) == "table" and #rows <= 32)
    local recent = {}
    for _, row in ipairs(rows) do
        if type(row.time) == "number" and row.time <= os.time() and row.time > os.time()-TTL
            and identifier(row.fn) and identifier(row.symbol) and source(row.src) and source(row.test)
            and type(row.session) == "string" and type(row.key) == "string" then
            recent[#recent+1] = row
        end
    end
    return recent
end

local function save(ctx, rows)
    local tmp = ctx.file .. "." .. digest(uv.random(16))
    local bytes = json.encode(rows)
    local fd = assert(uv.fs_open(tmp, "wx", 384))
    local written = uv.fs_write(fd, bytes, 0)
    local closed = uv.fs_close(fd)
    if written ~= #bytes or not closed or not uv.fs_rename(tmp, ctx.file) then
        uv.fs_unlink(tmp)
        error("could not persist link observations")
    end
end

local function record(ctx, row)
    mkdir(ctx.dir)
    local lock <close> = assert(locks.acquire(ctx.file .. ".lock"))
    local rows = load(ctx)
    for i = #rows, 1, -1 do
        local old = rows[i]
        if old.key == row.key then
            local same = old.stamp == row.stamp and old.fn == row.fn and old.symbol == row.symbol
            if old.session == ctx.id and same then return end
            table.remove(rows, i)
            if same then row.confirmed = true end
        end
    end
    row.session, row.time = ctx.id, os.time()
    table.insert(rows, 1, row)
    rows[33] = nil
    save(ctx, rows)
end

-- Capture a failing link, an intervening successful test edit, and a clean rerun.
local function observe(ctx, event)
    local r, args = event.result, event.args
    if not r or not args then return end
    if event.name == "apply_patch" or event.name == "write" then
        if not r.is_error and ctx.pending and args.path == ctx.pending.test then ctx.edited = true end
        return
    end
    if event.name ~= "run" or args.cwd then return end
    local command = args.command or ""
    if command:find("|| true", 1, true) then return end
    local key, src, test = build(command)
    if not key then return end
    if r.is_error then
        ctx.pending, ctx.edited = nil, false
        if ctx.recovered and ctx.recovered.key == key then ctx.recovered = nil end
        if not (r.summary or ""):match("^exit %d+$") then return end
        local fn, sym = (r.content or ""):match("in function [`']([%w_]+)':\n[^\n]-undefined reference to [`']([%w_]+)'")
        if not identifier(fn) or not identifier(sym) then return end
        local testpath = ctx.root .. "/" .. test
        if uv.fs_realpath(testpath) ~= testpath then return end
        local testdata = read(testpath, 256*1024)
        if not testdata or not testdata:find("%f[%w_]" .. fn .. "%s*%(") then return end
        local hash, body = stamp(ctx, src)
        if not body or not body:find("%f[%w_]" .. fn .. "%s*%(") then return end
        ctx.pending = {key=key, src=src, test=test, fn=fn, symbol=sym, stamp=hash}
    elseif ctx.edited and ctx.pending and key == ctx.pending.key and r.summary == "exit 0"
        and not r.content:find("undefined reference", 1, true) then
        local testpath = ctx.root .. "/" .. test
        local testdata = uv.fs_realpath(testpath) == testpath and read(testpath, 256*1024)
        if testdata and not testdata:find("%f[%w_]" .. ctx.pending.fn .. "%s*%(")
            and stamp(ctx, src) == ctx.pending.stamp then
            ctx.recovered = ctx.pending
        end
        ctx.pending, ctx.edited = nil, false
    end
end

local function contains(text, words)
    for word in words:gmatch("%S+") do
        if text:find("%f[%w]" .. word .. "%f[%W]") then return true end
    end
end

local function recall(ctx, messages, guidance)
    local q, previous
    for i = #messages, 1, -1 do
        local m = messages[i]
        if not q and m.role == "user" and not m.tool_name then q = (m.text or ""):lower()
        elseif q and m.role == "assistant" then previous = m.text; break end
    end
    if not q or contains(q, "explain review docs readme documentation describe summarize show compare") then return end
    if not contains(q, "fix patch regression verify test tests compile build repair implement") then return end
    local context = q
    if #q < 64 and previous then context = q .. " " .. previous:lower() end
    local build_key = build(guidance)
    if not build_key and (guidance:find("gcc ",1,true) or guidance:find("clang ",1,true)) then return end
    for _, row in ipairs(load(ctx)) do
        if row.confirmed == true and (not build_key or build_key == row.key) then
            local hash, body = stamp(ctx, row.src)
            if hash == row.stamp then
                local match = context:find(row.src:lower(), 1, true)
                for name in body:gmatch("\n[%w_ *]+ ([%a_][%w_]*)%([^\n]-%) {") do
                    if context:find("%f[%w_]" .. name:lower() .. "%f[^%w_]") then match = true; break end
                end
                if match or (build_key == row.key and contains(q,"test tests regression compile build")) then
                    local note = ("Prior local observation (historical only): linking %s from %s into %s failed with an undefined reference to %s."):format(row.fn,row.src,row.test,row.symbol)
                    if #note <= 240 then return note end
                end
            end
        end
    end
end

function M.install(core)
    local run = core.run_session
    function core.run_session(session, token, tool, thinking, wait, control)
        local ok, ctx = pcall(location, session)
        if not ok or not ctx then return run(session,token,tool,thinking,wait,control) end
        local hooks = {}
        for k,v in pairs(control or {}) do hooks[k]=v end
        local before = hooks.on_request
        local checked, note = false, nil
        hooks.on_request = function(request)
            if not checked then
                checked = true
                local found, value = pcall(recall, ctx, session.messages, request.system_prompt)
                if found then note = value end
            end
            if note then request.system_prompt = request.system_prompt .. "\n\n" .. note end
            if before then before(request) end
        end
        local function on_tool(event)
            if not pcall(observe, ctx, event) then ctx.pending = nil end
            if tool then tool(event) end
        end
        local result = run(session,token,on_tool,thinking,wait,hooks)
        if ctx.recovered and not result._cancelled and not result.error then
            pcall(function()
                if stamp(ctx,ctx.recovered.src) == ctx.recovered.stamp then record(ctx,ctx.recovered) end
            end)
        end
        return result
    end
end

return M
