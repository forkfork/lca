#!/usr/bin/env python3
"""Bounded operational view: omit transport chunks, full prompts and response bodies."""
import argparse,json,os,sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'evals'))
from trace_dataset import parse_trace,samples_for_run

def clipped(value,limit=120):
    text=str(value).replace('\n',' ')
    return text if len(text)<=limit else text[:limit]+'…'

def latest_trace():
    state=Path(os.environ.get('XDG_STATE_HOME',''))
    if not state.is_absolute():state=Path.home()/'.local/state'
    directory=state/'lca/logs'
    path=Path((directory/'latest').read_text().strip())
    if not path.is_absolute():path=directory/path
    return path if path.suffix=='.jsonl' else Path(str(path)+'.jsonl')

def failed_job(job):
    if not isinstance(job, dict):
        return None
    status, code, signal = job.get('status'), job.get('exit_code'), job.get('signal')
    if status == 'exited':
        if type(signal) is int and signal > 0:
            return f"signal {signal}"
        if type(code) is int and code != 0:
            return f"exit {code}"
    if status in ('timed_out', 'failed_to_start', 'lost'):
        return status
    return None

def show_jobs(runs, source, args):
    rows = {}
    for trace_id, run in runs.items():
        durations = {}
        for event in run['events']:
            kind, data = event['event'], event['data']
            if kind == 'tool_event':
                tool = data.get('event', {})
                if tool.get('name') == 'wait' and tool.get('duration_ms') is not None:
                    durations[data.get('model_call_id'), tool.get('call_id')] = tool['duration_ms']
                continue
            if kind == 'job_observation':
                name, job = data.get('source'), data.get('job')
            elif kind == 'tool_result' and data.get('name') in ('run', 'wait', 'stop'):
                result = data.get('result') or {}
                name, job = data['name'], result.get('job')
            else:
                continue
            if not isinstance(job, dict) or not isinstance(job.get('id'), str):
                continue
            key = trace_id, job['id']
            row = rows.setdefault(key, dict(waits=0, ms=0, timed=0, same=0, pairs=0,
                                            waited=False, started=False, active_ends=0))
            row.update(job=job, source=name, line=event['_line'])
            active = job.get('status') in ('starting', 'running')
            if name == 'run':
                row['started'] = True
            elif name == 'turn_end' and active:
                row['active_ends'] += 1
            elif name == 'wait':
                row['waits'] += 1
                duration = durations.get((data.get('model_call_id'), data.get('call_id')))
                if isinstance(duration, (float, int)):
                    row['ms'] += duration
                    row['timed'] += 1
                if not active and job.get('status') != 'unknown':
                    row['waited'] = True
                size = result.get('output_bytes')
                if active and size is not None and row.get('bytes') is not None:
                    row['pairs'] += 1
                    row['same'] += size == row['bytes']
                row['bytes'] = size
    ordered = sorted(rows.items(), key=lambda item: item[1]['line'])
    print(f"{source['path']} | {len(rows)} jobs | {sum(r['started'] and not r['waits'] for r in rows.values())} started without wait | "
          f"{sum(bool(failed_job(r['job'])) and not r['waited'] for r in rows.values())} failed without terminal wait")
    print("Last recorded state only. Wait time sums individual calls. Unchanged compares recorded output sizes on consecutive active waits.")
    for (trace_id, job_id), row in ordered[-args.limit:]:
        job = row['job']
        outcome = failed_job(job) or job.get('status', 'unknown')
        timing = f"{row['ms']}ms" if row['timed'] == row['waits'] else 'unknown'
        print(f"{trace_id}/{job_id} @line {row['line']} {outcome} via={row['source']} "
              f"waits={row['waits']} time={timing} unchanged={row['same']}/{row['pairs']} "
              f"active_turn_ends={row['active_ends']} terminal_wait={row['waited']}")
    if len(rows) > args.limit:
        print(f"… {len(rows)-args.limit} earlier jobs omitted")


