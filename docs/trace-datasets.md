# Durable traces and routing datasets

LCA writes the same readable debug transcript and structured JSONL evidence used
for tool/protocol debugging. The default location is now
`$XDG_STATE_HOME/lca/logs`, or `~/.local/state/lca/logs` when XDG_STATE_HOME is unset
or relative. A `latest` text file in that directory names the latest readable log;
`/tmp/lca.log` remains a best-effort compatibility symlink. `--transcript` and
`LCA_LOG` still select an explicit path. Existing `/tmp/lca/logs` files are not
moved or deleted. There is no automatic retention deletion.

The new directory is private (0700), and transcripts are 0600. Authentication
headers remain excluded by the existing transport recorder. User messages, code,
tool outputs and possibly secrets in those contents are retained locally: private
permissions do not redact them. Nothing is uploaded or fed into a model by logging
or dataset export.

## Storage and failure behavior

Each process normally gets a unique filename. Reopening an explicit filename
appends a new run instead of truncating the old one. Version 2 records add a
random `trace_id`; sequence numbers restart inside each run. Turn and model-call
IDs retain their existing meaning within that run. Use separate paths for
concurrent writers; sharing an explicit file concurrently is not supported.

The JSONL stream is the canonical evidence. Writes use checked append operations;
errors remain visible. Disk sync happens at log/turn boundaries, model exchanges,
before and after tool batches, and after individual potentially mutating tool
outcomes. Token chunks and read-only start/finish notifications are still recorded
but do not each force a sync. A sync at a boundary includes preceding records.
The readable transcript is synced on close. This limits expected loss after a
power failure to records since the last checkpoint, subject to filesystem/device
fsync guarantees. It is not a backup or a disk-full recovery system.

A torn final JSON line is never silently accepted as a complete event. Reopening
preserves its bytes and adds a newline before the next run. The exporter reports
incomplete tails, sequence gaps and malformed records. Earlier complete exchanges
can survive a process crash. A malformed record within a run quarantines that
run from imitation training; a later clean run can still be exported.

`turn_end.status` is `returned`, `cancelled` or `error`. It describes control flow,
not task correctness. Missing end markers remain unknown. Git/worktree snapshots,
late background-job completion, independent artifact grades and causal usefulness
are **not** automatically supplied by this logger. Recorded file reads preserve
what the model saw, but are not a complete reproducible repository snapshot.

## Normal debugging without token-heavy dumps

Start with a bounded view of model calls and tool outcomes:

```sh
python3 scripts/inspect-trace.py --failures
python3 scripts/inspect-trace.py --jobs
python3 scripts/inspect-trace.py --cache --limit 5
python3 scripts/inspect-trace.py /path/to/lca-session.log.jsonl
python3 scripts/inspect-trace.py /path/to/lca-session.log.jsonl --call 1:2
```

The default shows the last 20 calls, tool names, bounded path/command text,
completion/error flags, available timing and usage. It omits token-stream chunks,
full model prompts and response bodies. `--call` adds bounded result previews and
raw source line numbers for deeper investigation. A full sample ID disambiguates
identical call IDs in appended runs. Raw evidence stays available unchanged.

Use `--jobs` to group background jobs by trace and job ID. Each row shows the
last recorded state and its source. Wait time sums the durations of calls that
returned that job, so overlapping calls can exceed wall time. A multi-job wait
counts toward the returned job only. The unchanged fraction compares consecutive
active waits with recorded output sizes. A denominator of zero means there were
no comparable samples. Earlier traces lack size measurements and turn snapshots.

LCA records `job_observation` when it checks pending jobs at turn end and when it
processes completion notices. Snapshots read persisted state without consuming
notices. Jobs that finish after the last observation can have unknown outcomes.
A failed job without a terminal wait may still have appeared in a notice.

Use `--cache` to see input cache hits, uncached input, tool and instruction
attribution, service tier and reported connection reuse when available. Comparisons
use the preceding model call in the same trace and session, even with `--call`.
They compare parsed request fields and the previous input array against the start
of the next one. Matching fields do not guarantee a cache hit. Cache keys and
prompt contents stay out of the cache summary. Missing usage remains unknown.

