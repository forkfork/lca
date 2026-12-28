"""Exercise the install command with a deterministic LuaRocks stand-in."""
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest


INSTALLER = Path(__file__).resolve().parents[1] / 'scripts/local-install.py'
FAKE = '''import json, os
from pathlib import Path
import sys
if 'config' in sys.argv:
    print(json.dumps({'compiler': Path('compiler').read_text(), 'rocks_dir': 'rocks'}))
    sys.exit(0)
rockspec = Path(sys.argv[sys.argv.index('make') + 1])
recipe = rockspec.read_text()
reuse = 'build.modules["agent.crypto"] = nil' in recipe
with Path('calls').open('a') as f:
    f.write(('reuse' if reuse else 'build') + '\\n')
for name in ('crypto', 'file_lock', 'tls'):
    p = Path('agent') / (name + '.so')
    if reuse:
        assert p.is_file()
    else:
        assert not p.exists(), 'old mapped binary must be unlinked first'
        p.parent.mkdir(exist_ok=True)
        p.write_text('native-' + Path('c/crypto.c').read_text())
if Path('fail').exists():
    sys.exit(17)
Path('installed.lua').write_text(Path('source.lua').read_text())
installed = Path('rocks/lca/dev-1') / rockspec.name
installed.parent.mkdir(parents=True, exist_ok=True)
installed.write_text(recipe)
'''


class LocalInstallTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        (self.root / 'c').mkdir()
        self.put('c/crypto.c', 'v1')
        self.put('c/file_lock.c', 'lock')
        self.put('c/tls.c', 'tls')
        self.put('lca-dev-1.rockspec', 'rockspec')
        self.put('compiler', 'gcc')
        self.put('source.lua', 'first')
        self.put('fake.py', FAKE)

    def put(self, name, text):
        (self.root / name).write_text(text)

    def run_install(self, *variables, code=0):
        result = subprocess.run([sys.executable, str(INSTALLER), '--luarocks',
                                 sys.executable + ' fake.py', 'lca-dev-1.rockspec',
                                 *variables], cwd=self.root, text=True,
                                stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
        self.assertEqual(result.returncode, code, result.stdout)
        return (self.root / 'calls').read_text().splitlines()[-1]

    def test_lua_only_install_preserves_native_inode_and_contents(self):
        self.assertEqual(self.run_install(), 'build')
        binary = self.root / 'agent/crypto.so'
        before = binary.stat()
        self.put('source.lua', 'second')
        self.assertEqual(self.run_install(), 'reuse')
        after = binary.stat()
        self.assertEqual((before.st_ino, before.st_mtime_ns),
                         (after.st_ino, after.st_mtime_ns))
        self.assertEqual((self.root / 'installed.lua').read_text(), 'second')
        self.assertEqual((self.root / 'rocks/lca/dev-1/lca-dev-1.rockspec').read_text(),
                         (self.root / 'lca-dev-1.rockspec').read_text())

    def test_native_inputs_and_missing_or_changed_outputs_invalidate(self):
        self.run_install()
        for name, text in [('c/crypto.c', 'v2'), ('c/local.h', 'header'),
                           ('lca-dev-1.rockspec', 'changed'), ('compiler', 'clang'),
                           ('agent/crypto.so', 'damaged')]:
            with self.subTest(name=name):
                self.put(name, text)
                self.assertEqual(self.run_install(), 'build')
                self.assertEqual(self.run_install(), 'reuse')
        (self.root / 'agent/file_lock.so').unlink()
        self.assertEqual(self.run_install(), 'build')
        self.assertEqual(self.run_install('OPENSSL_DIR=/other'), 'build')
        self.assertEqual(self.run_install('OPENSSL_DIR=/other'), 'reuse')

    def test_failed_install_and_corrupt_cache_are_not_reused(self):
        self.run_install()
        self.put('fail', '')
        self.run_install(code=17)
        self.assertFalse((self.root / '.lca/native-build.json').exists())
        (self.root / 'fail').unlink()
        self.assertEqual(self.run_install(), 'build')
        self.put('.lca/native-build.json', 'not json')
        self.assertEqual(self.run_install(), 'build')

    def test_rebuild_leaves_previously_open_inode_untouched(self):
        self.run_install()
        with (self.root / 'agent/crypto.so').open() as loaded:
            inode = os.fstat(loaded.fileno()).st_ino
            self.put('c/crypto.c', 'v2')
            self.assertEqual(self.run_install(), 'build')
            self.assertEqual(loaded.read(), 'native-v1')
            self.assertNotEqual(inode, (self.root / 'agent/crypto.so').stat().st_ino)


if __name__ == '__main__':
    unittest.main()
