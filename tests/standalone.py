"""Smoke the release artifact, not an installed rock or checkout launcher."""
from datetime import UTC, datetime
import fcntl
import json
import os
from pathlib import Path
import pty
import re
import select
import shutil
import subprocess
import sys
import tempfile
import termios
import time


with tempfile.TemporaryDirectory(prefix='lca isolated ') as tmp:
    root = Path(tmp)
    exe = root / 'lca'
    shutil.copy2(sys.argv[1], exe)
    if sys.platform == 'darwin':
        libs = subprocess.check_output(['otool', '-L', exe], text=True).splitlines()[1:]
        assert libs and all(line.strip().startswith(('/usr/lib/', '/System/Library/')) for line in libs), libs
    else:
        dynamic = subprocess.check_output(['readelf', '-d', '-V', exe], text=True)
        needed = set(re.findall(r'NEEDED.*?\[(.*?)\]', dynamic))
        assert needed <= {'libc.so.6', 'libm.so.6', 'libdl.so.2', 'libpthread.so.0', 'librt.so.1',
                          'ld-linux-x86-64.so.2', 'ld-linux-aarch64.so.1'}, needed
        versions = [tuple(map(int, v.split('.'))) for v in re.findall(r'GLIBC_([0-9.]+)', dynamic)]
        if 'LCA_MAX_GLIBC' in os.environ:
            assert max(versions) <= tuple(map(int, os.environ['LCA_MAX_GLIBC'].split('.'))), max(versions)
        print('Highest required glibc:', '.'.join(map(str, max(versions))))
    env = {'HOME': tmp, 'PATH': str(root / 'empty'), 'TERM': 'xterm-256color'}
    def output(*args):
        return subprocess.check_output([exe, *args], cwd=root, env=env, timeout=5, text=True)

    info = json.loads(output('--build-info'))
    assert info['target'] in output('--version') and info['dependencies']['lua']['version'] in output('doctor')
    source = root / 'sample.lua'
    source.write_text('error("must not run")\n--[[\nfunction fake() end\n]]\nlocal function real(\n a, b)\n return function() end\nend\nfunction M:method(x) end\nM.other = function() end\n')
    assert output('--outline-lua', source) == '5-8 real(a, b)\n9 M:method(x)\n10 M.other()\n'
    assert output('--outline-lua', source, 'MeTh') == '9 M:method(x)\n'
    source.write_text('function broken(')
    assert subprocess.run([exe, '--outline-lua', source], cwd=root, env=env, capture_output=True, timeout=5).returncode == 1
    if not info['updates']:
        p = subprocess.run([exe, 'update', '.'], cwd=root, env=env, capture_output=True, timeout=5)
        assert p.returncode == 1 and b'no trusted' in p.stderr, p.stderr
    for args, code in [('help', 0), ('run', 2), ('login --help', 2), ('auth', 2),
                       ('repl --invalid', 2), ('sandbox --help', 0), ('unknown', 2)]:
        p = subprocess.run([exe, *args.split()], cwd=root, env=env, capture_output=True, timeout=5)
        assert p.returncode == code and b'usage:' in (p.stdout + p.stderr).lower(), (args, p.stderr)
    licenses = subprocess.check_output([exe, '--licenses'], cwd=root, env=env, timeout=5)
    assert b'Lua.org' in licenses and b'openssl-' in licenses
    print('PASS isolated CLI, licenses and dynamic dependencies')

    (root / 'credentials.json').write_text('{"access":"fixture","accountId":"fixture"}')
    master, slave = pty.openpty()
    original = termios.tcgetattr(slave)

    def attach_terminal():
        os.setsid()
        fcntl.ioctl(0, termios.TIOCSCTTY, 0)

    try:
        with subprocess.Popen([exe, '--credentials', 'credentials.json'], cwd=root, env=env,
                              preexec_fn=attach_terminal,
                              stdin=slave, stdout=slave, stderr=slave) as proc:
            data = bytearray()
            deadline = time.monotonic() + 8
            sent = False
            try:
                while proc.poll() is None and time.monotonic() < deadline:
                    if select.select([master], [], [], 0.1)[0]:
                        data.extend(os.read(master, 65536))
                        if not sent and b'\x1b[' in data:
                            assert not termios.tcgetattr(slave)[3] & (termios.ICANON | termios.ECHO)
                            os.write(master, b'\x04')
                            sent = True
                assert sent and proc.poll() == 0, data[-1200:]
                assert termios.tcgetattr(slave) == original, 'terminal settings not restored'
                stamp = re.search(rb'build (\d{4}-\d{2}-\d{2})', data)
                assert stamp, data[:500]
                if 'SOURCE_DATE_EPOCH' in os.environ:
                    expected = datetime.fromtimestamp(int(os.environ['SOURCE_DATE_EPOCH']), UTC)
                    assert stamp[1].decode() == expected.date().isoformat(), stamp[1]
            finally:
                if proc.poll() is None:
                    proc.kill()
    finally:
        os.close(master)
        os.close(slave)
    print('PASS isolated TUI startup, build', stamp[1].decode(), 'and Ctrl-D exit')
