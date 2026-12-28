import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest


SCRIPT = Path(__file__).resolve().parents[2] / 'scripts/inspect-trace.py'


def records(items, trace='trace-A'):
    return [dict(version=2, sequence=i + 1, trace_id=trace, turn_id=1,
                 event=kind, data=data) for i, (kind, data) in enumerate(items)]


class InspectTraceTests(unittest.TestCase):
    def invoke(self, rows, *args, tail='', latest=False):
        with tempfile.TemporaryDirectory() as directory:
            state = Path(directory)
            logs = state / 'lca/logs'
            logs.mkdir(parents=True)
            path = logs / 'test.log.jsonl'
            path.write_text(''.join(json.dumps(r) + '\n' for r in rows) + tail)
            (logs / 'latest').write_text(str(logs / 'test.log') + '\n')
            return subprocess.run(
                [sys.executable, str(SCRIPT), *([] if latest else [str(path)]), *args],
                env=dict(os.environ, XDG_STATE_HOME=directory),
                capture_output=True, text=True, timeout=10)

    def test_reports_requested_and_executed_batch_difference(self):
        rows = records([
            ('log_open', {}),
            ('model_request', dict(model_call_id='1:1', model='test', system_prompt='test',
                                   messages=[{'role': 'user', 'text': 'inspect'}])),
            ('model_response', dict(model_call_id='1:1', response={'_native_tool_calls': [
                {'name': 'read', 'args': {}}, {'name': 'find', 'args': {}}]})),
            ('tool_batch', dict(model_call_id='1:1', calls=[{'name': 'read', 'runtime_call_id': 'a'}])),
        ])
        result = self.invoke(rows)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn('native tools requested=2 in_batch=1', result.stdout)

    def test_cache_compares_before_filtering_and_redacts_bodies(self):
        items = [('log_open', {}), ('turn_start', {'session_id': 'one'})]
        for index in range(1, 4):
            call = f'1:{index}'
            body = dict(prompt_cache_key='PRIVATE_KEY', tools=[], instructions='PRIVATE_PROMPT',
                        service_tier='priority', input=['secret'] * index)
            if index == 3:
                body.update(prompt_cache_key='other', input=['changed'])
            usage = dict(prompt_tokens=100 * index, cached_tokens=50, cache_available=index != 3,
                         raw_usage={'attribution': {'request_fields': {'tools': {'cached_tokens': 20}}}})
            items.extend([
                ('model_request', dict(model_call_id=call, session_id='one', model='test', messages=[])),
                ('transport_request', dict(model_call_id=call, payload={'body': json.dumps(body)})),
                ('model_response', dict(model_call_id=call, response={'text': 'done', '_usage': usage,
                                                                      '_transport_reused': True})),
            ])
        result = self.invoke(records(items), '--cache', '--call', '1:2')
        self.assertEqual(result.returncode, 0, result.stderr)
        for field in ('cached=50/200 (25.0%)', 'uncached=150', 'previous_input=100',
                      'key=same', 'input_prefix=same', 'tools_cached=20', 'tier=priority', 'connection=reused'):
            self.assertIn(field, result.stdout)
        self.assertNotIn('PRIVATE', result.stdout)
        self.assertNotIn('secret', result.stdout)
        last = self.invoke(records(items), '--cache', '--limit', '1')
        self.assertIn('cached=unknown', last.stdout)
        self.assertIn('key=changed', last.stdout)
        self.assertIn('input_prefix=changed', last.stdout)
        self.assertNotIn('cache cached=', self.invoke(records(items)).stdout)

    def test_job_observations_and_wait_metrics(self):
        active = dict(id='job_1', status='running')
        failed = dict(id='job_2', status='exited', exit_code=3)
        items = [('log_open', {}), ('tool_result', dict(name='run', result=dict(job=active))),
                 ('job_observation', dict(source='turn_end', job=active))]
        for i, size in enumerate([0, 0, 42]):
            tool = dict(name='wait', call_id=str(i), duration_ms=20)
            items.append(('tool_event', dict(event=tool)))
            items.append(('tool_result', dict(name='wait', call_id=str(i),
                                              result=dict(job=active, output_bytes=size))))
        items.extend([('tool_result', dict(name='run', result=dict(job=dict(id='job_2', status='starting')))),
                      ('job_observation', dict(source='notice', job=failed))])
        rows = records(items)
        result = self.invoke(rows, '--jobs')
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn('1 started without wait | 1 failed without terminal wait', result.stdout)
        self.assertIn('waits=3 time=60ms unchanged=1/2 active_turn_ends=1', result.stdout)
        self.assertIn('exit 3 via=notice', result.stdout)
        self.assertIn('job job_2 exit 3', self.invoke(rows, '--failures').stdout)
        self.assertNotIn('job_1', self.invoke(rows, '--jobs', '--limit', '1').stdout)

    def test_wait_job_outcomes_are_separate_from_tool_errors(self):
        jobs = [dict(status='exited', exit_code=2), dict(status='timed_out'),
                dict(status='exited', signal=9), dict(status='stopped', signal=15),
                dict(status='exited', exit_code=0), dict(status='running'), {}]
        rows = records([('log_open', {})] + [
            ('tool_result', dict(model_call_id=f'1:{i}', name='wait',
                                 result=dict(is_error=False, job=dict(id=f'job_{i}', **job),
                                             content='exit 99')))
            for i, job in enumerate(jobs, 1)])
        output = self.invoke(rows, '--failures').stdout
        self.assertIn('0 explicitly failed; 3 failed job observation(s)', output)
        for label in ('job_1 exit 2', 'job_2 timed_out', 'job_3 signal 9'):
            self.assertIn(label, output)
        self.assertIn('0 failed job observation(s)', self.invoke(
            rows, '--failures', '--call', '1:4').stdout)

    def test_actual_errors_not_quoted_errors_and_latest_resolution(self):
        rows = records([
            ('log_open', {}),
            ('tool_result', dict(model_call_id='1:1', call_id='ok', name='grep',
                                 result=dict(is_error=False, content='SyntaxError: quoted failure'))),
            ('tool_event', dict(event=dict(call_id='bad', result=dict(is_error=True)))),
            ('tool_result', dict(model_call_id='1:2', call_id='bad', name='apply_patch',
                                 result=dict(is_error=True, content='BROKEN STRING ' + 'x' * 1000))),
            ('tool_result', dict(model_call_id='1:3', call_id='retry', name='apply_patch',
                                 result=dict(is_error=False, content='Patched'))),
        ])
        result = self.invoke(rows, '--failures', latest=True)
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn('3 matching tool result record(s), 1 explicitly failed', result.stdout)
        self.assertIn('trace-A/1:2 @line 4 turn=1 tool apply_patch tool_call=bad', result.stdout)
        self.assertIn('BROKEN STRING', result.stdout)
        self.assertNotIn('quoted failure', result.stdout)
        self.assertNotIn('x' * 501, result.stdout)
        self.assertEqual(result.stdout.count('tool_call=bad'), 1)

    def test_model_and_turn_errors_without_a_complete_model_request(self):
        rows = records([
            ('log_open', {}),
            ('model_error', dict(model_call_id='1:1', error='provider unavailable')),
            ('turn_end', dict(status='error', error='turn aborted')),
        ])
        result = self.invoke(rows, '--failures', '--limit', '1')
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn('2 total failure record(s)', result.stdout)
        self.assertIn('turn aborted', result.stdout)
        self.assertNotIn('provider unavailable', result.stdout)
        self.assertIn('1 earlier failure records omitted', result.stdout)
        filtered = self.invoke(rows, '--failures', '--call', '1:1')
        self.assertIn('provider unavailable', filtered.stdout)
        self.assertNotIn('turn aborted', filtered.stdout)

    def test_appended_runs_and_full_call_filter(self):
        items = [('log_open', {}), ('model_error', dict(model_call_id='1:1', error='failed'))]
        result = self.invoke(records(items) + records(items, 'trace-B'),
                             '--failures', '--call', 'trace-B/1:1')
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn('trace-B/1:1 @line 4', result.stdout)
        self.assertNotIn('trace-A/1:1', result.stdout)

    def test_incomplete_and_corrupt_trace_does_not_claim_success(self):
        rows = records([('log_open', {}), ('tool_batch', dict(calls=[dict(name='run')]))])
        rows[-1]['sequence'] = 3
        result = self.invoke(rows, '--failures', tail='{"version":2')
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn('1 file issue(s) | 1 run integrity issue(s)', result.stdout)
        self.assertIn('0 matching tool result record(s)', result.stdout)
        self.assertIn('does not prove the run succeeded', result.stdout)

    def test_default_view_and_missing_file_diagnostic(self):
        result = self.invoke(records([('log_open', {})]))
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn('0 matching model call(s)', result.stdout)
        with tempfile.TemporaryDirectory() as directory:
            missing = subprocess.run([sys.executable, str(SCRIPT), '--failures'],
                                     env=dict(os.environ, XDG_STATE_HOME=directory),
                                     capture_output=True, text=True, timeout=10)
        self.assertEqual(missing.returncode, 2)
        self.assertIn('supply an explicit .log.jsonl path', missing.stderr)
        self.assertNotIn('Traceback', missing.stderr)


if __name__ == '__main__':
    unittest.main()
