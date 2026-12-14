# Checkpoint efficiency on the final Valkey handoff

[Single-copy registration](../../evals/theories/frozen/astra63_goaldedup_1214.json).
Advance the duplicate removal to fresh validation. No production change.
The prior [two-compaction goal](2026-12-14-valkey-goal-compaction.md)
left the same four edited files before and after the third turn. Replay
starts from that state and regenerates the second summary with live Astra
6.3 high priority. It supplies the original operational suffix and a generic
continuation to a fresh local pilot session. This measures the last handoff,
not a whole project. Both arms must rebuild both tests on the final tree,
inspect changes, run git diff --check last, and report original failures.
An external grader checks scope, hidden cases, and regressions against fixed
and original code. Known-good and negative cases were checked before launch.

## Replace one redundant copy

Replace only the exact first 5,838-character summary inside the synthetic
conversation checkpoint with a pointer. Keep the dedicated previous-summary
block, operational state and all update instructions. Trial ran first on
Valkey. Both summaries led to all seven artifact gates passing. Both agents
reported the original four and fourteen failures, passed both fresh builds,
inspected the diff and both tests and passed the separate final check.
No edits. Each used three shell operations and two reads.

| Phase | Arm | Responses | Tools | Input | Cached | Output | Gross | Seconds | Proxy |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Arithmetic | Base | 1 | 0 | 7713 | 3840 | 5 | 7718 | 3.970 | .042820 |
| Arithmetic | Trial | 1 | 0 | 7714 | 3840 | 5 | 7719 | 2.117 | .042830 |
| Difference | | 0 | 0 | +1 | 0 | 0 | +1 | -1.853 | +.000010 |
| Summary | Base | 1 | 0 | 15128 | 3840 | 2747 | 17875 | 40.489 | .254070 |
| Summary | Trial | 1 | 0 | 13612 | 3840 | 2633 | 16245 | 39.184 | .233210 |
| Difference | | 0 | 0 | -1516 | 0 | -114 | -1630 | -1.305 | -.020860 |
| Summary + work | Base | 4 | 5 | 61172 | 37376 | 3289 | 64461 | 54.983 | .439786 |
| Summary + work | Trial | 4 | 5 | 59280 | 37120 | 3179 | 62459 | 53.476 | .417670 |
| Difference | | 0 | 0 | -1892 | -256 | -110 | -2002 | -1.506 | -.022116 |

Gross tokens fell 3.1%, above the registered 2% gate. Time fell 2.7% and
proxy 5.0%. One matched pair cannot estimate variance. Lower input is
expected from the exact deletion. Shorter generated output could be noise.
Differences subtract base from trial. Proxy weights are 10/1/50 per million
uncached input, cached input and output. Evidence in
~/.local/state/lca/experiments/goaldedup-1214 includes scripts, hashes,
manifest, requests, results, original grades and matching audit.log.

## Ask for a concise handoff

[Concise instruction registration](../../evals/theories/frozen/astra63_goalbrief_1214.json).
Advance this prompt to fresh validation first. Both arms kept both copies
of the previous checkpoint. The only change was replacing the update
template between the previous-summary block and existing obligations with
the following instruction.

> Write a concise, self-contained handoff for the next agent. Aim for 350 words. Use headings Goal, Constraints, Progress, Decisions, Next steps and Evidence. Merge the previous summary with new events. Keep the current objective, scope, prohibitions, precise paths, phase, blockers, remaining work and required verification. Preserve concrete before/after observations, counts, command outcomes and evidence references needed to answer the user. Include reproducible commands once. Omit repeated logs, code listings, superseded plans and disposable paths unless still needed. Prefer completeness over the word target.

| Phase | Arm | Responses | Tools | Input | Cached | Output | Gross | Seconds | Proxy |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Arithmetic | Base | 1 | 0 | 7713 | 3840 | 5 | 7718 | 2.067 | .042820 |
| Arithmetic | Trial | 1 | 0 | 7712 | 3840 | 5 | 7717 | 2.618 | .042810 |
| Difference | | 0 | 0 | -1 | 0 | 0 | -1 | +.551 | -.000010 |
| Summary | Base | 1 | 0 | 15126 | 3840 | 2648 | 17774 | 39.333 | .249100 |
| Summary | Trial | 1 | 0 | 14968 | 3840 | 910 | 15878 | 15.093 | .160620 |
| Difference | | 0 | 0 | -158 | 0 | -1738 | -1896 | -24.240 | -.088480 |
| Summary + work | Base | 4 | 5 | 60861 | 37120 | 3140 | 64001 | 52.119 | .431530 |
| Summary + work | Trial | 4 | 5 | 55618 | 25728 | 1476 | 57094 | 29.837 | .398428 |
| Difference | | 0 | 0 | -5243 | -11392 | -1664 | -6907 | -22.282 | -.033102 |

Base ran first. Combined elapsed fell 42.8%, above the registered 15%
gate. Gross tokens fell 10.8% and proxy 7.7%, despite fewer cached tokens.
Almost all the time gain came from generating a shorter summary. Resumed
work took 12.79s base and 14.74s trial. The soft target yielded 489
whitespace-separated words. It kept the outstanding joint rebuild and
inspection separate from prior passes, both original failure counts and
the exact final command. Both answers reported 4 and 14 original failures,
9 and 28 passing cases, and passed all seven gates. Each used three shell
operations and two reads. Regrading and request audits matched. Evidence
under ~/.local/state/lca/experiments/goalbrief-1214.

These are two separate screens on one checkpoint. Do not add the savings.
The operational suffix may help recover information in both arms. Next
validate on fresh sessions with stale verification, unresolved failures
and revised user constraints through multiple compactions before adoption.
