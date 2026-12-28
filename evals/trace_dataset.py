"""Local trace -> reviewable next-inspection examples. Never infers causal utility."""
from __future__ import annotations
import argparse
import hashlib
import json
import os
from pathlib import Path

VERSION = 'lca-routing-observations-v1'
READ_ONLY = {'read', 'grep', 'find', 'ls', 'glob', 'job_status', 'job_list'}
KEEP = {'log_open', 'log_close', 'turn_start', 'turn_end', 'model_request', 'model_response',
        'model_error', 'tool_batch', 'tool_result', 'tool_event', 'job_observation', 'job_snapshot_error', 'transport_request'}

def digest(value):
    return hashlib.sha256(json.dumps(value, sort_keys=True, ensure_ascii=False).encode()).hexdigest()

def sequence(value):
    # Lua cjson encodes empty arrays as {}.
    if value == {} or value is None:
        return []
    if not isinstance(value, list):
        raise ValueError('expected an array')
    return value

def parse_trace(path):
    """Recover complete records, but quarantine malformed/gapped runs from training."""
    runs = {}; issues = []; current = None; sha = hashlib.sha256(); size = 0
    with path.open('rb') as stream:
        for line_number, raw in enumerate(stream, 1):
            sha.update(raw); size += len(raw)
            if not raw.endswith(b'\n'):
                issues.append({'line': line_number, 'reason': 'uncommitted_tail'})
                # Earlier complete exchanges remain usable; no partial JSON is parsed.
                continue
            try:
                record = json.loads(raw)
                if not isinstance(record, dict) or record.get('version') not in (1, 2):
                    raise ValueError('unsupported record')
                if not isinstance(record.get('data'), dict): raise ValueError('invalid data')
                if not isinstance(record.get('event'), str): raise ValueError('invalid event')
                if type(record.get('sequence')) is not int: raise ValueError('invalid sequence')
                if record['version'] == 2:
                    key = record.get('trace_id')
                    if not isinstance(key, str) or not key: raise ValueError('missing trace ID')
                elif record['event'] == 'log_open':
                    key = 'legacy-' + digest(record)
                else:
                    key = current
                if key is None: raise ValueError('no log_open')
                current = key
                run = runs.setdefault(key, {'events': [], 'last_sequence': 0, 'integrity': [], 'version':record['version']})
                if record['sequence'] != run['last_sequence'] + 1:
                    run['integrity'].append({'line':line_number,'reason':'sequence_gap_or_duplicate'})
                run['last_sequence'] = record['sequence']
                if record['event']=='log_close': run['closed']=True
                if record['event'] in KEEP:
                    record['_line'] = line_number
                    run['events'].append(record)
            except (ValueError, TypeError):
                issue = {'line':line_number,'reason':'invalid_record'}; issues.append(issue)
                if current in runs and not runs[current].get('closed'): runs[current]['integrity'].append(issue)
    return runs, {'path':str(path.resolve()),'sha256':sha.hexdigest(),'bytes':size,'issues':issues}

def native_calls(response):
    calls = sequence(response.get('_native_tool_calls'))
    return [{'name':c.get('name'),'args':c.get('args',c.get('arguments',{}))} for c in calls]

def project_messages(value):
    # Keep only text/tool observations, not opaque provider items or reasoning blobs.
    return [{k:m[k] for k in ('role','text','tool_name','native_call_id') if k in m}
            for m in sequence(value) if isinstance(m,dict)]