def show_failures(runs,source,args):
    failures=[];results=[];integrity=[];job_failures=0
    for trace_id,run in runs.items():
        integrity.extend(run['integrity'])
        for event in run['events']:
            data=event['data'];call=data.get('model_call_id')
            if args.call and args.call not in (call,f'{trace_id}/{call}'):continue
            kind=event['event']
            if kind=='tool_result':
                result=data.get('result') or {}
                results.append(result)
                # Never classify words inside content, commands, or quoted logs.
                if result.get('is_error') is True:
                    label=f"tool {data.get('name','?')} tool_call={data.get('call_id','?')}"
                    detail=result.get('content') or result.get('summary','')
                elif (data.get('name') == 'wait' and result.get('is_error') is False
                      and (outcome := failed_job(result.get('job')))):
                    job_failures += 1
                    label=f"job {result['job'].get('id','?')} {outcome} tool_call={data.get('call_id','?')}"
                    detail=result.get('content','')
                else:continue
            elif kind == 'job_observation' and (outcome := failed_job(data.get('job'))):
                job_failures += 1
                label = f"job {data['job'].get('id','?')} {outcome}"
                detail = f"Observed at {data.get('source', '?')}"
            elif kind=='model_error':
                label='model error';detail=data.get('error',data.get('message',''))
            elif kind=='turn_end' and data.get('status')=='error':
                if args.call:continue
                label='turn error';detail=data.get('error',data.get('message',''))
            else:continue
            failures.append((event['_line'],trace_id,event.get('turn_id'),call,label,detail))
    failures.sort()
    failed=sum(r.get('is_error') is True for r in results)
    print(f"{source['path']} | {len(runs)} run(s) | {len(source['issues'])} file issue(s) | {len(integrity)} run integrity issue(s)")
    print(f'{len(results)} matching tool result record(s), {failed} explicitly failed; {job_failures} failed job observation(s); {len(failures)} total failure record(s) across tool/job/model/turn layers.')
    print('Counts are recorded events, not unique incidents. Missing completions are not classified as failures.')
    for line,trace_id,turn,call,label,detail in failures[-args.limit:]:
        print(f'{trace_id}/{call or "-"} @line {line} turn={turn} {label}')
        print('  '+clipped(detail,500))
    if not failures:print('No explicit failure records found in this selection; this does not prove the run succeeded.')
    if len(failures)>args.limit:print(f'… {len(failures)-args.limit} earlier failure records omitted; use --limit or --call.')

