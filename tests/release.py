"""Build two disposable releases. Never install or use a real signing key."""
from http.server import BaseHTTPRequestHandler, HTTPServer
import hashlib
import json
import os
from pathlib import Path
import shutil
import ssl
import subprocess
import tempfile
import threading


def run(*args, **kw):
    subprocess.run(args, check=True, timeout=120, **kw)


with tempfile.TemporaryDirectory(prefix='lca update ') as tmp:
    root = Path(tmp)
    private, public = root / 'private', root / 'public'
    run('openssl', 'genpkey', '-algorithm', 'ED25519', '-out', private)
    run('openssl', 'pkey', '-in', private, '-pubout', '-out', public)
    exe = root / 'lca'
    bundle = root / 'bundle'
    # Only disposable builds route GitHub requests to the loopback TLS server.
    class Feed(BaseHTTPRequestHandler):
        redirect = 'https://release-assets.githubusercontent.com/'

        def log_message(self, *args):
            pass

        def do_GET(self):
            name = self.path.split('/')[-1]
            if self.path.startswith('/forkfork/lca/releases/latest/download/'):
                self.send_response(302)
                self.send_header('Location', self.redirect + name)
                self.send_header('Content-Length', '0')
                self.end_headers()
                return
            data = (bundle / 'github' / name).read_bytes()
            self.send_response(200)
            self.send_header('Content-Length', str(len(data)))
            self.end_headers()
            self.wfile.write(data)

    cert = root / 'cert.pem'
    run('openssl', 'req', '-x509', '-newkey', 'rsa:2048', '-nodes', '-days', '1',
        '-subj', '/CN=localhost', '-addext', 'subjectAltName=IP:127.0.0.1',
        '-keyout', root / 'tls.key', '-out', cert, stderr=subprocess.DEVNULL)
    tls = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
    tls.load_cert_chain(cert, root / 'tls.key')
    server = HTTPServer(('127.0.0.1', 0), Feed)
    server.socket = tls.wrap_socket(server.socket, server_side=True)
    threading.Thread(target=server.serve_forever, daemon=True).start()
    tree = root / 'tree'
    (tree / 'scripts').mkdir(parents=True)
    for name in ('bin', 'lua', 'c', 'build', 'licenses', 'LICENSE', 'lca-dev-1.rockspec'):
        (tree / name).symlink_to(Path(name).resolve())
    for path in Path('scripts').glob('*'):
        if path.name != 'embedded.lua':
            (tree / path).symlink_to(path.resolve())
    bootstrap = Path('scripts/embedded.lua')
    (tree / bootstrap).write_text(f'''
local http = require('agent.net.http_transport')
local request = http.request
http.request = function(opts)
    opts.host, opts.port, opts.cafile = '127.0.0.1', {server.server_port}, [[{cert}]]
    return request(opts)
end
''' + bootstrap.read_text())
    artifact = Path('build/standalone') / ('test-release-' + str(os.getpid()))
    try:
        for seq in ('1', '2'):
            env = dict(os.environ, LCA_UPDATE_PUBLIC_KEY=str(public), LCA_RELEASE_SEQUENCE=seq,
                       LCA_ARTIFACT_NAME=artifact.name)
            run('python3', 'scripts/standalone.py', 'build', env=env, cwd=tree)
            if seq == '1':
                shutil.copy2(artifact, exe)
        run('python3', 'scripts/sign-release.py', artifact, private, bundle)
        # A non-executable fixture ensures cross-signing never runs the input.
        info = json.loads(subprocess.check_output([artifact, '--build-info']))
        info['target'] = 'linux-arm64'
        arm = root / 'arm'
        arm.write_bytes(b'\x7fELF\x02\x01' + bytes(12) + b'\xb7\x00return ' +
                        json.dumps(json.dumps(info, sort_keys=True)).encode())
        receipt = root / 'build-info.json'
        record = dict(info=info, sha256=hashlib.sha256(arm.read_bytes()).hexdigest())
        receipt.write_text(json.dumps(record))
        signed = root / 'signed-arm'
        sign = ['python3', 'scripts/sign-release.py', arm, private, signed, '--arm64-info', receipt]
        run(*sign)
        assert (signed / 'github/lca-linux-arm64').read_bytes() == arm.read_bytes()
        run('openssl', 'pkeyutl', '-verify', '-pubin', '-inkey', public, '-rawin',
            '-in', signed / 'manifest.json', '-sigfile', signed / 'manifest.sig')
        info['sequence'] += 1
        receipt.write_text(json.dumps(record))
        p = subprocess.run(sign, capture_output=True, timeout=10)
        assert p.returncode and b'metadata mismatch' in p.stderr, p.stderr
        arm.write_bytes(arm.read_bytes() + b'!')
        p = subprocess.run(sign, capture_output=True, timeout=10)
        assert p.returncode and b'checksum mismatch' in p.stderr, p.stderr
        print('PASS ARM64 cross-signing and receipt mismatch rejection')
        before = exe.read_bytes()
        Feed.redirect = 'https://example.org/'
        p = subprocess.run([exe, 'update'], capture_output=True, timeout=10)
        assert p.returncode == 1 and b'untrusted release redirect' in p.stderr, p.stderr
        Feed.redirect = 'https://release-assets.githubusercontent.com/'
        run(exe, 'update', '--check')
        sig = next((bundle / 'github').glob('*.sig'))
        saved = sig.read_bytes()
        sig.write_bytes(bytes(64))
        p = subprocess.run([exe, 'update'], capture_output=True, timeout=10)
        assert p.returncode == 1 and b'invalid release signature' in p.stderr, p.stderr
        sig.write_bytes(saved)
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
        run(exe, 'update')
        assert exe.read_bytes() == artifact.read_bytes()
        run(exe, 'update', '--check')
        run(exe, 'rollback')
        assert exe.read_bytes() == before
        print('PASS offline and HTTPS updates, redirect/tamper/replay rejection and rollback')
    finally:
        server.shutdown()
        server.server_close()
        artifact.unlink(missing_ok=True)
