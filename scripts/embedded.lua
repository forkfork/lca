-- No filesystem searchers, even when a checkout script adjusts package.path.
package.searchers = { package.searchers[1] }
package.path, package.cpath = "", ""
package.lca_embedded = true

if arg[1] == "--lca-supervisor" then
	if #arg ~= 3 or not arg[3]:match("^job_%d+$") then os.exit(2) end
	return require("agent.job_supervisor").main({ arg[2], arg[3] })
elseif arg[1] == "--licenses" then
	io.write((require("lca.licenses")))
	return
elseif arg[1] == "--build-info" then
	print((require("lca.build_info")))
	return
elseif arg[1] == "--version" or arg[1] == "doctor" then
	local info = require("cjson").decode((require("lca.build_info")))
	print(("LCA %s · build %s · %s · release %d"):format(info.version, info.date, info.target, info.sequence))
	if arg[1] == "doctor" then
		local uv = require("luv")
		print("Executable: " .. uv.exepath())
		print("Terminal: " .. tostring(uv.guess_handle(0)))
		print("Signed updates: " .. (info.updates and "configured" or "disabled"))
		for _, name in ipairs({"lua", "luv", "openssl", "lua-cjson"}) do
			print(name .. ": " .. info.dependencies[name].version)
		end
		print("libuv: " .. uv.version_string())
		print(require("agent.runtime_inventory").section())
	end
	return
elseif arg[1] == "update" or arg[1] == "rollback" or arg[1] == "--lca-check-release" then
	local ok, err = pcall(require("lca.update"), arg)
	if not ok then io.stderr:write("lca: ", tostring(err), "\n"); os.exit(1) end
	return
elseif arg[1] == "--outline-lua" and arg[2] and arg[2]:match("%.lua$") then
	local result = require("agent.tools.index").execute({path=arg[2], filter=arg[3]}, {cwd=require("luv").cwd()})
	io.write(result.content)
	os.exit(result.is_error and 1 or 0)
end
return require("lca.main")