def cache_details(run, rows):
    """Compare adjacent calls in the same session. Never display prompts or keys."""
    requests, responses = {}, {}
    for event in run['events']:
        data = event['data']
        call = data.get('model_call_id')
        if event['event'] == 'transport_request':
            requests[call] = data.get('payload') or {}
        elif event['event'] == 'model_response':
            responses[call] = data.get('response') or {}

    prior = {}
    for row in rows:
        call = row['decision']['model_call_id']
        session = row['split_groups']['session']
        payload = requests.get(call, {})
        body = payload.get('body') if isinstance(payload, dict) else None
        try:
            if isinstance(body, str):
                body = json.loads(body)
        except ValueError:
            body = None
        if not isinstance(body, dict):
            body = {}
        usage = row['outcome']['provider_usage'] or {}
        tokens, cached = usage.get('prompt_tokens'), usage.get('cached_tokens')
        fields = []
        if (usage.get('cache_available') is not False and isinstance(tokens, int)
                and isinstance(cached, int) and 0 <= cached <= tokens and tokens > 0):
            fields.extend([f'cached={cached}/{tokens} ({100*cached/tokens:.1f}%)',
                           f'uncached={tokens-cached}'])
        else:
            fields.append('cached=unknown')
        attribution = usage.get('raw_usage')
        for key in ('attribution', 'request_fields'):
            attribution = attribution.get(key) if isinstance(attribution, dict) else None
        for key in ('tools', 'instructions'):
            item = attribution.get(key) if isinstance(attribution, dict) else None
            if isinstance(item, dict) and isinstance(item.get('cached_tokens'), int):
                fields.append(f"{key}_cached={item['cached_tokens']}")
        tier = body.get('service_tier')
        if tier in ('auto', 'default', 'priority', 'flex'):
            fields.append(f'tier={tier}')
        response = responses.get(call)
        if isinstance(response, dict) and response.get('_transport_reused') is True:
            fields.append('connection=reused')
        if session in prior:
            previous, previous_tokens = prior[session]
            fields.append(f'previous_input={previous_tokens if isinstance(previous_tokens, int) else "?"}')
            if body and previous:
                for key, label in [('prompt_cache_key', 'key'), ('tools', 'tools'),
                                   ('instructions', 'instructions')]:
                    if key in previous or key in body:
                        fields.append(label + ('=same' if previous.get(key) == body.get(key) else '=changed'))
                old, new = previous.get('input'), body.get('input')
                if isinstance(old, list) and isinstance(new, list):
                    fields.append('input_prefix=' + ('same' if new[:len(old)] == old else 'changed'))
        row['cache_details'] = ' '.join(fields)
        prior[session] = body, tokens


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('trace',type=Path,nargs='?',help='JSONL trace (default: latest LCA run in the state directory)')
    parser.add_argument('--limit',type=int,default=20,help='Last N model calls, jobs or failure records (1–100)')
    parser.add_argument('--call',help='Exact model call ID or full sample ID; shows bounded tool result previews')
    parser.add_argument('--failures',action='store_true',help='Only explicit tool/job/model/turn failures, with bounded error details')
    parser.add_argument('--jobs', action='store_true', help='Summarize background jobs, waits and observed outcomes')
    parser.add_argument('--cache', action='store_true', help='Show provider cache use and compare parsed request prefixes without displaying their contents')
    args=parser.parse_args()
    if args.jobs and (args.cache or args.failures or args.call):
        parser.error('--jobs requires the full trace without --call, --cache or --failures')
    if args.cache and args.failures:
        parser.error('--cache requires the model-call view')
    if not 1<=args.limit<=100:parser.error('--limit must be between 1 and 100')
    try:
        runs,source=parse_trace(args.trace or latest_trace())
    except (OSError,ValueError) as error:
        parser.error(f'cannot read trace: {error}; supply an explicit .log.jsonl path')
    if args.jobs:
        return show_jobs(runs,source,args)
    if args.failures:
        show_failures(runs,source,args)
        return
    rows = []
    for key, run in runs.items():
        samples = samples_for_run(key, run, source)
        if args.cache:
            cache_details(run, samples)
        rows.extend(samples)
    if args.call:rows=[r for r in rows if args.call in (r['id'],r['decision']['model_call_id'])]
    print(f"{source['path']} | {len(runs)} run(s) | {len(rows)} matching model call(s) | {len(source['issues'])} file issue(s)")
    for row in rows[-args.limit:]:
        usage=row['outcome']['provider_usage'] or {};timings=row['outcome']['provider_timings'] or {}
        inp=row['input'] or {};target=row['target'];tools=(target or {}).get('calls',[])
        print(f"{row['id']} @line {row['provenance']['request_line']} model={inp.get('model')} provider_s={timings.get('total','?')} input={usage.get('prompt_tokens','?')} output={usage.get('output_tokens','?')} turn={row['outcome']['turn_status']}")
        if args.cache:
            print('  cache ' + row['cache_details'])
        if target is None:print('  target unknown/incomplete')
        elif not tools:print('  no native tool batch observed')
        if target and len(target['proposed_calls']) != len(tools):
            print(f"  native tools requested={len(target['proposed_calls'])} in_batch={len(tools)}")
        outcomes={o['call_id']:o for o in row['outcome']['tools']}
        for call in tools[:20]:
            o=outcomes.get(call['call_id'],{});a=call.get('args') or {};detail=a.get('path',a.get('command','')) if isinstance(a,dict) else a
            print(f"  {call['name']} {clipped(detail)} | completed={o.get('completed')} error={o.get('is_error')} ms={o.get('duration_ms','?')}")
        if len(tools)>20:print(f'  … {len(tools)-20} more tools')
        if row['review']['integrity_issues']:print('  integrity: '+clipped(row['review']['integrity_issues']))
        if args.call:
            run=runs[row['provenance']['trace_id']]
            results=[e for e in run['events'] if e['event']=='tool_result' and e['data'].get('model_call_id')==row['decision']['model_call_id']]
            for event in results[:20]:
                result=event['data'].get('result') or {}
                print(f"  result @line {event['_line']}: {clipped(result.get('content',''),500)}")
    if len(rows)>args.limit:print(f'… {len(rows)-args.limit} earlier calls omitted; use --limit or --call.')
if __name__=='__main__':main()
