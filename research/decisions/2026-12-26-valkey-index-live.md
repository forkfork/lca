# Keep index opt-in. Drop this task pair as a discovery test.

The [fresh screen](../../evals/theories/frozen/valkey_index_1226_v2.json)
passed all six independent regrades. Every serialized request had the
registered tools, model (gpt-6.3-astra), high reasoning and priority tier.
**Zero index calls.** Both coding treatments used grep and read. No
evidence the model benefits from outlines here. No adoption or runtime
change. No additional treatment code was added for this screen.

| Task | Index | Responses | Tools | Input | Cached | Uncached | Output | Seconds | Proxy USD |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Simple | off | 1 | 0 | 7254 | 3840 | 3414 | 5 | 3.539 | .038230 |
| Simple | on | 1 | 0 | 7291 | 3840 | 3451 | 5 | 3.783 | .038600 |
| sdstrim | off | 6 | 11 | 82299 | 69512 | 12787 | 1906 | 39.440 | .292682 |
| sdstrim | on | 5 | 12 | 61572 | 50668 | 10904 | 1762 | 33.924 | .247808 |
| Memory size | off | 5 | 10 | 55561 | 46201 | 9360 | 1419 | 29.560 | .210751 |
| Memory size | on | 5 | 10 | 55568 | 46277 | 9291 | 1427 | 29.502 | .210537 |

Coding proxy fell .503433 to .458345 (−.045088, −8.96%), short of 10%.
Coding time fell 69.000 to 63.426 s (−5.574, −8.08%). The sdstrim pair
accounts for .044874 of the difference and 5.516 s. One pair cannot
separate ordinary variation from a change in behaviour. Tool counts use
trajectory events including attached checks. Each patch passed hidden C
cases, diff and scope checks. Each regression ran successfully on the fix
and failed on original source. These are focused checks, not a full build.

In cells 4 and 5 transcript.log.jsonl 1:1, both models independently issued
the same grep for `memtoull|memtoll|memory size|ULLONG_MAX` in src/util.c.
Neither name was in the user prompt. The verification wrapper contained
the path but was read in that same batch, before results were available.
The task did not require broad discovery. A fresh screen should target
a symptom crossing module boundaries and grade the explanation against
specific call edges. Check natural baseline exploration before recruiting
tasks. Don't force index usage to measure voluntary uptake.

## Interrupted first screen

The [original screen](../../evals/theories/frozen/valkey_index_1226.json)
stopped on cell 2. The scope grader treated LCA job metadata as edits.
Both original grades are retained. The revised grader allows only a zero
length lock and validated empty job index at those paths. It rejected
unexpected jobs and extra files, and accepted the existing baseline fix
on separate regrade. The first screen had no index-enabled coding run.
It is excluded from the paired comparison.

| Task | Index | Responses | Tools | Input | Cached | Uncached | Output | Seconds | Proxy USD |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Simple | on | 1 | 0 | 7288 | 3840 | 3448 | 5 | 4.091 | .038570 |
| Simple | off | 1 | 0 | 7252 | 3840 | 3412 | 5 | 2.534 | .038210 |
| sdstrim | off | 6 | 12 | 68884 | 59395 | 9489 | 1810 | 36.936 | .244785 |

All nine attempts total .321565 + 1.038608 = 1.360173 proxy USD at
10/1/50 per million uncached/cached/output tokens. Actual billing unknown.
Excludes priority surcharges and external grading. No hosted searches.

Evidence: ~/.local/state/lca/experiments/vk-index-1226 and sibling
vk-index-1226-v2 contain frozen engine, scenarios, manifests, runner,
contract, mocks, preflight, raw requests, logs, workspaces and regrades.
The second directory includes v1-regrade.json and report.py.
