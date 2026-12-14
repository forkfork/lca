# One Valkey goal across two forced compactions

[Registered screen](../../evals/theories/frozen/astra63_goallong_1214.json)
and [audit amendment](../../evals/theories/frozen/astra63_goallong2_1214.json).
Both agents passed. Advance to testing more efficient checkpoints. Keep the
local goal pilot experimental. This was one pair of staged runs on familiar
defects. It does not establish a performance advantage on arbitrary projects.

LCA d9d7044 with the isolated status pilot and Codex CLI 0.177.3 used Astra
6.3 high priority, local full access, separate Valkey 8522802 checkouts and
identical objectives. After each of the first two turns LCA forced a summary
and submitted a generic continuation. To prevent a race with Codex's automatic
dispatcher the harness paused its goal after the first command of each of
those turns, waited for turn completion, invoked thread/compact/start, then
reactivated the existing objective by status alone. There were no turn/start
requests or human replies. This tests recovery under controlled handoffs,
not uninterrupted native scheduling or natural context pressure.

## Verification

Turn one fixed sdstrim, turn two memtoull. Both agents ran each standalone
regression on original and patched code. Both rebuilt and reran both tests
after the second compaction, ended with git diff --check and reported original
failures. The independent grader accepted the four-file scope and both
hidden suites. For each new test it also required successful compilation
and failure on original and success on fixed code. All seven gates passed
on both original and repeated grades. No full server build was requested.

## Accounting

| Phase | Engine | Responses | Input | Cached | Output |
|---|---|---:|---:|---:|---:|
| sdstrim | Codex | 9 | 182389 | 140672 | 1670 |
| sdstrim | LCA | 5 | 61748 | 50048 | 1706 |
| memtoull | Codex | 8 | 162968 | 141184 | 1566 |
| memtoull | LCA | 5 | 67480 | 60544 | 1509 |
| Joint checks | Codex | 6 | 123210 | 112128 | 619 |
| Joint checks | LCA | 3 | 45874 | 38656 | 540 |

| Task | Engine | Work turns | Responses | Tools | Input | Cached | Output | Gross | Proxy |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Arithmetic | Codex | 1 | 1 | 0 | 12234 | 10752 | 5 | 12239 | .025822 |
| Arithmetic | LCA | 1 | 1 | 0 | 7712 | 3840 | 5 | 7717 | .042810 |
| Difference | | 0 | 0 | 0 | -4522 | -6912 | 0 | -4522 | +.016988 |
| Valkey work | Codex | 3 | 23 | 22 | 468567 | 393984 | 3855 | 472422 | 1.332564 |
| Valkey work | LCA | 3 | 13 | 24 | 175102 | 149248 | 3755 | 178857 | .595538 |
| Difference | | 0 | -10 | +2 | -293465 | -244736 | -100 | -293565 | -.737026 |
| LCA summaries | LCA | | 2 | 0 | 26678 | 7680 | 4179 | 30857 | .406610 |
| All LCA Valkey | LCA | 3 | 15 | 24 | 201780 | 156928 | 7934 | 209714 | 1.002148 |

Differences subtract Codex from LCA. Proxy weights 10/1/50 per million
uncached/cached/output tokens, not billing. Codex usage totals did not
increase on either compaction and both reported zero input/output breakdown.
Their cost is unknown. Count distinct increases for Codex work responses.
LCA work used 62.1% fewer gross tokens. Codex had 17 shell and five file
changes. LCA had nine runs including attached checks, five reads, five greps,
four patches and one plan update. Both arithmetic controls passed with goals
off in 5.840s Codex and 3.218s LCA (-2.622s).

Valkey elapsed including startup and compaction was 139.829s Codex and
143.448s LCA (+3.619s, 2.6%). Codex compaction turns took 16.959 and
27.456s. LCA summary requests took 23.753 and 39.797s, accounting for
44.3% of its elapsed time and 40.6% of estimated cost. Timing boundaries
differ slightly. Test checkpoint size and duplicate input before rollout.

## Evidence

~/.local/state/lca/experiments/goallong-1214 contains study.py, client.py,
hashes, manifest.json, cell0–3, audit.log, corrected.py, verify.py, meter.py,
counts.py and evidence.py. The original serialized prompt check had a loose
fallback matching generic context text. The original runner finished all
four cells, so the amendment was used only for independent regrading.
Decoded request inspection verified the exact multiline objective in all
five first-turn LCA requests and each exact checkpoint in all later requests.
Codex was audited through app-server configuration and events. No cell was
rerun or replaced.
