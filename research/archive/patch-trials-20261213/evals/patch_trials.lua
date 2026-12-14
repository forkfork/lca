-- Installed only in the frozen treatment driver, never in normal sessions.
local uv = require("luv")
local fs = require("agent.util.fs")
local shell = require("agent.util.shell")
local diff = require("agent.patch_diff")
local json = require("agent.util.json")

local function snapshot(cwd)
    local function read(name)
        local path = cwd .. "/" .. name
        local stat = assert(uv.fs_lstat(path))
        assert(stat.type == "file" and stat.size <= 262144, "expected small regular fixture file")
        return fs.read_file(path)
    end
    return { original = read("subject.py"), probe = read("probe.py"), workload = read("workload.csv") }
end

local function compare(root, args, context)
    local input = snapshot(context.cwd)
    input.variants = {}
    for i, key in ipairs({"a", "b"}) do
        local patch = args[key]
        assert(type(patch) == "string" and #patch <= 4096, "expected two small diffs")
        input.variants[i] = diff.apply(input.original, patch, "default")
        assert(input.variants[i] ~= input.original, "candidate is unchanged")
    end
    assert(input.variants[1] ~= input.variants[2], "duplicate candidates")
    local dir = assert(uv.fs_mkdtemp("/tmp/lca-compare-XXXXXX"))
    local job = dir .. "/input.json"
    local ok, result = pcall(function()
        fs.write_file(job, json.encode(input))
        local cmd = "python3 -I -B " .. shell.quote(root .. "/evals/patch_trials.py") .. " " .. shell.quote(job)
        return shell:run(cmd, {cwd = dir, timeout = 10000, cancelled = context.cancelled})
    end)
    os.remove(job)
    assert(uv.fs_rmdir(dir))
    assert(ok, result)
    assert(result.code == 0 and not result.timed_out, "probe runner failed")
    local current = snapshot(context.cwd)
    for _, key in ipairs({"original", "probe", "workload"}) do
        assert(input[key] == current[key], "workspace changed during comparison; discard results")
    end
    return result.output
end

return function(root)
    return {execute = function(args, context)
        local ok, text = pcall(compare, root, args, context)
        return {is_error = not ok, content = tostring(text), summary = ok and "compared three copies" or "comparison failed"}
    end}
end
