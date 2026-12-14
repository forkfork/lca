# Verbose unittest output on direct shell calls

The final direct command in goalcode-1214/cell2/trajectory.json sent
7,038 bytes for 52 passing tests. LCA already removes simple passing lines
from attached verification. This pilot reused that formatter for direct
python3 -m unittest and python3 -B -m unittest commands in the model
message only. Original tool events retain the listings.

Two new regressions in previously used projects exercise a missing strict
chunk error and a wrong status in currency totals. Each arm must reproduce,
patch, verify and report the failing name and passing count. Grading checks
the file scope, unmodified suite, separate hidden edge cases, actual tool
results and final report. Offline probes exercised warnings, tracebacks,
truncation and unrelated commands. Both known fixes passed and both
broken fixtures failed preflight grading as expected.

Astra 6.3 high effort, priority, d9d7044 with current local checkpoint
and shell fixes. Seed 1285 drew trial first for every pair. Differences
are trial minus base. The proxy uses 10/1/50 per million uncached input,
cached input and output tokens. Raw requests, responses, fixtures, grades,
manifests and frozen source are in the corresponding directories under
~/.local/state/lca/experiments.

## First screen stopped on an audit error

[Registration](../../evals/theories/frozen/astra63_passlines_1215.json)
and passlines-1215. Cell 3 attached its final check to the patch.
The initial audit rejected an omission marker anywhere on a baseline
request, including this legitimate attached check. The corrected audit
reproduced all four original grades and distinguished direct and attached
outputs. The remaining two cells were never launched. These four rows
are separate from the fresh comparison.

| Task | Arm | Grade | responses | tools | input | cached | output | gross | seconds | proxy | Operations |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 simple_prompt | trial | True | 1 | 0 | 7712 | 3840 | 5 | 7717 | 2.067 | 0.04281 |  |
| 1 simple_prompt | base | True | 1 | 0 | 7711 | 3840 | 5 | 7716 | 2.067 | 0.0428 |  |
| Difference | | | 0 | 0 | 1 | 0 | 0 | 1 | -0.0 | 1e-05 | |
| 2 window | trial | True | 4 | 5 | 41254 | 32836 | 442 | 41696 | 11.832 | 0.139116 | apply_patch 1, read 2, run 2 |
| 3 window | base | True | 4 | 5 | 41929 | 33273 | 426 | 42355 | 12.884 | 0.141133 | apply_patch 1, read 2, run 2 |
| Difference | | | 0 | 0 | -675 | -437 | 16 | -659 | -1.052 | -0.002017 | |

## Fresh screen — advance to independent validation

[Registration](../../evals/theories/frozen/astra63_directlines_1215.json)
and directlines-1215. The audit checks direct function outputs separately
from attached checks. The source hashes verified and offline regrading
reproduced all six live rows. Both arms retained tracebacks, assertions,
failing test names and final counts. All six grades passed.

| Coding totals | Base | Trial | Change |
|---|---:|---:|---:|
| Gross tokens | 81,152 | 75,550 | −6.9% |
| Uncached input | 15,538 | 13,526 | −12.9% |
| Proxy | 0.260194 | 0.236386 | −9.15% |
| Seconds | 25.114 | 25.014 | −0.4% |
| Model responses | 8 | 8 | 0 |
| Tools | 10 | 10 | 0 |

The second provider requests for cells 4 and 5 show the orders failure
shrinking from 8,464 to 1,725 characters after removing 51 passing lines.
Cells 2 and 3 show a smaller reduction from 4,967 to 4,172 for iterators.
The formatter preserved 23 multiline descriptions and removed 12 simple
passes. Gross savings were 10.13% and 3.84% respectively. Time was nearly
unchanged. The screen cleared its registered 5% pooled token threshold.

Keep production unchanged. One trial per task with the same order provides
little information about variability. Before adoption test fresh repositories
in both orders and tasks that actually require passing names. The prototype
matches command prefixes, so compound commands and explicit requests for
complete output need safeguards. Multiline descriptions can contain user
diagnostics and should remain visible until separately evaluated.

| Task | Arm | Grade | responses | tools | input | cached | output | gross | seconds | proxy | Operations |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 simple_prompt | trial | True | 1 | 0 | 7712 | 3840 | 5 | 7717 | 1.917 | 0.04281 |  |
| 1 simple_prompt | base | True | 1 | 0 | 7710 | 3840 | 5 | 7715 | 1.867 | 0.04279 |  |
| Difference | | | 0 | 0 | 2 | 0 | 0 | 2 | 0.051 | 2e-05 | |
| 2 window | trial | True | 4 | 5 | 39588 | 32001 | 452 | 40040 | 12.583 | 0.130471 | apply_patch 1, grep 1, read 1, run 2 |
| 3 window | base | True | 4 | 5 | 41217 | 32910 | 424 | 41641 | 12.082 | 0.13718 | apply_patch 1, read 2, run 2 |
| Difference | | | 0 | 0 | -1629 | -909 | 28 | -1601 | 0.501 | -0.006709 | |
| 4 cancel | trial | True | 4 | 5 | 35164 | 29225 | 346 | 35510 | 12.431 | 0.105915 | apply_patch 1, read 2, run 2 |
| 5 cancel | base | True | 4 | 5 | 39135 | 31904 | 376 | 39511 | 13.032 | 0.123014 | apply_patch 1, read 2, run 2 |
| Difference | | | 0 | 0 | -3971 | -2679 | -30 | -4001 | -0.601 | -0.017099 | |
