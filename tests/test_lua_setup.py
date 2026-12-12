import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest


ROOT = Path(__file__).resolve().parents[1]
CHECK = ROOT / "scripts" / "check-lua-setup.py"


class LuaSetupTest(unittest.TestCase):
    def fixture(self, lua_version="5.5", rocks_version="3.13.0", headers="5.5"):
        temporary = tempfile.TemporaryDirectory()
        root = Path(temporary.name)
        bindir = root / "bin"
        incdir = root / "include" / "lua5.5"
        bindir.mkdir()
        incdir.mkdir(parents=True)
        lua = bindir / "custom-lua"
        lua.write_text(f"#!/bin/sh\nprintf 'Lua {lua_version}'\n")
        lua.chmod(0o755)
        rocks = bindir / "custom-luarocks"
        rocks.write_text(f"#!/bin/sh\nprintf 'LuaRocks {rocks_version}'\n")
        rocks.chmod(0o755)
        major, minor = headers.split(".")
        (incdir / "lua.h").write_text(
            f'#define LUA_VERSION_MAJOR "{major}"\n#define LUA_VERSION_MINOR "{minor}"\n')
        return temporary, lua, rocks, incdir

    def run_check(self, lua, rocks, incdir, *extra):
        return subprocess.run(
            [sys.executable, str(CHECK), "--lua", str(lua), "--luarocks", str(rocks),
             "--lua-incdir", str(incdir), *extra],
            text=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE,
            env={**os.environ, "LUA_INCDIR": ""})

    def test_numeric_component_macros(self):
        temporary, lua, rocks, incdir = self.fixture()
        with temporary:
            (incdir / "lua.h").write_text(
                "#define LUA_VERSION_MAJOR_N 5\n#define LUA_VERSION_MINOR_N 5\n"
                "#define LUA_VERSION_NUM (LUA_VERSION_MAJOR_N * 100 + LUA_VERSION_MINOR_N)\n")
            result = self.run_check(lua, rocks, incdir)
            self.assertEqual(result.returncode, 0, result.stderr)

    def test_accepts_overrides_and_reports_prefix(self):
        temporary, lua, rocks, incdir = self.fixture()
        with temporary:
            result = self.run_check(lua, rocks, incdir, "--print-lua-dir")
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertEqual(result.stdout.strip(), str(lua.parent.parent))
            self.assertEqual(result.stderr, "")

    def test_old_luarocks_failure_reports_every_selection(self):
        temporary, lua, rocks, incdir = self.fixture(rocks_version="3.8.0")
        with temporary:
            result = self.run_check(lua, rocks, incdir)
            self.assertNotEqual(result.returncode, 0)
            self.assertIn("LuaRocks 3.13.0 or newer", result.stderr)
            self.assertIn(f"Lua executable: {lua}", result.stderr)
            self.assertIn("Lua version: 5.5", result.stderr)
            self.assertIn(f"Lua header directory: {incdir}", result.stderr)
            self.assertIn(f"LuaRocks executable: {rocks}", result.stderr)
            self.assertIn("LuaRocks version: 3.8.0", result.stderr)
            self.assertIn("LUAROCKS=/path/to/luarocks", result.stderr)

    def test_missing_headers_has_ubuntu_install_hint(self):
        temporary, lua, rocks, incdir = self.fixture()
        with temporary:
            (incdir / "lua.h").unlink()
            result = self.run_check(lua, rocks, incdir)
            self.assertNotEqual(result.returncode, 0)
            self.assertIn("development headers were not found", result.stderr)
            self.assertIn("liblua5.5-dev", result.stderr)
            self.assertIn(f"Header directories searched: {incdir}", result.stderr)

    def test_missing_tools_explain_how_to_select_luarocks(self):
        with tempfile.TemporaryDirectory() as temporary:
            missing = Path(temporary) / "missing"
            result = self.run_check(missing / "lua", missing / "luarocks",
                                    missing / "include")
            self.assertNotEqual(result.returncode, 0)
            self.assertIn("Install LuaRocks 3.13+", result.stderr)
            self.assertIn("LUAROCKS=/path/to/luarocks", result.stderr)


if __name__ == "__main__":
    unittest.main()
