"""Sign a trusted native build with an externally managed Ed25519 key."""
import hashlib
import json
from pathlib import Path
import subprocess
import sys

if len(sys.argv) != 4:
    raise SystemExit('usage: sign-release.py EXECUTABLE PRIVATE_KEY NEW_DIRECTORY')
exe, key, out = map(Path, sys.argv[1:])
info = json.loads(subprocess.check_output([exe.resolve(), '--build-info']))
if not info['updates'] or not info['sequence']:
    raise SystemExit('Build with a public key and a positive release sequence')
public = subprocess.check_output(['openssl', 'pkey', '-in', key, '-pubout'])
if hashlib.sha256(public).hexdigest() != info['update_key_sha256']:
    raise SystemExit('Signing key does not match embedded update key')
out.mkdir()
data = exe.read_bytes()
(out / 'lca').write_bytes(data)
manifest = out / 'manifest.json'
release = {k: info[k] for k in ('product', 'target', 'sequence', 'version', 'date')}
release['sha256'] = hashlib.sha256(data).hexdigest()
manifest.write_text(json.dumps(release, sort_keys=True) + '\n')
# https://docs.openssl.org/3.5/man1/openssl-pkeyutl/
subprocess.run(['openssl', 'pkeyutl', '-sign', '-rawin', '-inkey', key,
                '-in', manifest, '-out', out / 'manifest.sig'], check=True)
assets = out / 'github'
assets.mkdir()
for name in ('manifest.json', 'manifest.sig', 'lca'):
    suffix = '' if name == 'lca' else '.' + name
    (assets / ('lca-' + info['target'] + suffix)).write_bytes((out / name).read_bytes())
