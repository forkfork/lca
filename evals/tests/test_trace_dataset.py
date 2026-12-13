import copy,json,sys,tempfile,unittest
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]))
from trace_dataset import export,parse_trace,samples_for_run

def events(version=2):
    data=[('log_open',{'cwd':'/project'}),('turn_start',{'cwd':'/project','session_id':'session-A'}),
          ('model_request',{'model_call_id':'1:1','session_id':'session-A','model':'test','system_prompt':'known instructions','messages':[{'role':'user','text':'inspect src/a.lua'}]}),
          ('transport_request',{'model_call_id':'1:1','payload':{'body':json.dumps({'tools':[{'name':'read'}]})}}),
          ('model_response',{'model_call_id':'1:1','response':{'text':'','_native_tool_calls':[{'name':'read','args':{'path':'src/a.lua'}}]}}),
          ('tool_batch',{'model_call_id':'1:1','calls':[{'name':'read','args':{'path':'src/a.lua'},'runtime_call_id':'c1'}]}),
          ('tool_result',{'model_call_id':'1:1','call_id':'c1','name':'read','result':{'is_error':False,'content':'FUTURE_SECRET_CONTENT'}}),
          ('turn_end',{'status':'returned'}),('log_close',{})]
    return [dict(version=version,sequence=i+1,trace_id='trace-A',event=k,turn_id=1,data=v) for i,(k,v) in enumerate(data)]

class TraceDatasetTests(unittest.TestCase):
    def parse(self,rows,tail=b''):
        with tempfile.TemporaryDirectory() as d:
            path=Path(d)/'trace.log.jsonl';path.write_bytes(b''.join(json.dumps(r).encode()+b'\n' for r in rows)+tail)
            runs,source=parse_trace(path)
            return [r for key,run in runs.items() for r in samples_for_run(key,run,source)],source
    def test_inputs_have_no_hindsight_and_grouping_is_stable(self):
        rows=events();samples,_=self.parse(rows);r=samples[0]
        self.assertTrue(r['review']['eligible_for_imitation'])
        self.assertNotIn('FUTURE_SECRET_CONTENT',json.dumps(r['input']))
        self.assertEqual(r['input']['available_tools'],[{'name':'read'}])
        altered=copy.deepcopy(rows);altered[6]['data']['result']['content']='DIFFERENT_FUTURE'
        other,_=self.parse(altered)
        self.assertEqual(r['input'],other[0]['input'])
        self.assertEqual(r['split_groups'],other[0]['split_groups'])
        self.assertIsNone(r['outcome']['prefetch_utility'])
    def test_interruption_never_becomes_a_negative(self):
        for count in [3,4,5]:
            rows,_=self.parse(events()[:count]);self.assertIsNone(rows[0]['target']);self.assertFalse(rows[0]['review']['eligible_for_imitation'])
        rows,_=self.parse(events()[:6]);self.assertFalse(rows[0]['review']['eligible_for_imitation']);self.assertIn('incomplete_tools',rows[0]['review']['exclusions'])
    def test_torn_tail_preserves_complete_prior_exchange(self):
        rows,source=self.parse(events()[:7],b'{"version":2')
        self.assertTrue(rows[0]['review']['eligible_for_imitation'])
        self.assertEqual(rows[0]['outcome']['turn_status'],'unknown')
        self.assertEqual(source['issues'][0]['reason'],'uncommitted_tail')
    def test_sequence_gap_quarantines_run(self):
        rows,_=self.parse(events()[:4]+events()[5:]);self.assertFalse(rows[0]['review']['eligible_for_imitation'])
    def test_v1_and_appended_v2_runs(self):
        rows,_=self.parse(events(1));self.assertEqual(len(rows),1);self.assertEqual(rows[0]['provenance']['trace_version'],1)
        a=events();b=events()
        for r in b:r['trace_id']='trace-B'
        rows,_=self.parse(a+b);self.assertEqual(len(rows),2);self.assertNotEqual(rows[0]['id'],rows[1]['id'])
    def test_failed_and_mutating_tools_not_positive_inspection_labels(self):
        rows=events();rows[6]['data']['result']['is_error']=True
        samples,_=self.parse(rows);self.assertFalse(samples[0]['review']['eligible_for_imitation'])
        rows=events();rows[5]['data']['calls'][0]['name']='run'
        samples,_=self.parse(rows);self.assertIn('not_read_only',samples[0]['review']['exclusions'])
    def test_no_native_tools_is_only_an_observation(self):
        rows=events()[:5];rows[-1]['data']['response']={'text':'Answer','_native_tool_calls':{}}
        samples,_=self.parse(rows);self.assertEqual(samples[0]['target']['kind'],'no_native_batch_observed');self.assertIsNone(samples[0]['outcome']['task_correctness'])
        rows[-1]['data']['response']['_output_items']=[{'type':'web_search_call'}]
        samples,_=self.parse(rows);self.assertIsNone(samples[0]['target'])
    def test_malformed_response_and_duplicate_result_are_quarantined(self):
        rows=events();rows[4]['data']['response']=None
        samples,_=self.parse(rows);self.assertFalse(samples[0]['review']['eligible_for_imitation'])
        rows=events();rows.insert(7,copy.deepcopy(rows[6]))
        for i,r in enumerate(rows):r['sequence']=i+1
        samples,_=self.parse(rows);self.assertFalse(samples[0]['review']['eligible_for_imitation'])

    def test_export_is_private_immutable_deduplicated_and_manifested(self):
        with tempfile.TemporaryDirectory() as d:
            d=Path(d);a=d/'a.log.jsonl';a.write_text(''.join(json.dumps(r)+'\n' for r in events()));b=d/'b.log.jsonl';b.write_bytes(a.read_bytes());out=d/'dataset'
            manifest=export([a,b],out,project_id='fixture-family',source_kind='evaluation')
            self.assertEqual(manifest['examples'],1);self.assertTrue(manifest['complete'])
            self.assertEqual(out.stat().st_mode & 0o777,0o700)
            self.assertEqual((out/'examples.jsonl').stat().st_mode & 0o777,0o600)
            with self.assertRaises(FileExistsError):export([a],out)
    def test_corrupt_line_does_not_poison_a_later_clean_run(self):
        with tempfile.TemporaryDirectory() as d:
            p=Path(d)/'trace.jsonl';a=events();b=events()
            for r in b:r['trace_id']='trace-B'
            p.write_text(''.join(json.dumps(r)+'\n' for r in a[:4])+'broken json\n'+''.join(json.dumps(r)+'\n' for r in b))
            runs,source=parse_trace(p);samples=[x for key,r in runs.items() for x in samples_for_run(key,r,source)]
            self.assertFalse(samples[0]['review']['eligible_for_imitation']);self.assertTrue(samples[1]['review']['eligible_for_imitation'])
if __name__=='__main__':unittest.main()
