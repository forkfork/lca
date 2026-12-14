local choose = dofile(arg[0]:match("(.+)/test.lua$") .. "/selector.lua")
local function hash(text)
    return (require("agent.crypto").sha256(text):gsub(".",function(c)
        return ("%02x"):format(c:byte())
    end))
end
local command = "gcc -Isrc src/sample.c regression.c -lm -o "
local guidance = "Compile with " .. command .. "/tmp/check"
local helper = "int init(void) {\n    return dependency();\n}"
local source = "\n" .. helper .. "\nint transform(void) {\n    return 0;\n}"
local files = {["src/sample.c"]=source, ["src/sample.h"]="int init(void);"}
local function record(symbol)
    return {count=3, fn="init", symbol=symbol, helper=hash(helper), header=hash(files["src/sample.h"])}
end
local rows = {record("dependency")}
local index = {[hash(command)]=rows}
local function lookup(query)
    return choose(index, guidance, query, function(path) return files[path] end)
end
local prompt = "Fix transform and test it"
local note = assert(lookup(prompt))
assert(#note <= 200 and note:find("dependency"))
assert(not lookup("Check the README"))
rows[2] = record("other")
assert(not lookup(prompt))
rows[2].count = 1
assert(lookup(prompt) == note)
files["src/sample.c"] = source:gsub("dependency", "other")
assert(not lookup(prompt))
files["src/sample.c"] = source
files["src/sample.h"] = "changed"
assert(not lookup(prompt))
print("PASS selector")
