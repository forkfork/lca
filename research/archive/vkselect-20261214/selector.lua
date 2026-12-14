-- Eval only. The index is built offline from local, reviewed fixtures.
local function digest(s)
    return (require("agent.crypto").sha256(s):gsub(".", function(c)
        return ("%02x"):format(c:byte())
    end))
end

return function(index, guidance, prompt, read)
    local command = guidance:match("%f[%w]gcc [^;\n&|]- %-o ")
    if not command then return end
    local rows = index[digest(command)]
    if not rows then return end
    local src, test = command:match(" (src/[%w_]+%.c) ([%w_]+%.c) ")
    if not src then return end
    local body, header = read(src), read(src:gsub("%.c$", ".h"))
    if not body or not header then return end
    local names = {}
    for name in prompt:gmatch("[%a_][%w_]*") do names[name] = true end
    local relevant = prompt:find(src, 1, true)
    for name in body:gmatch("\n[%w_ *]+ ([%a_][%w_]*)%([^\n]-%) {") do
        if names[name] then relevant = true; break end
    end
    if not relevant then return end
    local seen, note = digest(header)
    for _, row in ipairs(rows) do
        if row.count >= 2 and row.header == seen and row.fn:match("^[%a_][%w_]*$")
                and row.symbol:match("^[%a_][%w_]*$") then
            local helper = body:match("\n([%w_ *]+ " .. row.fn .. "%([^\n]-%) {.-\n})")
            if helper and digest(helper) == row.helper then
                local candidate = ("Prior standalone build observation: linking %s from %s into %s previously failed with an undefined reference to %s."):format(row.fn, src, test, row.symbol)
                if #candidate > 200 or (note and note ~= candidate) then return end
                note = candidate
            end
        end
    end
    return note
end
