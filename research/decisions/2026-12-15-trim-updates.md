# Merge the progress update instructions

[Registration](../../evals/theories/frozen/astra63_trim_updates_1215.json)
and [replacement bullet](../archive/2026-12-15-prompts/trim-updates.txt).

In focusedvalid-1215/cell17 the current guide repeated two sets of update
instructions across requests 2–5 while the model successfully combined
planning, inspection, editing and verification. After the broader rewrite
regressed on orders, this screen changes only those overlapping bullets
(lines 74 and 81 of lua/agent/system_prompt.lua at fcc3639). One rule
retains the concrete opener and grounded updates alongside investigation.
It drops the socket example and explicit web-search restatement is
condensed. No new user actions, switches, tools or runtime states.

Astra 6.3 high priority, normal history. Seed 1234, simple first, one
adjacent pair per task. The 179 Python preflight tests passed and the
orders grader rejected the broken fixture and accepted a reference fix.
Evidence in ~/.local/state/lca/experiments/trim-1215 includes the runner,
requests, original grades and workspaces. SHA-256 of hashes is
`b2f61d29e08657794034775763641c9cdf994552244c6714e12b43da4f36e83d`.

Base is current, trial is merged. Differences are trial minus base.
Updates count nonempty text on nonfinal responses (slots). Proxy uses
$10/$1/$50 per million uncached input, cached input and output tokens.
Actual billing may differ. Each cell uses one user turn.

## Decision

Advance to fresh validation. Keep production unchanged. All four grades
passed and matched on replay. Hash and request audits passed. Simple input
fell 172 tokens (2.2%). Orders gross fell 21.6%, elapsed 10.1%, proxy 13.3%
and responses 14.3%. The total proxy across all attempts was $1.155.

Both arms gave substantive openers and updates in every nonfinal response.
Both identified snapshot replay from the README and transaction locking
after inspecting the implementation. No unsupported completion claims or
redundant loops were evident. Both passed the full suite after editing.
The trial combined its CLI patch and verification and used three fewer
reads. The baseline verified separately. Most of the token difference
comes from skipping a late request carrying a large history.

A single pair cannot attribute that batching choice to the wording.
The trial fits inside the earlier 108–121k baseline range and today's
control exceeds it. Repeat on fresh long tasks and investigations with
reversed order before changing the default. Web search was untested.

| Task | Arm | Grade | responses | tools | updates | slots | input | cached | output | gross | seconds | proxy | Operations |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 simple_prompt | trial | True | 1 | 0 | 0 | 0 | 7540 | 3840 | 5 | 7545 | 1.866 | 0.04109 |  |
| 1 simple_prompt | base | True | 1 | 0 | 0 | 0 | 7712 | 3840 | 5 | 7717 | 1.967 | 0.04281 |  |
| Difference | | | 0 | 0 | 0 | 0 | -172 | 0 | 0 | -172 | -0.1 | -0.00172 | |
| 2 multifile_order_cancellation_fixed_tests | base | True | 7 | 33 | 6 | 6 | 141981 | 115909 | 3940 | 145921 | 70.674 | 0.573629 | apply_patch 10, find 2, read 19, run 1, update_plan 1 |
| 3 multifile_order_cancellation_fixed_tests | trial | True | 6 | 30 | 5 | 5 | 110835 | 87405 | 3508 | 114343 | 63.512 | 0.497105 | apply_patch 10, find 2, read 16, run 1, update_plan 1 |
| Difference | | | -1 | -3 | -1 | -1 | -31146 | -28504 | -432 | -31578 | -7.162 | -0.076524 | |