def samples_for_run(trace_id, run, source, project_id=None, source_kind='unknown'):
    turns = {}; requests = {}; anomalies = []
    cwd = None
    for event in run['events']:
        kind, data, turn = event['event'], event['data'], event.get('turn_id')
        if kind == 'log_open': cwd = data.get('cwd')
        if kind == 'turn_start':
            turns[turn] = {'start':event,'end':None};cwd=data.get('cwd',cwd)
        if kind == 'turn_end': turns.setdefault(turn,{'start':None,'end':None})['end']=event
        call_id = data.get('model_call_id')
        if kind == 'model_request':
            if not isinstance(call_id,str) or ':summary:' in call_id: continue
            if call_id in requests: anomalies.append('duplicate_model_request');continue
            start=turns.get(turn,{}).get('start');session_id=data.get('session_id') or (start and start['data'].get('session_id'))
            requests[call_id] = {'request':event,'response':None,'error':None,'batches':[],
                                 'results':[],'tool_finishes':{},'transport':None,'cwd':cwd,'session_id':session_id}
        item=requests.get(call_id)
        if item is None: continue
        if kind == 'model_response':
            if item['response'] is not None: anomalies.append('duplicate_model_response')
            item['response']=event
        elif kind == 'model_error':item['error']=event
        elif kind == 'tool_batch':item['batches'].append(event)
        elif kind == 'tool_result':item['results'].append(event)
        elif kind == 'tool_event':
            tool=data.get('event',{})
            if tool.get('result') is not None:item['tool_finishes'][tool.get('call_id')]=tool
        elif kind == 'transport_request' and item['response'] is None:
            item['transport']=event
    first_by_turn={}
    for call_id,item in requests.items():first_by_turn.setdefault(item['request'].get('turn_id'),call_id)
    rows=[]
    for call_id,item in requests.items():
        req=item['request'];data=req['data'];end=turns.get(req.get('turn_id'),{}).get('end')
        response=(item['response'] or {}).get('data',{}).get('response',{})
        issues=list(run['integrity'])+[{'reason':a} for a in anomalies]
        if not isinstance(response,dict):
            response={}; issues.append({'reason':'malformed_model_response'})
        proposed=[];calls=[];known_tools=None
        try:
            proposed=native_calls(response)
            for batch in item['batches']:
                calls.extend({'name':c.get('name'),'args':c.get('args',{}),'call_id':c.get('runtime_call_id',c.get('native_call_id'))} for c in sequence(batch['data'].get('calls')))
            if not isinstance(data.get('model'),str) or not data['model']: raise ValueError('missing model')
            if not isinstance(data.get('system_prompt'),str): raise ValueError('missing system prompt')
            if not sequence(data.get('messages')): raise ValueError('missing input messages')
            inp={'model':data.get('model'),'reasoning_effort':data.get('reasoning_effort'),
                 'service_tier':data.get('service_tier'),'tool_scope':data.get('tool_scope'),
                 'system_prompt':data.get('system_prompt'),'messages':project_messages(data.get('messages'))}
            if item['transport']:
                body=item['transport']['data'].get('payload',{}).get('body')
                body=json.loads(body) if isinstance(body,str) else body
                if isinstance(body,dict):known_tools=body.get('tools')
            inp['available_tools']=known_tools
        except (ValueError,TypeError,AttributeError):
            issues.append({'reason':'malformed_exchange'});inp=None
        complete_response=item['response'] is not None and item['error'] is None
        observed_batch=bool(item['batches'])
        try:
            hosted=bool(response.get('_hosted_web_searches')) or any(x.get('type')=='web_search_call' for x in sequence(response.get('_output_items')) if isinstance(x,dict))
        except ValueError:
            hosted=True; issues.append({'reason':'malformed_provider_items'})
        # Never turn an interrupted/proposed-but-unexecuted batch into an abstention label.
        known_target=complete_response and (observed_batch or (not proposed and not hosted and bool(response.get('text'))))
        completed={e['data'].get('call_id'):e for e in item['results']}
        if len(completed)!=len(item['results']):issues.append({'reason':'duplicate_tool_result'})
        if observed_batch and not calls:issues.append({'reason':'empty_executed_batch'})
        for e in item['results']:
            if e['data'].get('call_id') not in {c['call_id'] for c in calls} or not item['batches'] or e['sequence'] <= item['batches'][0]['sequence']:
                issues.append({'reason':'unmatched_or_out_of_order_tool_result'})
        outcomes=[]
        for call in calls:
            event=completed.get(call['call_id']);result=event['data'].get('result',{}) if event else None
            finish=item['tool_finishes'].get(call['call_id'],{})
            outcomes.append({'call_id':call['call_id'],'name':call['name'],'result_sequence':event['sequence'] if event else None,
                             'completed':event is not None,'is_error':result.get('is_error') if isinstance(result,dict) else None,
                             'duration_ms':finish.get('duration_ms'),
                             'result_content_sha256':hashlib.sha256(str(result.get('content','')).encode()).hexdigest() if isinstance(result,dict) else None})
        all_completed=all(o['completed'] for o in outcomes)
        readonly=all(c['name'] in READ_ONLY for c in calls)
        eligible=bool(inp is not None and not issues and known_target and readonly and all_completed and not any(o['is_error'] for o in outcomes))
        project_group=project_id or (('cwd:'+item['cwd']) if item['cwd'] else 'unknown:'+trace_id)
        session_group=item['session_id'] or 'trace:'+trace_id
        rows.append({'schema':VERSION,'id':trace_id+'/'+call_id,
          'provenance':{'source':source['path'],'trace_id':trace_id,'trace_version':run['version'],'request_line':req['_line'],'request_sequence':req['sequence'],'source_kind':source_kind},
          'split_groups':{'project':digest(project_group),'session':digest(session_group)},
          'decision':{'turn_id':req.get('turn_id'),'model_call_id':call_id,'first_model_call_in_turn':first_by_turn.get(req.get('turn_id'))==call_id,'input_cutoff_sequence':item['transport']['sequence'] if item['transport'] else req['sequence']},
          'input':inp,
          'target':{'kind':'observed_next_native_batch' if calls else 'no_native_batch_observed','calls':calls,'proposed_calls':proposed} if known_target else None,
          'outcome':{'model_response_sequence':item['response']['sequence'] if item['response'] else None,'model_error':item['error'] is not None,'tools':outcomes,'provider_usage':response.get('_usage'),'provider_timings':response.get('_timings'),'turn_status':end['data'].get('status') if end else 'unknown','task_correctness':None,'prefetch_utility':None},
          'review':{'eligible_for_imitation':eligible,'label_strength':'weak_observation','usefulness':'unreviewed','integrity_issues':issues,
                    'exclusions':[name for name,bad in [('unknown_target',not known_target),('not_read_only',not readonly),('incomplete_tools',not all_completed),('tool_error',any(o['is_error'] for o in outcomes)),('trace_integrity',bool(issues)),('malformed_input',inp is None)] if bad]}})
    return rows

