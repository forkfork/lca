"""Generate a preload registry with readable Lua traceback paths."""
from datetime import UTC, datetime
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess


def revision():
    if not shutil.which('git'):
        return 'unknown'
    result = subprocess.run(['git', 'describe', '--always', '--dirty', '--tags'],
                            capture_output=True, text=True)
    return result.stdout.strip() or 'unknown'


def generate(out, lua, ssl, luv, cjson, target, packages):
    epoch = os.environ.get('SOURCE_DATE_EPOCH')
    built = datetime.now(UTC) if epoch is None else datetime.fromtimestamp(int(epoch), UTC)
    sequence = int(os.environ.get('LCA_RELEASE_SEQUENCE', '0'))
    if not 0 <= sequence < 2**31:
        raise SystemExit('Invalid release sequence')
    public = os.environ.get('LCA_UPDATE_PUBLIC_KEY', 'scripts/release-public.pem')
    key = Path(public).read_text() if public else ''
    if public and not re.fullmatch(r'-----BEGIN PUBLIC KEY-----\n[A-Za-z0-9+/=\n]+-----END PUBLIC KEY-----\s*', key):
        raise SystemExit('Expected a PEM public key')
    info = dict(product='lca', version=os.environ.get('LCA_REVISION') or revision(),
                date=built.date().isoformat(), target=target, sequence=sequence,
                dependencies=packages, updates=bool(key),
                update_key_sha256=hashlib.sha256(key.encode()).hexdigest() if key else None)
    modules = {
        'lca.bootstrap': 'scripts/embedded.lua',
        'lca.update': 'scripts/update.lua',
        'lca.feed': 'scripts/feed.lua',
        'lca.main': 'bin/lca',
        'lca.command.repl': 'bin/repl.lua',
        'lca.command.run': 'bin/agent.lua',
        'lca.command.auth': 'scripts/auth.lua',
        'lca.command.login': 'scripts/login.lua',
    }
    # Use the same public module names and init.lua aliases as the rock.
    spec = Path('lca-dev-1.rockspec').read_text()
    modules.update(re.findall(r'\["([\w.]+)"\]\s*=\s*"(lua/[^"]+\.lua)"', spec))
    licenses = [Path('LICENSE'), Path('licenses/OPENAI_AGENTS_LICENSE'), ssl / 'LICENSE.txt',
                luv / 'LICENSE.txt', luv / 'deps/libuv/LICENSE', luv / 'deps/libuv/LICENSE-extra',
                luv / 'deps/lua-compat-5.3/LICENSE', cjson / 'LICENSE']
    notices = ''.join(f'\n--- {p.relative_to(out / "deps") if p.is_absolute() else p} ---\n{p.read_text()}\n'
                      for p in licenses)
    header = (lua / 'lua.h').read_text()
    notices += '\n--- Lua ---\n' + header[header.rindex('* Copyright (C)'):header.rindex('*/')] + '\n'

    with (out / 'embedded.h').open('w') as f:
        def entry(name, path, text):
            values = [json.dumps(s, ensure_ascii=False) for s in (name, '@' + path, text)]
            print('    {' + ', '.join(values) + '},', file=f)

        print('static const struct source sources[] = {', file=f)
        for name, path in sorted(modules.items()):
            text = Path(path).read_text()
            if text.startswith('#!'):
                text = text[text.index('\n'):]
            entry(name, path, text)
        entry('lca.build_date', 'build_date', 'return ' + json.dumps(built.date().isoformat()))
        entry('lca.build_info', 'build_info', 'return ' + json.dumps(json.dumps(info, sort_keys=True)))
        entry('lca.update_key', 'update_key', 'return ' + json.dumps(key))
        entry('lca.licenses', 'licenses', 'return ' + json.dumps(notices, ensure_ascii=False))
        print('    {NULL, NULL, NULL}\n};', file=f)
