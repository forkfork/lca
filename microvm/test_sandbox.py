import io
import json
import shutil
import subprocess
import tarfile
from pathlib import Path
from unittest.mock import patch, MagicMock

import handoff
import sandbox
import unittest
import test_handoff
from workspace import snapshot
from reconcile import Conflict


class Guest:
    """Run the actual export and verification shell against a disposable repo."""
    def __init__(self, root):
        self.root = root
        self.state_data = dict(session_id='s', phase='stopped', completed={'initial-1': True})

    def command(self, cmd, timeout=10):
        result = subprocess.run(['bash', '-c', cmd], capture_output=True, timeout=timeout)
        if result.returncode:
            raise RuntimeError(result.stderr.decode())
        return result.stdout

    def get(self, path):
        return Path(path).read_bytes()

    def put(self, path, data):
        Path(path).write_bytes(data)

    def state(self):
        return self.state_data


class SandboxTests(unittest.TestCase):
    git = test_handoff.SnapshotTests.git

    def setUp(self):
        test_handoff.SnapshotTests.setUp(self)
        tmp = Path(self.temp.name)
        self.artifact = tmp/'artifact'
        (self.root/'file').write_text('staged\n')
        self.git('add', 'file')
        (self.root/'file').write_text('working\n')
        snapshot(self.root, self.artifact)
        self.guest = Guest(tmp/'guest')
        self.remote = self.guest.root/'project'
        shutil.copytree(self.root, self.remote)
        (self.remote/'file').write_text('fixed\n')
        (self.remote/'new file').write_text('new\n')
        (self.remote/'.env').write_text('ignored')
        self.marker = self.root/'.lca-handoff.json'
        self.rec = dict(phase='remote', session_id='s', sandbox=dict(id='initial-1', mode='review'),
                        artifact=str(self.artifact), checkpoint=str(tmp/'checkpoint.json'),
                        vm={'microvmId':'vm'})
        handoff.atomic(self.marker, self.rec)
        self.cfg = {}
        conn = self.enterContext(patch('handoff.connection'))
        conn.return_value.__enter__.return_value = self.guest
        self.enterContext(patch('handoff.REMOTE', str(self.guest.root)))
        self.aws = self.enterContext(patch('handoff.aws', side_effect=[
            {'state':'RUNNING'}, {}, {'state':'TERMINATED'}]))

    def finish(self, choice=None, discard=False):
        with patch('builtins.input', return_value=choice, side_effect=AssertionError if choice is None else None):
            handoff.go_local(self.cfg, self.marker, self.rec, discard=discard)

    def test_review_waits_terminates_then_applies_exact_files(self):
        self.finish('')
        self.assertEqual(self.rec['phase'], 'sandbox_review')
        self.assertEqual(self.aws.call_count, 3)
        self.assertEqual((self.root/'file').read_text(), 'working\n')
        self.assertFalse((self.root/'new file').exists())
        self.assertIn('+fixed', Path(self.rec['checkpoint']).with_suffix('.sandbox.diff').read_text())
        self.finish('apply')
        self.assertEqual((self.root/'file').read_text(), 'fixed\n')
        self.assertEqual(self.git('show', ':file'), b'staged\n')
        self.assertEqual((self.root/'new file').read_text(), 'new\n')
        self.assertFalse((self.root/'.env').exists())
        self.assertFalse(self.marker.exists())

    def test_auto_only_on_verified_completion(self):
        self.rec['sandbox']['mode']='auto'
        self.cfg['sandbox_verify']='test "$(cat file)" = fixed'
        self.finish()
        self.assertEqual((self.root/'file').read_text(), 'fixed\n')

    def test_failed_check_requires_review(self):
        self.rec['sandbox']['mode']='auto'
        self.cfg['sandbox_verify']='exit 4'
        self.finish('discard')
        self.assertEqual(self.rec['phase'], 'discarded')
        self.assertEqual((self.root/'file').read_text(), 'working\n')

    def test_check_modifying_sources_requires_review(self):
        self.rec['sandbox']['mode']='auto'
        self.cfg['sandbox_verify']='echo unexpected > file'
        self.finish('discard')
        self.assertEqual((self.root/'file').read_text(),'working\n')

    def test_missing_check_requires_review(self):
        self.rec['sandbox']['mode']='auto'
        self.finish('')
        self.finish(discard=True)
        self.assertFalse(self.marker.exists())
        self.assertFalse((self.root/'new file').exists())

    def test_failed_worker_never_applies_automatically(self):
        self.rec['sandbox']['mode']='auto'
        self.cfg['sandbox_verify']='true'
        self.guest.state_data['phase']='failed'
        self.finish('discard')
        self.assertFalse((self.root/'new file').exists())

    def test_concurrent_edit_pauses_before_writes(self):
        (self.root/'file').write_text('local\n')
        with self.assertRaisesRegex(RuntimeError,'overlapping'):
            self.finish()
        self.assertFalse((self.root/'new file').exists())
        self.assertEqual((self.root/'file').read_text(), 'local\n')
        self.finish(discard=True)

    def test_deletion_requires_review_even_in_auto(self):
        (self.remote/'file').unlink()
        self.rec['sandbox']['mode']='auto'
        self.cfg['sandbox_verify']='true'
        self.finish('discard')
        self.assertTrue((self.root/'file').exists())

    def test_foreground_waits_for_matching_completed_task(self):
        ui = MagicMock(process=None, live_stream=None)
        ui.readline.side_effect=['second task', '/detach']
        states = iter([dict(phase='idle',session_id='s',completed={'other':True}),
                       dict(phase='idle',session_id='s',completed={'initial-1':True})])
        link = MagicMock()
        link._get.side_effect=lambda path: json.dumps(next(states)).encode() if path.endswith('state.json') else b''
        with patch('handoff.Foreground') as fg, patch('handoff.connection') as conn, patch('handoff.time.monotonic',side_effect=[1,2,3,4]):
            fg.return_value.__enter__.return_value=ui
            conn.return_value.__enter__.return_value=link
            self.assertEqual(handoff.fg({},self.marker,self.rec),'local')
            link.put.assert_not_called()

    def test_archive_rejects_metadata_and_escape(self):
        for name in ['.git/config', '../file', '/absolute', 'a/.git/hooks/test']:
            data = io.BytesIO()
            with tarfile.open(fileobj=data,mode='w') as archive:
                archive.addfile(tarfile.TarInfo(name))
            data.seek(0)
            with self.assertRaises(Conflict):
                sandbox.files(data, 100)

    def test_noninteractive_inline_task_waits_on_eof(self):
        ui=MagicMock(process=None,live_stream=None)
        ui.readline.side_effect=['', '/detach']
        states=iter([dict(phase='running',session_id='s',completed={}),
                     dict(phase='idle',session_id='s',completed={'initial-1':True})])
        link=MagicMock()
        link._get.side_effect=lambda path: json.dumps(next(states)).encode() if path.endswith('state.json') else b''
        with patch('handoff.Foreground') as fg, patch('handoff.connection') as conn, patch('handoff.time.monotonic',side_effect=[1,2,3,4]), patch('handoff.sys.stdin.isatty',return_value=False):
            fg.return_value.__enter__.return_value=ui
            conn.return_value.__enter__.return_value=link
            self.assertEqual(handoff.fg({},self.marker,self.rec),'local')

    def test_bare_sandbox_publishes_one_stable_task(self):
        self.rec['sandbox']={'mode':'review','task':''}
        ui=MagicMock(process=None, live_stream=None)
        ui.readline.side_effect=['fix this', '/detach']
        link=MagicMock()
        def read(path):
            if not path.endswith('state.json'):
                return b''
            task=self.rec['sandbox'].get('id')
            return json.dumps(dict(session_id='s',phase='idle',completed={task:True} if task else {})).encode()
        link._get.side_effect=read
        with patch('handoff.Foreground') as fg, patch('handoff.connection') as conn, patch('handoff.time.monotonic',side_effect=[1,2,3,4]):
            fg.return_value.__enter__.return_value=ui
            conn.return_value.__enter__.return_value=link
            self.assertEqual(handoff.fg({},self.marker,self.rec),'local')
        link.put.assert_called_once()
        item=json.loads(link.put.call_args.args[1])
        self.assertEqual(item['text'],'fix this')
        self.assertEqual(item['id'],json.loads(self.marker.read_text())['sandbox']['id'])

    def test_preflight_failure_never_replaces_local_session(self):
        self.rec['phase']='prepared'
        self.rec.pop('vm')
        local=self.root/'.lca-session.json'
        local.write_text('prior session')
        handoff.recover({},self.marker,self.rec)
        self.assertEqual(local.read_text(),'prior session')
        self.assertFalse(self.marker.exists())

    def test_no_local_write_until_termination_confirmed(self):
        self.aws.side_effect=None
        self.aws.return_value={'state':'RUNNING'}
        with patch('sandbox.time.sleep'), self.assertRaisesRegex(RuntimeError,'Termination unconfirmed'):
            self.finish('apply')
        self.assertEqual(self.rec['phase'],'sandbox_downloaded')
        self.assertEqual((self.root/'file').read_text(),'working\n')
        self.aws.return_value={'state':'TERMINATED'}
        self.finish('apply')
        self.assertEqual((self.root/'file').read_text(),'fixed\n')

    def test_cached_image_runs_current_agent_without_model_calls(self):
        manifest=json.dumps({'sha256':{}}).encode()
        with patch.object(self.guest,'get',return_value=manifest):
            prefix=sandbox.prepare_runtime(self.guest,str(self.guest.root),'gpt-6.3-astra')
        script='print(debug.getinfo(require("agent.core").run_session).source)'
        output=self.guest.command(prefix+"lua5.5 -e '"+script+"'")
        self.assertIn(b'/runtime/lua/agent/core.lua',output)
        self.assertFalse((self.guest.root/'runtime/.git').exists())

    def test_review_controller_leaves_no_project_lock(self):
        Path(self.rec['checkpoint']).write_text('{}')
        self.rec['config'] = {}
        handoff.atomic(self.marker, self.rec)
        with patch('sys.argv', ['handoff','local']), patch('handoff.Path.cwd', return_value=self.root), patch('builtins.input', return_value='apply'):
            handoff.main()
        self.assertEqual((self.root/'file').read_text(), 'fixed\n')
        self.assertFalse(Path(str(self.marker)+'.lock').exists())