def write_private(path,text):
    fd=os.open(path,os.O_WRONLY|os.O_CREAT|os.O_EXCL,0o600)
    with os.fdopen(fd,'w') as stream:stream.write(text);stream.flush();os.fsync(stream.fileno())

def export(paths,output,project_id=None,source_kind='unknown'):
    sources=[];rows={}
    for path in paths:
        runs,source=parse_trace(path);sources.append(source)
        for trace_id,run in runs.items():
            for row in samples_for_run(trace_id,run,source,project_id,source_kind):
                if row['id'] in rows:
                    left={k:v for k,v in rows[row['id']].items() if k!='provenance'};right={k:v for k,v in row.items() if k!='provenance'}
                    if left!=right:raise ValueError('conflicting copies of trace '+row['id'])
                else:rows[row['id']]=row
    output.mkdir(mode=0o700,parents=False,exist_ok=False)
    encoded=''.join(json.dumps(r,ensure_ascii=False)+'\n' for r in rows.values())
    write_private(output/'examples.jsonl',encoded)
    manifest={'schema':VERSION,'complete':True,'sources':sources,'source_kind':source_kind,'project_id_override':project_id,
              'examples':len(rows),'eligible_for_imitation':sum(r['review']['eligible_for_imitation'] for r in rows.values()),
              'tool_free_observations':sum(r['target'] is not None and not r['target']['calls'] for r in rows.values()),
              'unknown_targets':sum(r['target'] is None for r in rows.values()),'integrity_exclusions':sum(bool(r['review']['integrity_issues']) for r in rows.values()),
              'dataset_sha256':hashlib.sha256(encoded.encode()).hexdigest(),'exporter_sha256':hashlib.sha256(Path(__file__).read_bytes()).hexdigest(),
              'split_policy':'No random row split. Group by BOTH project and session; override project identity for clones/worktrees/eval fixtures.',
              'label_warning':'Observed tool choices are weak imitation labels, not proof of prefetch utility or task correctness.'}
    write_private(output/'manifest.json',json.dumps(manifest,indent=2)+'\n')
    for directory in [output,output.parent]:
        fd=os.open(directory,os.O_RDONLY)
        try:os.fsync(fd)
        finally:os.close(fd)
    return manifest

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('traces',nargs='+',type=Path,help='JSONL files or directories (recursively scanned)')
    parser.add_argument('--output',required=True,type=Path,help='New private directory; never overwrites an existing dataset')
    parser.add_argument('--project-id',help='Stable project/group identity, especially for cloned eval workspaces')
    parser.add_argument('--source-kind',choices=['live','evaluation','unknown'],default='unknown')
    args=parser.parse_args();paths=[]
    for path in args.traces:
        paths.extend(sorted(path.rglob('*.log.jsonl')) if path.is_dir() else [path])
    if not paths:parser.error('no trace files found')
    manifest=export(list(dict.fromkeys(paths)),args.output,args.project_id,args.source_kind)
    print(json.dumps({k:manifest[k] for k in ['examples','eligible_for_imitation','tool_free_observations','unknown_targets','integrity_exclusions']},indent=2))
if __name__=='__main__':main()