The default view flags differences between requested native calls and the recorded
batch. A difference can reflect a cap, duplicate suppression or dependencies.
In the interactive TUI, `/river` also shows per-response token counts and how
many native calls were requested and started in the last turn.

Omit the path to use the state directory's `latest` pointer. Supply an explicit
path when investigating another session or an older `/tmp/lca/logs` trace.
`--failures` selects explicit `tool_result.result.is_error == true`, `model_error`,
error-status `turn_end` records and unsuccessful job outcomes observed through
`wait` or `job_observation`. Intentional stops are excluded from job failures. It shows source lines, run/model/tool call IDs,
counts and error previews capped at 500 characters. `--limit` bounds the displayed
failure records; `--call` filters model-call-associated failures. Counts describe
records, not unique incidents: multiple layers may describe one incident. Successful
output containing quoted errors is not a failure, and missing completions are not
silently counted as successes or failures. Check integrity warnings and surrounding
calls before concluding that a failure repeated or recovered. Trace content can
still contain secrets; clipping is not redaction.

No model prompt or tool declaration changes because of tracing. Export/inspection
are explicit offline commands, not additional work on each agent turn. A local
synthetic benchmark of 30 streamed model/six-read-tool rounds, seven alternating
runs, measured about 0.27 ms/round for the old writer versus 2.94 ms/round for this
writer, including disk syncs. This is one machine/filesystem, not a universal
latency guarantee. The initial over-frequent sync implementation measured 13.50
ms/round and was reduced with a small checkpoint allowlist; no asynchronous
buffering service or queue was introduced.

## First offline exporter

```sh
python3 scripts/export-routing-data.py /path/to/logs \
  --output /path/to/new-dataset --source-kind live --project-id my-project
```

A directory input recursively scans `*.log.jsonl`; explicit file inputs also work.
The output directory must not already exist, and its parent must exist. It is
private and contains `examples.jsonl` plus a completion `manifest.json`. The
manifest records source hashes, dataset/exporter hashes, provenance and exclusions.
Only consume an export with `complete: true` and a matching dataset SHA256. Raw
logs are not copied into the dataset; retain the originals for detailed review.

Each example is one model decision point:

- `input`: pre-response logical request text, model settings and tool declarations
  when recorded by the transport. Opaque provider items/reasoning blobs are not
  training inputs. This is a text projection, not a byte-exact provider replay.
- `decision`: source cutoff, model-call/turn IDs and whether this was the first
  model call of the turn.
- `target`: the actual next executed native batch and separately the proposed
  calls. Tool caps/filters may make these differ. `no_native_batch_observed` does
  not mean that fetching nothing was optimal. Interrupted calls, proposals without
  an observed batch and hosted-search-only calls do not become negative labels.
- `outcome`: observed completions/errors, timing, usage and result-content hashes.
  Task correctness and prefetch utility remain null until independently reviewed.
- `review`: weak-label status, integrity issues, exclusions, and eligibility for
  **imitation** only. Mutating/mixed batches, failed or unfinished tools and corrupt
  exchanges are excluded. Shell commands are not assumed read-only.

Nothing automatically fits a model. For an initial-prefetch dataset, select first
model calls only; otherwise you mix initial evidence selection with later decisions
to stop after completing work. A clean log or successful command is not a success
label for the user's task.

Split by both project and session, not randomly by row. The exporter provides
stable group hashes but intentionally does not assign train/test splits. Use
`--project-id` to keep clones, worktrees and repeated eval fixtures together;
working-directory names alone cannot establish shared project identity. Mark
synthetic/evaluation sources as `--source-kind evaluation`, not live user traffic.

## What to collect next

Review a small real-session sample for label quality before training. Start with
observed independent read batches as weak labels. A later shadow selector should
log its input cutoff, candidate set, predicted bundle, confidence, model version
and collection cost without changing the model's context. Only a controlled replay
with a reproducible workspace and independent checks can establish that a proposed
prefetch saved a model round without hurting the result. That instrumentation and
causal labeling remain future work; they are not implied by this first exporter.
