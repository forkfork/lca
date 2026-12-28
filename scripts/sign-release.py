"""Sign a trusted native or Pi build with an externally managed Ed25519 key."""
import argparse
import hashlib
import json
from pathlib import Path
import subprocess
from arm_release import verify_arm

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument('executable', type=Path)
parser.add_argument('private_key', type=Path)
parser.add_argument('new_directory', type=Path)
parser.add_argument('--arm64-info', type=Path, help='trusted build-info.json from make release-arm64')
args = parser.parse_args()
exe, key, out = args.executable, args.private_key, args.new_directory
data = exe.read_bytes()
if args.arm64_info:
    info = verify_arm(data, json.loads(args.arm64_info.read_text()))
else:
    info = json.loads(subprocess.check_output([exe.resolve(), '--build-info']))
if not info['updates'] or not info['sequence']:
    raise SystemExit('Build with a public key and a positive release sequence')
public = subprocess.check_output(['openssl', 'pkey', '-in', key, '-pubout'])
if hashlib.sha256(public).hexdigest() != info['update_key_sha256']:
    raise SystemExit('Signing key does not match embedded update key')
out.mkdir()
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
