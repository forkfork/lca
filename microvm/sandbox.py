"""One remote coding turn. Only reviewed workspace bytes can cross back."""
import base64
import difflib
import hashlib
import io
import json
import os
from pathlib import Path
import re
import shlex
import tarfile
import time

from reconcile import Conflict, apply, merge, pack, unpack, value
from workspace import EXCLUDED, git


def runtime_sources(root):
    """Resolve only the agent modules in this installation's rockspec."""
    lua = root / 'lua'
    if not lua.is_dir():
        lua = root.parents[4] / 'share/lua/5.5'
    spec = (root / 'lca-dev-1.rockspec').read_text()
    names = re.findall(r'"lua/(agent/[a-zA-Z0-9_/]+\.lua)"', spec)
    sources = {'lua/' + name: lua / name for name in names}
    sources['c/file_lock.c'] = root / 'c/file_lock.c'
    if 'lua/agent/core.lua' not in sources or 'lua/agent/session.lua' not in sources:
        raise RuntimeError('Missing sandbox runtime sources. Reinstall LCA.')
    for path in sources.values():
        if path.is_symlink() or not path.is_file() or not (
                path.resolve().is_relative_to(lua.resolve()) or path == root / 'c/file_lock.c'):
            raise RuntimeError('Invalid sandbox runtime source: ' + str(path))
    return sources


def prepare_runtime(link, directory, model):
    # The cached image can predate the host's selected model or prompt layout.
    sources = runtime_sources(Path(__file__).resolve().parents[1])
    manifest = json.loads(link.get('/opt/lca-microvm/source-manifest.json'))['sha256']
    prefix = ''
    if any(manifest.get(name) != hashlib.sha256(path.read_bytes()).hexdigest()
           for name, path in sources.items()):
        print('Updating the agent inside this disposable VM…', flush=True)
        bundle = io.BytesIO()
        with tarfile.open(fileobj=bundle, mode='w:gz') as archive:
            for name, path in sources.items():
                archive.add(path, arcname=name, recursive=False)
        runtime = directory + '/runtime'
        link.put(directory + '/runtime.tgz', bundle.getvalue())
        link.command('mkdir -p ' + shlex.quote(runtime) + ' && (cd ' + shlex.quote(runtime) +
                     ' && tar xzf ../runtime.tgz && gcc -shared -fPIC -I/usr/local/include'
                     ' -I/usr/include/lua5.5 c/file_lock.c -o lua/agent/file_lock.so)')
        prefix = ('env LUA_PATH=' + shlex.quote(runtime + '/lua/?.lua;' + runtime + '/lua/?/init.lua;') + '"${LUA_PATH:-;}"'
                  + ' LUA_CPATH=' + shlex.quote(runtime + '/lua/?.so;') + '"${LUA_CPATH:-;}" ')
    probe = ('require("agent.core");require("agent.jobs");'
             'require("agent.session").create({model=' + json.dumps(model) + '})')
    link.command(prefix + 'lua5.5 -e ' + shlex.quote(probe))
    return prefix


def finished(rec, state):
    task = rec['sandbox'].get('id')
    return bool(task and state.get('session_id') == rec['session_id']
                and state.get('completed', {}).get(task) is True
                and not state.get('active') and not state.get('checkpoint_error'))


def export(link, directory, baseline, limit):
    # Run Git only inside the guest. Include baseline files even if newly ignored.
    link.put(directory + '/baseline', b''.join(n.encode() + b'\0' for n in baseline))
    script = r'''set -eo pipefail
cd project
git ls-files -z --cached --others --exclude-standard > ../names
cat ../names ../baseline | sort -zu | while IFS= read -r -d '' path; do
    if [[ -f "$path" || -L "$path" ]]; then printf '%s\0' "$path"; fi
done > ../present
tar --no-recursion --hard-dereference --null -T ../present -czf ../result.tgz
'''
    link.command('cd ' + shlex.quote(directory) + ' && bash -c ' + shlex.quote(script))
    link.command('test "$(stat -c %s ' + shlex.quote(directory + '/result.tgz') + ')" -le ' + str(limit + 1024 * 1024))
    return link.get(directory + '/result.tgz')


