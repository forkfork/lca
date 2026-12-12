#!/usr/bin/env python3
"""Validate the Lua toolchain used by this checkout."""

import argparse
import os
from pathlib import Path
import re
import shlex
import shutil
import subprocess
import sys


MIN_LUAROCKS = (3, 13, 0)


def command_parts(value):
    try:
        return shlex.split(value)
    except ValueError:
        return [value]


def resolve_command(value):
    parts = command_parts(value)
    if not parts:
        return None, []
    executable = shutil.which(parts[0])
    if executable:
        executable = str(Path(executable).resolve())
    return executable, ([executable] + parts[1:] if executable else parts)


def capture(command):
    try:
        result = subprocess.run(command, text=True, stdout=subprocess.PIPE,
                                stderr=subprocess.STDOUT, timeout=10)
    except (OSError, subprocess.TimeoutExpired):
        return None
    return result.stdout.strip() if result.returncode == 0 else None


def lua_version(command):
    output = capture(command + ["-e", "io.write(_VERSION)"])
    match = re.search(r"Lua\s+(\d+\.\d+)", output or "")
    return match.group(1) if match else None


def luarocks_version(command):
    output = capture(command + ["--version"])
    match = re.search(r"\b(\d+)\.(\d+)(?:\.(\d+))?\b", output or "")
    if not match:
        return None, output
    version = tuple(int(part or 0) for part in match.groups())
    return version, ".".join(str(part) for part in version)


def header_version(path):
    try:
        text = (path / "lua.h").read_text(errors="replace")
    except OSError:
        return None
    numeric = re.search(r"^\s*#\s*define\s+LUA_VERSION_NUM\s+(\d+)", text, re.M)
    if numeric:
        value = int(numeric.group(1))
        return f"{value // 100}.{value % 100}"
    # Lua 5.5 builds LUA_VERSION_NUM from numeric component macros.
    components = dict(re.findall(r"^\s*#\s*define\s+LUA_VERSION_(MAJOR|MINOR)_N\s+(\d+)\b", text, re.M))
    if "MAJOR" in components and "MINOR" in components:
        return f"{components['MAJOR']}.{components['MINOR']}"
    major = re.search(r'^\s*#\s*define\s+LUA_VERSION_MAJOR\s+"(\d+)"', text, re.M)
    minor = re.search(r'^\s*#\s*define\s+LUA_VERSION_MINOR\s+"(\d+)"', text, re.M)
    return f"{major.group(1)}.{minor.group(1)}" if major and minor else None


def candidate_headers(explicit, lua_executable, rocks_command, wanted):
    if explicit:
        return [Path(explicit).expanduser()]
    candidates = []
    if lua_executable:
        prefix = Path(lua_executable).parent.parent
        candidates.extend((prefix / "include" / f"lua{wanted}", prefix / "include"))
    configured = capture(rocks_command + [f"--lua-version={wanted}", "config",
                                          "variables.LUA_INCDIR"])
    if configured and "\n" not in configured:
        candidates.append(Path(configured.strip('"\'')))
    candidates.extend((Path(f"/usr/include/lua{wanted}"),
                       Path(f"/usr/local/include/lua{wanted}")))
    unique = []
    for path in candidates:
        if path not in unique:
            unique.append(path)
    return unique


def inspect(lua, luarocks, wanted, incdir):
    lua_executable, lua_command = resolve_command(lua)
    rocks_executable, rocks_command = resolve_command(luarocks)
    detected_lua = lua_version(lua_command) if lua_executable else None
    detected_rocks, rocks_display = (luarocks_version(rocks_command)
                                      if rocks_executable else (None, None))
    headers = candidate_headers(incdir, lua_executable, rocks_command, wanted)
    selected_header = next((path for path in headers if (path / "lua.h").is_file()), None)
    detected_header = header_version(selected_header) if selected_header else None
    return {
        "lua_executable": lua_executable,
        "lua_command": lua_command,
        "lua_version": detected_lua,
        "lua_dir": str(Path(lua_executable).parent.parent) if lua_executable else None,
        "rocks_executable": rocks_executable,
        "rocks_version": detected_rocks,
        "rocks_display": rocks_display,
        "header": selected_header,
        "header_version": detected_header,
        "searched_headers": headers,
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--lua", default=os.environ.get("LUA", "lua5.5"))
    parser.add_argument("--luarocks", default=os.environ.get("LUAROCKS", "luarocks"))
    parser.add_argument("--lua-version", default="5.5")
    parser.add_argument("--lua-incdir", default=os.environ.get("LUA_INCDIR"))
    parser.add_argument("--print-lua-dir", action="store_true")
    args = parser.parse_args()
    found = inspect(args.lua, args.luarocks, args.lua_version, args.lua_incdir)

    problems = []
    if not found["lua_executable"]:
        problems.append(f"Lua executable {args.lua!r} was not found")
    elif found["lua_version"] != args.lua_version:
        problems.append(f"Lua {args.lua_version} is required")
    if not found["rocks_executable"]:
        problems.append(f"LuaRocks executable {args.luarocks!r} was not found")
    elif found["rocks_version"] is None:
        problems.append("the LuaRocks version could not be determined")
    elif found["rocks_version"] < MIN_LUAROCKS:
        problems.append("LuaRocks 3.13.0 or newer is required for Lua 5.5")
    if not found["header"]:
        problems.append(f"Lua {args.lua_version} development headers were not found")
    elif found["header_version"] != args.lua_version:
        problems.append(f"the selected headers are for Lua {found['header_version'] or 'an unknown version'}, not {args.lua_version}")

    if problems:
        print("error: Lua setup is not ready:", file=sys.stderr)
        for problem in problems:
            print(f"  - {problem}", file=sys.stderr)
        searched = ", ".join(str(path) for path in found["searched_headers"]) or "none"
        print("\nSelected setup:", file=sys.stderr)
        print(f"  Lua executable: {found['lua_executable'] or args.lua}", file=sys.stderr)
        print(f"  Lua version: {found['lua_version'] or 'unknown'}", file=sys.stderr)
        print(f"  Lua header directory: {found['header'] or 'not found'}", file=sys.stderr)
        if not found["header"]:
            print(f"  Header directories searched: {searched}", file=sys.stderr)
        print(f"  LuaRocks executable: {found['rocks_executable'] or args.luarocks}", file=sys.stderr)
        print(f"  LuaRocks version: {found['rocks_display'] or 'unknown'}", file=sys.stderr)
        print("\nOn Ubuntu, install the runtime and headers with:", file=sys.stderr)
        print("  sudo apt install lua5.5 liblua5.5-dev build-essential curl libssl-dev libcrypt-dev", file=sys.stderr)
        if found["rocks_version"] is None or found["rocks_version"] < MIN_LUAROCKS:
            print("Install LuaRocks 3.13+ from an upstream release (see README.md),", file=sys.stderr)
            print("then put it on PATH or set LUAROCKS=/path/to/luarocks.", file=sys.stderr)
        print("For nonstandard installs, set LUA, LUAROCKS, and/or LUA_INCDIR", file=sys.stderr)
        print("on the make command line or in config.local.mk.", file=sys.stderr)
        return 1

    if args.print_lua_dir:
        print(found["lua_dir"])
    return 0


if __name__ == "__main__":
    sys.exit(main())
