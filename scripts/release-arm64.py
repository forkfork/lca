"""Build the tagged main commit on the Pi; never send signing credentials."""
import hashlib
import json
import os
from pathlib import Path
import re
import shlex
import subprocess
import tempfile

from arm_release import verify_arm


REMOTE = r'''
set -eu
cd "$HOME/git/lca"
[ "$(uname -sm)" = 'Linux aarch64' ] || { echo 'Expected Linux ARM64' >&2; exit 1; }
clean() {
    [ "$(git branch --show-current)" = main ] && [ -z "$(git status --porcelain)" ] || {
        echo 'Pi checkout must be clean and on main' >&2; exit 1;
    }
}
clean
git fetch origin main
[ "$(git rev-parse FETCH_HEAD)" = "$1" ] || { echo 'Push the tagged commit to main first' >&2; exit 1; }
git merge --ff-only "$1" >&2
[ "$(git rev-parse HEAD)" = "$1" ] || { echo 'Pi is ahead of the requested release' >&2; exit 1; }
export LCA_REVISION="$2" LCA_RELEASE_SEQUENCE="$3" SOURCE_DATE_EPOCH="$4"
export LCA_MAX_GLIBC=2.36 LCA_UPDATE_PUBLIC_KEY=scripts/release-public.pem
unset LCA_ARTIFACT_NAME
make standalone-fetch >&2
make standalone-test >&2
clean
[ "$(git rev-parse HEAD)" = "$1" ]
sha256sum build/standalone/lca
build/standalone/lca --build-info
'''


def git(*args):
    return subprocess.check_output(['git', *args], text=True).strip()


def main():
    sequence = os.environ.get('LCA_RELEASE_SEQUENCE', '')
    if not re.fullmatch(r'[1-9][0-9]{0,9}', sequence) or int(sequence) >= 2**31:
        raise SystemExit('Set LCA_RELEASE_SEQUENCE to a positive release number below 2^31')
    if git('status', '--porcelain', '--untracked-files=no'):
        raise SystemExit('Commit tracked changes before building a release')
    commit = git('rev-parse', 'HEAD')
    version = git('describe', '--tags', '--exact-match', commit)
    if not re.fullmatch(r'v[0-9]+\.[0-9]+\.[0-9]+(?:-[A-Za-z0-9.-]+)?', version):
        raise SystemExit('Expected a release tag such as v0.1.21')
    epoch = os.environ.get('SOURCE_DATE_EPOCH') or git('show', '-s', '--format=%ct', commit)
    dest = Path('build/standalone') / version / 'arm64'
    if dest.exists():
        raise SystemExit(f'Refusing to replace {dest}')
    dest.parent.mkdir(parents=True, exist_ok=True)
    print(f'Building {version} ({commit}) on pi', flush=True)
    command = shlex.join(['sh', '-s', '--', commit, version, sequence, epoch])
    options = ['-o', 'BatchMode=yes', '-o', 'ConnectTimeout=10']
    result = subprocess.run(['ssh', *options, 'pi', command], input=REMOTE,
                            stdout=subprocess.PIPE, text=True, check=True)
    checksum, raw = result.stdout.split('\n', 1)
    receipt = dict(commit=commit, sha256=checksum.split()[0], info=json.loads(raw))
    with tempfile.TemporaryDirectory(dir=dest.parent) as tmp:
        stage = Path(tmp)
        exe = stage / 'lca-linux-arm64'
        subprocess.run(['scp', *options, 'pi:git/lca/build/standalone/lca', exe], check=True)
        info = verify_arm(exe.read_bytes(), receipt)
        key = hashlib.sha256(Path('scripts/release-public.pem').read_bytes()).hexdigest()
        if (info['version'], info['sequence'], info['update_key_sha256']) != (version, int(sequence), key):
            raise SystemExit('ARM64 release version, sequence or public key mismatch')
        (stage / 'build-info.json').write_text(json.dumps(receipt, sort_keys=True) + '\n')
        stage.rename(dest)
    print(f"Verified {dest / exe.name}  SHA-256 {receipt['sha256']}")


if __name__ == '__main__':
    main()
