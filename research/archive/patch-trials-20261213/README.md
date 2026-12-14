# Disposable patch comparisons

From the checkout root with LCA's Lua dependencies available and Python 3.10+, run
`lua5.5 research/archive/patch-trials-20261213/demo.lua`. Expected mismatch counts are
2, 1 and 0. The demo also checks duplicate edits, malformed diffs and a failing A
alongside a successful B.

Only run trusted fixtures and edits. Temporary directories separate relative writes.
Python code can still access the host filesystem and network. The runner executes
three copies of a fixed probe, checks the original inputs again and leaves applying
the chosen patch to the agent.

The evals directory contains the source trial tool. registry.patch records its
registration in the frozen driver (zero context, TRIAL_ROOT pointed to the driver).
config.patch shows the tool changes for the earlier policy.json variant.
Neither tool loads in normal LCA sessions. See the [decision](../../decisions/2026-12-13-astra63-lab.md).

## Passing patch reuse

The [follow-up](../../decisions/2026-12-13-astra63-promote.md) used promote.patch
against the source trial driver. This zero-context patch is an experiment record
for the single-workspace eval process. It stores the latest comparison in memory.
A model can pass `@trial-A` or `@trial-B` to apply_patch after that alternative
exits successfully with zero mismatches. The reference is consumed on attempted
use. This assumes trusted probe output and a serial session. Labels refer to the
latest comparison only. Do not install this patch in a shared agent process.
