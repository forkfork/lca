-- Offline candidate. Only consider the previous turn for short continuations.
local function any(text,words)
    for word in words:gmatch("%S+") do
        if text:find("%f[%w]" .. word .. "%f[%W]") then return true end
    end
    return false
end
local function subject(t)
    return t:find("%f[%w]sds%w*") or t:find("substring") or t:find("binary string")
        or t:find("dynamic string") or (t:find("string") and any(t,"slice slicing trim trimming bytes"))
        or (any(t,"byte bytes") and any(t,"nul nuls null embedded"))
end
local function blocked(t)
    return any(t,"explain review read summarize summary documentation document docs comments formatting typo compare why who what stop instead frontend javascript cli ui parser protocol")
        or t:find("don't") or t:find("do not")
end
local function action(t)
    return any(t,"fix patch implement correct repair write test tests coverage cover exercise reproduce change make broken replace regression")
end
return function(question, previous)
    local q=question:lower()
    if blocked(q) then return false end
    if subject(q) then return not not action(q) end
    if not previous or #q>45 or not any(q,"ok yes yep ahead do it that try") then return false end
    local p=previous:lower()
    return not not (not blocked(p) and subject(p) and (action(q) or action(p)))
end
