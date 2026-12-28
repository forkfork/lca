local path = require("agent.util.path")
local shell = require("agent.util.shell")
local index = {}

-- Pass the parser as a constant so it also runs in the workspace executor.
-- Isolated Python ignores project modules. Neither parser executes the file.
local parser = [=[
import os, sys, stat
path, query = sys.argv[1:]
query = query.casefold()
rows = []
compact = []
compact_bytes = 0
used = omitted = 0

def emit(start, end, name, signature):
    global used, omitted, compact_bytes
    if query not in name.casefold():
        return
    signature = " ".join(signature.split())
    if len(signature) > 144:
        signature = signature[:141] + "..."
    span = str(start) if start == end else f"{start}-{end}"
    if not query and path.endswith((".c", ".h")) and compact_bytes <= 6000:
        short = f"{span} {name}"
        compact_bytes += len(short.encode()) + 1
        if compact_bytes <= 6000:
            compact.append(short)
    row = f"{span} {signature}"
    used += len(row.encode()) + 1
    if used > 6000:
        omitted += 1
    else:
        rows.append(row)

def python_symbols(data):
    import ast
    def visit(nodes, prefix=""):
        for node in nodes:
            start = node.lineno
            if isinstance(node, (ast.ClassDef, ast.FunctionDef, ast.AsyncFunctionDef)):
                if node.decorator_list:
                    start = node.decorator_list[0].lineno
                name = prefix + node.name
                if isinstance(node, ast.ClassDef):
                    emit(start, node.end_lineno, name, "class " + name)
                    visit(node.body, name + ".")
                else:
                    kind = "async " if isinstance(node, ast.AsyncFunctionDef) else ""
                    emit(start, node.end_lineno, name, kind + name + "(" + ast.unparse(node.args) + ")")
            elif isinstance(node, (ast.Import, ast.ImportFrom)):
                text = ast.unparse(node)
                emit(start, node.end_lineno, text, text)
            elif isinstance(node, (ast.Assign, ast.AnnAssign)):
                targets = node.targets if isinstance(node, ast.Assign) else [node.target]
                for target in targets:
                    if isinstance(target, ast.Name):
                        name = prefix + target.id
                        emit(start, node.end_lineno, name, name)
    visit(ast.parse(data.decode("utf-8-sig")).body)

def lua_symbols(data):
    import re, subprocess
    text = data.decode("utf-8")
    if b"\x1b" in data:
        sys.exit("Expected Lua text")
    result = subprocess.run(["luac5.5", "-p", "-l", "-"], input=data,
                            capture_output=True)
    if result.returncode:
        sys.exit("Lua parse failed; use read or grep")
    ends = {}
    for a, b in re.findall(rb"^function <stdin:(\d+),(\d+)>", result.stdout, re.M):
        ends.setdefault(int(a), int(b))
    lines = text.split("\n")
    for i, line in enumerate(lines, 1):
        if i not in ends:
            continue
        match = re.match(r"\s*(?:local\s+)?(?:function\s+([\w.:]+)|([\w.]+)\s*=\s*function)\s*\(", line)
        if match:
            name = match[1] or match[2]
            args = "\n".join(lines[i-1:min(ends[i], i+8)])
            args = args[match.end():].partition(")")
            emit(i, ends[i], name, name + "(" + (args[0].strip() if args[1] else "...") + ")")

def c_symbols(data):
    # Private binary wheels only. Do not load Python modules from the project.
    sys.path.append(os.path.expanduser("~/.local/share/lca/index-c-v1"))
    try:
        from tree_sitter import Language, Parser
        import tree_sitter_c
    except ImportError:
        sys.exit("C index needs tree-sitter and tree-sitter-c; see README")
    import re
    tree = Parser(Language(tree_sitter_c.language())).parse(data)
    root = tree.root_node

    def declaration(node):
        item = node.child_by_field_name("declarator")
        function = False
        while item and item.type not in ("identifier", "type_identifier"):
            if item.type == "function_declarator":
                function = True
            if item.type == "parenthesized_declarator":
                item = item.named_children[0] if item.named_child_count else None
            else:
                item = item.child_by_field_name("declarator")
        if not item or (node.type == "declaration" and not function):
            return
        name = item.text.decode()
        if node.type == "type_definition":
            signature = "typedef " + name
        else:
            body = node.child_by_field_name("body")
            stop = body.start_byte if body else node.end_byte
            signature = data[node.start_byte:stop].decode().rstrip("; \n\t")
            signature = re.sub(r"/\*.*?\*/|//[^\n]*", " ", signature, flags=re.S)
        emit(node.start_point.row+1, node.end_point.row+1, name, signature)

    pending = list(reversed(root.named_children))
    while pending:
        node = pending.pop()
        if node.type in ("preproc_if", "preproc_ifdef", "preproc_else", "preproc_elif", "ERROR"):
            pending.extend(reversed(node.named_children))
        elif node.type in ("function_definition", "declaration", "type_definition"):
            declaration(node)
        elif node.type in ("struct_specifier", "union_specifier", "enum_specifier", "preproc_function_def"):
            name = node.child_by_field_name("name")
            if name:
                label = "#define" if node.type == "preproc_function_def" else node.type.split("_")[0]
                end = node.end_point.row + int(node.end_point.column != 0)
                emit(node.start_point.row+1, end, name.text.decode(), label + " " + name.text.decode())
    global omitted
    if omitted and compact and len(compact) > len(rows):
        omitted -= len(compact) - len(rows)
        rows[:] = compact
    if root.has_error:
        rows.append("[partial C parse; verify with grep]")

try:
    if not stat.S_ISREG(os.stat(path).st_mode):
        sys.exit("Expected a regular file")
    with open(path, "rb") as f:
        data = f.read(1048577)
    if len(data) > 1048576 or b"\0" in data:
        sys.exit("Expected text up to 1 MiB; use grep")
    data = data.replace(b"\r\n", b"\n").replace(b"\r", b"\n")
    if path.endswith(".lua"):
        lua_symbols(data)
    elif path.endswith((".c", ".h")):
        data.decode("utf-8")
        c_symbols(data)
    else:
        python_symbols(data)
except (SyntaxError, UnicodeError, ValueError, OSError, RecursionError) as e:
    sys.exit("Cannot index: " + str(e)[:200])
if omitted:
    rows.append(f"[{omitted} more; narrow with filter]")
print("\n".join(rows) or "No matching declarations; try grep")
]=]

