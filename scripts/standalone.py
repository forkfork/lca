"""Native standalone build. Only the fetch action accesses the network."""
import hashlib
import json
import os
import platform
from pathlib import Path
import shutil
import subprocess
import sys
import tarfile
import zipfile

OUT = Path('build/standalone').resolve()
CACHE = OUT / 'archives'
DEPS = OUT / 'deps'
LOCK = Path(__file__).with_name('dependencies.json')
PACKAGES = json.loads(LOCK.read_text())
LUA = DEPS / PACKAGES['lua']['directory'] / 'src'
SSL = DEPS / PACKAGES['openssl']['directory']
LUV = DEPS / PACKAGES['luv']['directory']
UV = LUV / 'deps/libuv'
JSON = DEPS / PACKAGES['lua-cjson']['directory']
SOURCES = {p['url']: p['sha256'] for p in PACKAGES.values()}
TARGET = platform.system().lower() + '-' + platform.machine().replace('aarch64', 'arm64')
CONFIG = {
    'linux-x86_64': 'linux-x86_64', 'linux-arm64': 'linux-aarch64',
    'darwin-arm64': 'darwin64-arm64', 'darwin-x86_64': 'darwin64-x86_64',
}


def verify(fetch):
    CACHE.mkdir(parents=True, exist_ok=True)
    for url, digest in SOURCES.items():
        archive = CACHE / Path(url).name
        if fetch and not archive.exists():
            tmp = archive.with_suffix('.part')
            subprocess.run(['curl', '-fsSL', '--retry', '2', '--proto', '=https', '-o', tmp, url], check=True)
        else:
            tmp = archive
        if not tmp.exists() or hashlib.sha256(tmp.read_bytes()).hexdigest() != digest:
            raise SystemExit(f'Missing or corrupt {tmp}; remove it and run make standalone-fetch')
        if tmp != archive:
            tmp.replace(archive)
        print('Verified', archive.name, flush=True)


def run(cwd, *args):
    print('Building', cwd.name, args[0], flush=True)
    log = OUT / 'build.log'
    with log.open('w') as f:
        result = subprocess.run(args, cwd=cwd, stdout=f, stderr=subprocess.STDOUT)
    if result.returncode:
        raise SystemExit(log.read_text(errors='replace')[-3000:])


def dependencies():
    stamp = DEPS / '.built'
    compiler = subprocess.check_output(['cc', '--version'])
    key = hashlib.sha256(Path(__file__).read_bytes() + LOCK.read_bytes() + compiler + TARGET.encode()).hexdigest()
    if stamp.exists() and stamp.read_text() == key:
        return
    if DEPS.exists():
        shutil.rmtree(DEPS)
    DEPS.mkdir()
    for url in SOURCES:
        path = CACHE / Path(url).name
        if path.suffix == '.rock':
            with zipfile.ZipFile(path) as z:
                z.extractall(DEPS)
            if not path.name.startswith('luv-'):
                continue
            path = DEPS / (LUV.name + '.tar.gz')
        if hasattr(tarfile, 'data_filter'):
            with tarfile.open(path) as tar:
                tar.extractall(DEPS, filter='data')
        else:  # Debian 12's Python 3.11; only verified archives reach this point.
            subprocess.run(['tar', '-xzf', path, '-C', DEPS, '--no-same-owner'], check=True)
    run(SSL, 'perl', 'Configure', CONFIG[TARGET], 'no-shared', 'no-module', 'no-tests', '--openssldir=/etc/ssl')
    run(SSL, 'make', '-j8', 'build_libs')
    run(LUA, 'make', '-j8', 'liblua.a', 'SYSCFLAGS=-DLUA_USE_POSIX')
    run(UV, 'cmake', '-S', '.', '-B', 'build', '-DLIBUV_BUILD_SHARED=OFF', '-DBUILD_TESTING=OFF', '-DCMAKE_BUILD_TYPE=Release')
    run(UV, 'cmake', '--build', 'build', '-j8', '--target', 'uv_a')
    stamp.write_text(key)


def build():
    if TARGET not in CONFIG:
        raise SystemExit('Unsupported standalone platform: ' + TARGET)
    dependencies()
    from embed import generate
    generate(OUT, LUA, SSL, LUV, JSON, TARGET, PACKAGES)
    run(Path.cwd(), 'cc', '-O2', '-s', '-pthread', '-I', OUT, '-I', LUA, '-I', SSL / 'include',
        '-I', UV / 'include', '-I', LUV / 'deps/lua-compat-5.3/c-api',
        'c/standalone.c', 'c/outline.c', 'c/crypto.c', 'c/tls.c', 'c/file_lock.c', LUV / 'src/luv.c',
        JSON / 'lua_cjson.c', JSON / 'strbuf.c', JSON / 'fpconv.c',
        UV / 'build/libuv.a', LUA / 'liblua.a', SSL / 'libssl.a', SSL / 'libcrypto.a',
        '-lm', '-ldl', *(['-framework', 'CoreFoundation', '-framework', 'CoreServices']
                       if TARGET.startswith('darwin') else []), '-o', OUT / 'lca.new')
    artifact = OUT / os.environ.get('LCA_ARTIFACT_NAME', 'lca')
    (OUT / 'lca.new').replace(artifact)
    print(artifact)


if __name__ == '__main__':
    if sys.argv[1:] == ['fetch']:
        verify(True)
    elif sys.argv[1:] == ['build']:
        verify(False)
        build()
    else:
        raise SystemExit('expected fetch or build')