def download(cfg, rec, link, state, directory):
    policy = rec['sandbox']
    manifest = json.loads((Path(rec['artifact']) / 'manifest.json').read_text())
    limit = cfg.get('max_transfer_bytes', 100 * 1024 * 1024)
    complete = state['phase'] == 'stopped' and finished(rec, state)
    check = cfg.get('sandbox_verify')
    policy['verified'] = False
    prior = None
    if complete and policy['mode'] == 'auto' and isinstance(check, str) and check.strip():
        prior = export(link, directory, manifest['files'], limit)
        print('Running configured verification inside the MicroVM…', flush=True)
        try:
            link.command('cd ' + shlex.quote(directory + '/project') +
                         ' && timeout 300 bash -c ' + shlex.quote(check) +
                         ' > ../verification.log 2>&1', timeout=320)
            policy['verified'] = True
        except RuntimeError:
            print('Verification failed. Switching to review.')
    blob = export(link, directory, manifest['files'], limit)
    unchanged = False
    if policy['verified']:
        try:
            unchanged = files(io.BytesIO(prior), limit) == files(io.BytesIO(blob), limit)
        except (Conflict, tarfile.TarError):
            unchanged = False
    if policy['verified'] and not unchanged:
        policy['verified'] = False
        print('Verification changed workspace files. Switching to review.')
    dest = Path(rec['checkpoint']).with_suffix('.sandbox.tgz')
    with os.fdopen(os.open(dest, os.O_WRONLY | os.O_CREAT | os.O_TRUNC | os.O_NOFOLLOW, 0o600), 'wb') as out:
        out.write(blob)
        out.flush()
        os.fsync(out.fileno())
    policy['digest'] = hashlib.sha256(blob).hexdigest()
    policy['complete'] = complete
    rec['collected'] = str(dest)
    rec['phase'] = 'sandbox_downloaded'


def files(source, limit):
    # Never extract guest archives, follow links or load guest Git metadata.
    result = {}
    with tarfile.open(fileobj=source, mode='r:*') as archive:
        for member in archive:
            name = member.name
            parts = name.split('/')
            if any(p in ('', '.', '..') or p.lower() == '.git' for p in parts) or not name.isprintable():
                raise Conflict('Invalid sandbox path ' + repr(name))
            if name in EXCLUDED or name.startswith(('.lca/', '.lca-sessions/')):
                continue
            limit -= member.size
            if limit < 0 or member.size < 0 or name in result:
                raise Conflict('Oversized or duplicate sandbox entry')
            if member.issym():
                result[name] = ('120000', member.linkname.encode())
            elif member.isfile():
                result[name] = ('100755' if member.mode & 0o111 else '100644', archive.extractfile(member).read())
            else:
                raise Conflict('Unsupported sandbox entry ' + name)
    return result


def plan(root, rec, limit):
    artifact = Path(rec['artifact'])
    head = json.loads((artifact / 'manifest.json').read_text())['head']
    if git(root, 'rev-parse', 'HEAD').decode().strip() != head:
        raise Conflict('Local HEAD changed. Inspect the downloaded result separately.')
    with (artifact / 'files.tar').open('rb') as source:
        base = files(source, limit)
    blob = Path(rec['collected']).read_bytes()
    policy = rec['sandbox']
    if hashlib.sha256(blob).hexdigest() != policy['digest']:
        raise Conflict('Downloaded sandbox archive changed')
    remote = files(io.BytesIO(blob), limit)
    changes = {}
    auto = policy['mode'] == 'auto' and policy['verified'] and policy['complete']
    for name in sorted(base.keys() | remote.keys()):
        before, after = base.get(name), remote.get(name)
        if before == after:
            continue
        if any(v and v[0] == '120000' for v in (before, after)):
            raise Conflict('Sandbox symlink changes require manual review: ' + name)
        local = value(root, name)
        merged = merge(before, local, after, name)
        if merged == local:
            continue
        if local != before or not merged or merged[0] != '100644' or any(
                v and b'\0' in v[1] for v in (before, after)):
            auto = False
        changes[name] = {'before': pack(local), 'after': pack(merged)}
    index = Path(git(root, 'rev-parse', '--path-format=absolute', '--git-path', 'index').decode().strip())
    encoded = base64.b64encode(index.read_bytes()).decode()
    return dict(head=head, changes=changes, index_before=encoded, index_after=encoded), auto


