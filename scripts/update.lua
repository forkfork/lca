-- The verification key is embedded, never supplied by the bundle or feed.
local uv = require('luv')
local crypto = require('agent.crypto')
local json = require('cjson')
local info = json.decode((require('lca.build_info')))
local key = require('lca.update_key')
local limit = 64 * 1024 * 1024

local function digest(data)
    return (crypto.sha256(data):gsub('.', function(c) return ('%02x'):format(c:byte()) end))
end

local function read(path, max)
    local stat = assert(uv.fs_lstat(path))
    assert(stat.type == 'file' and stat.size <= max, 'invalid release file: ' .. path)
    local f <close> = assert(io.open(path, 'rb'))
    local bytes = assert(f:read(max + 1))
    assert(#bytes == stat.size, 'release file changed')
    return bytes
end

local function stage(target, data, mode)
    local fd, path = assert(uv.fs_mkstemp(target .. '.XXXXXX'))
    local ok, err = pcall(function()
        assert(uv.fs_write(fd, data, 0) == #data, 'short write')
        assert(uv.fs_fchmod(fd, mode))
        assert(uv.fs_fsync(fd))
    end)
    local closed, reason = uv.fs_close(fd)
    if not ok or not closed then uv.fs_unlink(path); error(err or reason) end
    return path
end

local function smoke(path, sequence)
    local handle, passed
    local timer = uv.new_timer()
    handle = assert(uv.spawn(path, {args={'--lca-check-release', info.target, tostring(sequence), digest(key)},
        stdio={nil, nil, 2}},
        function(code, signal)
            passed = code == 0 and signal == 0
            timer:close()
            handle:close()
        end))
    timer:start(5000, 0, function() handle:kill('sigkill') end)
    uv.run()
    assert(passed, 'staged executable failed its release check')
end

return function(args)
    assert(key ~= '', 'no trusted update key in this build')
    if args[1] == '--lca-check-release' then
        assert(args[2] == info.target, 'release target mismatch')
        assert(math.tointeger(args[3]) == info.sequence, 'release sequence mismatch')
        assert(args[4] == digest(key), 'release key mismatch')
        require('agent.tui')
        return
    end
    local rollback = args[1] == 'rollback'
    local check = args[2] == '--check'
    local index = check and 3 or 2
    local dir = args[index]
    assert(rollback and #args == 1 or not rollback and #args <= index and
        (not dir or not dir:match('^%-')), 'usage: lca update [--check] [DIRECTORY] | lca rollback')
    local exe = assert(uv.exepath())
    local lock <close> = assert(require('agent.file_lock').acquire(exe .. '.update.lock'))
    local current = read(exe, limit)
    local previous = exe .. '.previous'
    local data, sequence
    if rollback then
        -- A private snapshot of the trusted local executable, bound to its replacement.
        local saved = read(previous, limit + 256)
        local active, hash, seq, start = saved:match('^(%x+) (%x+) (%d+)\n()')
        assert(active == digest(current), 'no matching rollback snapshot')
        data, sequence = saved:sub(start), tonumber(seq)
        assert(digest(data) == hash, 'damaged rollback snapshot')
    else
        local function asset(name, max)
            if dir then return read(dir .. '/' .. name, max) end
            return require('lca.feed')(info.target, name, max)
        end
        local manifest = asset('manifest.json', 16384)
        assert(crypto.verify_ed25519(key, manifest, asset('manifest.sig', 64)), 'invalid release signature')
        local release = json.decode(manifest)
        assert(release.product == 'lca' and release.target == info.target, 'wrong release target')
        sequence = assert(math.tointeger(release.sequence))
        if not dir and sequence == info.sequence and release.sha256 == digest(current) then
            print('Already up to date: release ' .. sequence)
            return
        end
        assert(sequence > info.sequence and sequence < 2^31, 'not a newer release')
        data = asset('lca', limit)
        assert(digest(data) == release.sha256, 'release checksum mismatch')
        if check then print('Verified release ' .. sequence); return end
    end
    local tmp = stage(exe, data, 493) -- 0755
    local backup
    local ok, err = pcall(function()
        smoke(tmp, sequence)
        assert(digest(read(exe, limit)) == digest(current), 'installation changed')
        if not rollback then
            local header = ('%s %s %d\n'):format(digest(data), digest(current), info.sequence)
            backup = stage(previous, header .. current, 384) -- 0600
            assert(uv.fs_rename(backup, previous))
        end
        assert(uv.fs_rename(tmp, exe))
    end)
    if not ok then
        uv.fs_unlink(tmp)
        if backup then uv.fs_unlink(backup) end
        error(err)
    end
    if rollback then uv.fs_unlink(previous) end
    print('Installed release ' .. sequence .. '; restart lca')
end
