#!/usr/bin/env python3
"""Install Lua changes without rebuilding unchanged checkout native libraries."""
import argparse
import fcntl
import hashlib
import json
import os
from pathlib import Path
import shlex
import subprocess
import sys
import tempfile


NATIVE = (Path('agent/crypto.so'), Path('agent/file_lock.so'), Path('agent/tls.so'))


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def install(args):
    command = shlex.split(args.luarocks) + ['--lua-version=' + args.lua_version, '--local']
    env = os.environ.copy()
    env.pop('LCA_REUSE_NATIVE', None)
    config = json.loads(subprocess.check_output(command + ['config', '--json'] + args.variables,
                                                env=env))
    sources = sorted(p for p in Path('c').rglob('*') if p.suffix in ('.c', '.h'))
    inputs = {
        'sources': {str(p): digest(p) for p in sources},
        'rockspec': digest(Path(args.rockspec)),
        'installer': digest(Path(__file__)),
        'command': command + args.variables,
        'config': config,
        'environment': {k: env.get(k) for k in ('PATH', 'CC', 'CFLAGS', 'CPPFLAGS',
                                               'LDFLAGS', 'CPATH', 'LIBRARY_PATH',
                                               'SDKROOT', 'MACOSX_DEPLOYMENT_TARGET')},
    }
    cache = Path('.lca/native-build.json')
    try:
        previous = json.loads(cache.read_text())
    except (OSError, ValueError):
        previous = None
    outputs = {str(p): digest(p) for p in NATIVE if p.is_file()}
    state = {'inputs': inputs, 'outputs': outputs}
    reuse = len(outputs) == len(NATIVE) and previous == state
    # Invalidate before running: failed/partial installs must not bless outputs.
    cache.unlink(missing_ok=True)
    if reuse:
        print('Reusing unchanged native modules', flush=True)
    else:
        print('Rebuilding native modules (inputs or outputs changed)', flush=True)
        # LuaRocks copies build products back into the checkout. Unlink first,
        # leaving any running process's old inode/mapping intact.
        for path in NATIVE:
            path.unlink(missing_ok=True)
    with tempfile.TemporaryDirectory(prefix='lca-local-') as temporary:
        rockspec = Path(args.rockspec)
        if reuse:
            rockspec = Path(temporary) / rockspec.name
            text = Path(args.rockspec).read_text() + '\nbuild.install.lib = build.install.lib or {}\n'
            for path in NATIVE:
                name = str(path.with_suffix('')).replace('/', '.')
                text += f'build.modules["{name}"] = nil\n'
                text += f'build.install.lib["{name}"] = "{path}"\n'
            rockspec.write_text(text)
        result = subprocess.run(command + ['make', str(rockspec)] + args.variables, env=env)
    if result.returncode:
        return result.returncode if result.returncode > 0 else 128 - result.returncode
    if reuse:
        # Do not publish the install-only prebuilt-module recipe: future pack /
        # source builds must retain the original native compilation instructions.
        package, version, revision = Path(args.rockspec).stem.rsplit('-', 2)
        installed = Path(config['rocks_dir']) / package / (version + '-' + revision) / rockspec.name
        installed.write_bytes(Path(args.rockspec).read_bytes())
    state['outputs'] = {str(p): digest(p) for p in NATIVE}
    cache.write_text(json.dumps(state, sort_keys=True) + '\n')
    return 0


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--luarocks', default='luarocks')
    parser.add_argument('--lua-version', default='5.5')
    parser.add_argument('rockspec')
    parser.add_argument('variables', nargs='*')
    args = parser.parse_args()
    Path('.lca').mkdir(exist_ok=True)
    # Serialize cache validation, checkout output replacement, and installation.
    with Path('.lca/native-build.lock').open('a') as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        return install(args)


if __name__ == '__main__':
    sys.exit(main())