def preview(changes):
    for name, change in changes.items():
        old, new = unpack(change['before']), unpack(change['after'])
        yield f'{name}  {old[0] if old else "new"} -> {new[0] if new else "deleted"}'
        a, b = [v[1] if v else b'' for v in (old, new)]
        if b'\0' in a + b:
            yield f'Binary file ({len(a)} -> {len(b)} bytes)'
            continue
        lines = [data.decode(errors='backslashreplace').splitlines(keepends=True) for data in (a, b)]
        for line in difflib.unified_diff(*lines, fromfile='a/'+name, tofile='b/'+name):
            yield ''.join(c if c.isprintable() or c == '\t' else repr(c)[1:-1] for c in line.rstrip('\n'))


def finish(cfg, marker, rec, aws, atomic, discard=False):
    root = marker.parent
    checkpoint = Path(rec['checkpoint'])
    transaction = checkpoint.with_suffix('.sandbox-plan.json')
    if rec['phase'] == 'sandbox_downloaded':
        vm = rec['vm']['microvmId']
        if aws(cfg, 'get-microvm', '--microvm-identifier', vm)['state'] != 'TERMINATED':
            aws(cfg, 'terminate-microvm', '--microvm-identifier', vm)
            for _ in range(60):
                if aws(cfg, 'get-microvm', '--microvm-identifier', vm)['state'] == 'TERMINATED':
                    break
                time.sleep(1)
            else:
                raise RuntimeError('Termination unconfirmed. Retry lca local.')
        rec['phase'] = 'sandbox_review'
        atomic(marker, rec)
    if rec['phase'] == 'sandbox_review':
        print('MicroVM terminated. Sandbox result saved at', rec['collected'])
        if not discard:
            try:
                result, auto = plan(root, rec, cfg.get('max_transfer_bytes', 100 * 1024 * 1024))
            except Conflict as error:
                raise RuntimeError(f'{error}\nResolve locally and retry lca local, or use lca local --discard.') from error
            if not rec['sandbox']['complete']:
                print('Task incomplete or failed. Inspect partial results carefully.')
            if result['changes']:
                diff = checkpoint.with_suffix('.sandbox.diff')
                with diff.open('w') as out:
                    for i, line in enumerate(preview(result['changes'])):
                        print(line, file=out)
                        if i < 160:
                            print(line)
                print('Full preview:', diff)
                if not auto:
                    try:
                        choice = input('Type apply to accept, discard to decline, or Enter to review later: ').strip()
                    except EOFError:
                        choice = ''
                    if choice == 'discard':
                        discard = True
                    elif choice != 'apply':
                        print('No changes applied. Run lca local to review again.')
                        return
            else:
                print('No workspace changes.')
            if not discard:
                atomic(transaction, result)
                rec['phase'] = 'sandbox_applying'
                atomic(marker, rec)
    if rec['phase'] == 'sandbox_applying':
        if discard:
            raise RuntimeError('Application already started. Retry lca local.')
        result = json.loads(transaction.read_text())
        if result['changes']:
            apply(root, result)
    elif not (discard and rec['phase'] == 'sandbox_review'):
        raise RuntimeError('Sandbox is not ready to return')
    # Never execute a guest-provided queue or import its session settings.
    rec['phase'] = 'discarded' if discard else 'returned'
    atomic(checkpoint.with_suffix('.completed.json'), rec)
    marker.unlink()
    print('Sandbox changes declined.' if discard else 'Sandbox returned locally. Staging preserved.')
