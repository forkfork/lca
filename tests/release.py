"""Build two disposable releases. Never install or use a real signing key."""
import os
from pathlib import Path
import shutil
import subprocess
import tempfile


def run(*args, **kw):
    subprocess.run(args, check=True, timeout=120, **kw)


with tempfile.TemporaryDirectory(prefix='lca update ') as tmp:
    root = Path(tmp)
    private, public = root / 'private', root / 'public'
    run('openssl', 'genpkey', '-algorithm', 'ED25519', '-out', private)
    run('openssl', 'pkey', '-in', private, '-pubout', '-out', public)
    exe = root / 'lca'
    bundle = root / 'bundle'
    artifact = Path('build/standalone') / ('test-release-' + str(os.getpid()))
    try:
        for seq in ('1', '2'):
            env = dict(os.environ, LCA_UPDATE_PUBLIC_KEY=str(public), LCA_RELEASE_SEQUENCE=seq,
                       LCA_ARTIFACT_NAME=artifact.name)
            run('python3', 'scripts/standalone.py', 'build', env=env)
            if seq == '1':
                shutil.copy2(artifact, exe)
        run('python3', 'scripts/sign-release.py', artifact, private, bundle)
        before = exe.read_bytes()
        run(exe, 'update', '--check', bundle)
        assert exe.read_bytes() == before
        for name, reason in [('manifest.json', 'signature'), ('lca', 'checksum')]:
            path = bundle / name
            saved = path.read_bytes()
            path.write_bytes(saved + b' ')
            p = subprocess.run([exe, 'update', bundle], capture_output=True, timeout=10)
            assert p.returncode == 1 and reason.encode() in p.stderr and exe.read_bytes() == before, p.stderr
            path.write_bytes(saved)
        run(exe, 'update', bundle)
        assert exe.read_bytes() == artifact.read_bytes()
        p = subprocess.run([exe, 'update', bundle], capture_output=True, timeout=10)
        assert p.returncode == 1 and b'not a newer' in p.stderr
        run(exe, 'rollback')
        assert exe.read_bytes() == before
        print('PASS signed update, tamper/replay rejection and rollback')
    finally:
        artifact.unlink(missing_ok=True)
