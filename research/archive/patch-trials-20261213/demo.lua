package.path = "lua/?.lua;" .. package.path
local root = assert(require("luv").fs_realpath(arg[0]:match("(.+)/demo.lua$")))
local tool = dofile(root .. "/evals/patch_trials.lua")(root)
local function compare(a, b)
    return tool.execute({a = a, b = b}, {cwd = root .. "/fixture"})
end
local function patch(expr)
    return "@@\n-    return word\n+    return " .. expr
end
local a = patch("word.replace('_', '-')")
local b = patch("re.sub('_+', '-', word)")
local result = compare(a, b)
print(result.content)
assert(not result.is_error)
assert(result.content:match("^baseline %(exit 0%) 2\nA %(exit 0%) 1\nB %(exit 0%) 0%s*$"))
assert(compare(a, a).is_error)
assert(compare("invalid", b).is_error)
local broken = compare(patch("missing(word)"), b)
assert(not broken.is_error and broken.content:find("A (exit 1)", 1, true))
assert(broken.content:find("B (exit 0) 0", 1, true))
