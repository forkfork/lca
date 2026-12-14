# Sequential test output across Go and Node

**Decision — hold for independent validation.** The candidate cleared the
[screen gates](../../evals/theories/frozen/astra63_passblocks_1215.json)
on intentionally repetitive fixtures. There was no activation on the
available local command history. Keep it outside production.

## Evidence

The previous directlines-1215 cell 5 request 2 had 51 ordinary passing
lines. Cell 3 included multiline descriptions. To avoid guessing which
descriptions are disposable, this candidate targets a narrower structure.
On direct Go and Node test commands, keep the endpoints and mark the
number omitted for blocks of at least ten consecutive numeric case names
with a shared prefix. Allow a trailing duration. Only Go RUN and PASS
rows and Node spec pass rows qualify. Other lines break the block.
The marker loses individual timings. This cannot reliably distinguish
arbitrary program output that imitates a test runner.

Both fixtures use synthetic numbered tests, real runners and a seeded
boundary error. Go has a failing delivery subtest among 140. Node has a
failing exact multiple after 180 passing allocations. The live agent must
reproduce the regression, patch one file, verify and report the failing
name and observed and expected values. Preflight checked good and broken
code, scope violations, missing verification, interrupted blocks, warning
retention, truncation and unrelated commands.

Astra 6.3 high priority, high effort, seed 1287, opposite coding arm orders.
Both arms use the d9d7044 checkout with the current local checkpoint and
shell fixes. Only the trial changes direct model messages. Raw events kept
the full listings. All six runs passed independent grades and activation
audits. The frozen hashes verified, offline regrading matched the live log,
and manual review confirmed correct values and passing reports in all
four coding responses. Artifacts are in ~/.local/state/lca/experiments/passblocks-1215.
The cost proxy uses 10/1/50 per million uncached input, cached input and
output tokens. Differences below are trial minus base.

| Coding totals | Base | Trial | Change |
|---|---:|---:|---:|
| Gross tokens | 87,903 | 72,391 | −17.6% |
| Proxy | 0.308031 | 0.245463 | −20.3% |
| Seconds | 22.560 | 26.173 | +16.0% |
| Model responses | 8 | 8 | 0 |
| Tools | 10 | 10 | 0 |

Gross savings were 20.8% for Go and 14.1% for Node. Both took longer
in this single pair per task. These results cannot establish a speed gain.

## Applicability

Offline replay of 43 run results from 17 local JSONL logs found no matches
and no direct Go or Node test commands. This sample cannot estimate uptake
among Go or Node developers. The two suite results at 4:5 and 5:4 in the
20261213-144232 trace shared 61 of 65 lines across turns. Across the
sample only one exact command repeated within a turn, with 57 unchanged
bytes in matching line positions. Cross-turn comparisons found 2,454
unchanged bytes out of 89,469 command bytes including same-turn repeats.
This gives little support for adding state to compress repeated runs.

Reads accounted for 129,577 of 272,676 raw tool content bytes. Inspect
source read volume next. Bytes do not measure billed tokens or waste.
The coverage, overlap and distribution scripts are beside the frozen runs.

| Task | Arm | Grade | responses | tools | input | cached | output | gross | seconds | proxy | Operations |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 simple_prompt | base | True | 1 | 0 | 7711 | 3840 | 5 | 7716 | 2.517 | 0.0428 |  |
| 1 simple_prompt | trial | True | 1 | 0 | 7711 | 3840 | 5 | 7716 | 1.567 | 0.0428 |  |
| Difference | | | 0 | 0 | 0 | 0 | 0 | 0 | -0.951 | 0.0 | |
| 2 rates | trial | True | 4 | 5 | 36409 | 28124 | 355 | 36764 | 11.98 | 0.128724 | apply_patch 1, read 2, run 2 |
| 3 rates | base | True | 4 | 5 | 46047 | 34548 | 363 | 46410 | 10.979 | 0.167688 | apply_patch 1, read 2, run 2 |
| Difference | | | 0 | 0 | -9638 | -6424 | -8 | -9646 | 1.002 | -0.038964 | |
| 4 spans | base | True | 4 | 5 | 41121 | 32163 | 372 | 41493 | 11.581 | 0.140343 | apply_patch 1, read 2, run 2 |
| 5 spans | trial | True | 4 | 5 | 35257 | 28259 | 370 | 35627 | 14.193 | 0.116739 | apply_patch 1, read 2, run 2 |
| Difference | | | 0 | 0 | -5864 | -3904 | -2 | -5866 | 2.612 | -0.023604 | |
