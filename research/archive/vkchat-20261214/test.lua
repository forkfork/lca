local root = arg[0]:match("(.+)/test.lua$")
local choose = dofile(root .. "/intent.lua")
local tp, fp, tn, fn = 0, 0, 0, 0
for line in io.lines(root .. "/cases") do
    local label, query, previous = line:match("^([01])|([^|]+)|?(.*)$")
    assert(label)
    local selected = choose(query, previous)
    if selected and label == "1" then tp = tp + 1
    elseif selected then fp = fp + 1
    elseif label == "0" then tn = tn + 1
    else fn = fn + 1 end
    if selected ~= (label == "1") then print("Mismatch", query) end
end
print("TP, FP, TN, FN", tp, fp, tn, fn)
assert(tp == 23 and fp == 2 and tn == 30 and fn == 1)