-- The pinned standalone compiler supplies line spans without executing the
-- chunk. Keep the isolated parser above for remote executors and rock builds.
local function local_lua(file, filter)
	local function fail(message)
		return { is_error = true, content = message, summary = "index failed" }
	end
	local stat = require("luv").fs_stat(file)
	if not stat or stat.type ~= "file" then return fail("Expected a regular file") end
	local f, err = io.open(file, "rb")
	if not f then return fail(err) end
	local data, read_err = f:read(1048577)
	f:close()
	if read_err then return fail(read_err) end
	data = data or ""
	if #data > 1048576 or data:find("[%z\27]") or not utf8.len(data) then
		return fail("Expected Lua text up to 1 MiB; use grep")
	end
	data = data:gsub("\r\n?", "\n")
	local ends = require("lca.outline")(data)
	if not ends then return fail("Lua parse failed; use read or grep") end
	local rows, used, omitted, i = {}, 0, 0, 0
	filter = filter:lower()
	for pos, line in (data .. "\n"):gmatch("()([^\n]*)\n") do
		i = i + 1
		local last = ends[i]
		if last then
			local name, start = line:match("^%s*local%s+function%s+([%w_]+)%s*%(()")
			if not name then name, start = line:match("^%s*function%s+([%w_%.:]+)%s*%(()") end
			if not name then name, start = line:match("^%s*([%w_%.]+)%s*=%s*function%s*%(()") end
			if name and name:lower():find(filter, 1, true) then
				local params = data:sub(pos + start - 1, pos + start + 512):match("^([^)]*)%)") or "..."
				local signature = name .. "(" .. params:gsub("%s+", " "):gsub("^ ", ""):gsub(" $", "") .. ")"
				if utf8.len(signature) > 144 then signature = signature:sub(1, utf8.offset(signature, 142)-1) .. "..." end
				local row = (last == i and tostring(i) or i .. "-" .. last) .. " " .. signature .. "\n"
				used = used + #row
				if used <= 6000 then rows[#rows+1] = row else omitted = omitted + 1 end
			end
		end
	end
	if omitted > 0 then rows[#rows+1] = ("[%d more; narrow with filter]\n"):format(omitted) end
	return {content = #rows > 0 and table.concat(rows) or "No matching declarations; try grep\n", summary = "outline", is_error = false}
end

function index.execute(args, context)
	local file, filter = args.path, args.filter or ""
	if type(file) ~= "string" or file:find("%z") or not (file:match("%.lua$") or file:match("%.py$") or file:match("%.[ch]$")) then
		return { is_error = true, content = "Expected a .lua, .py, .c or .h path", summary = "invalid path" }
	end
	if type(filter) ~= "string" or #filter > 256 or filter:find("%z") then
		return { is_error = true, content = "Expected a short name filter", summary = "invalid filter" }
	end
	if package.lca_embedded and file:match("%.lua$") and (not context.executor or context.executor == shell) then
		return local_lua(path.resolve(file, context.cwd or "."), filter)
	end
	local command = "python3 -IS -c " .. shell.quote(parser) .. " "
		.. shell.quote(path.resolve(file, context.cwd or ".")) .. " " .. shell.quote(filter)
	local result = (context.executor or shell):run(command, { timeout = 5000 })
	if result.code ~= 0 or result.timed_out then
		return { is_error = true, content = result.timed_out and "Index timed out" or result.output or "Index failed", summary = "index failed" }
	end
	return { content = result.output, summary = "outline", is_error = false }
end

return index
