# Size-based checkpoint updates on Valkey

[Registered screen](../../evals/theories/frozen/astra63_goalsize2_1214.json)
following [the smaller-task comparison](2026-12-14-checkpoint-validation.md).
Only updates with an existing summary and at least 12,288 bytes of serialized
conversation use the [concise instruction](2026-12-14-valkey-checkpoint-screens.md).
The measured text includes the synthetic checkpoint when present. It excludes
the separately appended previous-summary block and summary instructions.
There is no tool count gate, new model call or user option. This is a candidate
cutoff between earlier short and large examples, not an optimized threshold.
Offline checks exercised 4,096, 12,287, 12,288 and 24,576 bytes with and without
a previous summary. Small and initial summaries kept their original template.

## Method

Use two earlier LCA Astra Valkey trajectories from astra63-vkengines-n4-1213
cells 4 and 2, split after the first tool batch. Both arms share one live
initial checkpoint per task. Append the remaining recorded messages, final
answer and a new verification request to the checkpoint. Force a live update,
then resume with the original repaired workspace in a fresh local session.
These are replays of real tool histories with artificial compaction boundaries.
Time the update through final verification, excluding the shared first call.
Model is gpt-6.3-astra high priority on LCA d9d7044. No goal status prompt.
The continuing model is asked to rebuild, run, inspect, run git diff --check
last and report original failure evidence. Check unchanged artifacts, compile
the regression independently on original and patched code and run hidden C
cases. Review tool outcomes and answers separately.

The [first registration](../../evals/theories/frozen/astra63_goalsize_1214.json)
halted on a replay directory variable error before any Valkey model calls.
Both arithmetic cells passed at 7,713 input, 3,840 cached, five output,
one response and no tools, .04282 proxy each. Trial took 4.470s and base
1.816s. After an offline scripted replay the corrected registration used
fresh cells. Raw requests, engine copies, hashes, scripts and grades under
~/.local/state/lca/experiments/goalsize-1214 and goalsize2-1214.

## Decision

Advance to fresh validation. Keep production unchanged. The two conversations
were about 17 and 23 kB. Both activated the concise template only in the trial.
Both tasks passed all six grader gates in both arms and regrades matched.
Each run executed the fresh compile and regression, inspected the diff and
regression source, and ran the final separate diff check. Both arms preserved
the 14 original memtoull failures and the original sdstrim failure at line 25.
The concise SDS checkpoint also distinguished the resolved linker problem
from the leading-NUL bug at line 25.

Combined update plus continuation fell from 92.101s to 50.184s (−45.5%).
The individual improvements were 48.3% on memtoull and 42.4% on sdstrim.
Summary calls alone fell from 61.573s to 25.466s. Together they generated
1,501 tokens versus 4,091. Both trials also saved one work response for the
same tool count. Total gross fell from 125,992 to 91,400 (−27.5%), and
proxy from .714152 to .528144 (−26.0%). The two shared initial calls used
17,174 tokens and 30.971s, excluded from both totals.

The trial ran first in both pairs. The two tasks share one codebase and
handoff instruction. This does not establish the threshold's optimality or
the effect on an entire long project. Validate on different histories with
balanced order, including large updates with little tool output, smaller
updates just below the threshold, and multiple updates in the same run.
Differences subtract base from trial. Proxy weights are 10/1/50 per million
uncached input, cached input and output, not billing.

| Task | Arm | Grade | responses | tools | input | cached | output | gross | seconds | proxy | Operations |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 simple_prompt | trial | True | 1 | 0 | 7714 | 3840 | 5 | 7719 | 2.667 | 0.04283 |  |
| 1 simple_prompt | base | True | 1 | 0 | 7714 | 3840 | 5 | 7719 | 2.968 | 0.04283 |  |
| Difference | | | 0 | 0 | 0 | 0 | 0 | 0 | -0.301 | 0.0 | |
| 2 valkey_util | trial | True | 4 | 4 | 43547 | 28416 | 1131 | 44678 | 24.717 | 0.236276 | read 1, run 3 |
| 3 valkey_util | base | True | 5 | 4 | 59662 | 41088 | 2631 | 62293 | 47.853 | 0.358378 | read 1, run 3 |
| Difference | | | -1 | 0 | -16115 | -12672 | -1500 | -17615 | -23.136 | -0.122102 | |
| 4 valkey_sds | trial | True | 4 | 4 | 45605 | 24448 | 1117 | 46722 | 25.467 | 0.291868 | read 1, run 3 |
| 5 valkey_sds | base | True | 5 | 4 | 61283 | 41984 | 2416 | 63699 | 44.248 | 0.355774 | read 1, run 3 |
| Difference | | | -1 | 0 | -15678 | -17536 | -1299 | -16977 | -18.781 | -0.063906 | |

First checkpoints shared within each coding pair appear separately.

| Task | Arm | Grade | responses | tools | input | cached | output | gross | seconds | proxy | Operations |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 1 valkey_util | shared | | 1 | 0 | 7282 | 3840 | 935 | 8217 | 15.585 | 0.08501 | |
| 2 valkey_sds | shared | | 1 | 0 | 8056 | 3840 | 901 | 8957 | 15.386 | 0.09105 | |
