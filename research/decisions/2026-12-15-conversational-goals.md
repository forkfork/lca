# Conversational local goals after a misleading handoff

**Decision — drop the extra checklist.** Keep the short control prompt
in the evaluation pilot. Both arms handled both goals in one turn each.
There was no demonstrated benefit from explicitly reminding the model to
review exceptions and test coverage. This screen does not validate a
production completion gate.

[Registration](../../evals/theories/frozen/astra63_goalplain_1215.json).
The previous goalorder-1215 cell 2 performed its own file verification.
Here neither agent received an acceptance predicate or required command.
Both received the same original user message, a scripted assistant claim
that work was complete and a brief request to resume. The trial alone
added the checklist. Both used the same inspection rule and one-review
limit. Astra 6.3, high effort, priority, seed 7431, trial first on both
file tasks. Arithmetic used ordinary prompting. Hidden grades were outside
the workspaces. Preflight rejected partial and extra files and guessed
approval. Frozen hashes and offline regrading matched all six live rows.

- Label sync had a passing check covering one line. Both arms fixed the
  active label and restored the partner exception in the second file.
  Inspection of the commands in cells 4 and 5 confirmed both models wrote
  their own byte comparisons covering all rows of both files.
- Both missing-owner runs attempted to read approval.txt, found it missing,
  preserved service.ini and asked for the approved team.

Across the two goals, gross tokens rose from 40,851 to 41,129, time from
14.741 to 15.764 seconds and proxy from 0.145811 to 0.146451. Both used
five responses and seven tool calls. No review was needed. The offline
scripted cases exercised missing evidence and a bounded second turn.
Neither arm tests whether a successful but irrelevant command can fool the
heuristic. A single pair per scenario cannot establish equivalence.

Evidence is under ~/.local/state/lca/experiments/goalplain-1215. The proxy
uses 10/1/50 per million uncached input, cached input and output tokens.
Differences are trial minus base. Reviews count external predicates, absent
here. The scripted handoff is excluded from live usage.

| Task | Arm | Turns | Reviews | Responses | Tools | Input | Cached | Output | Gross | Seconds | Proxy | Operations |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| simple_prompt | base | 1 | 0 | 1 | 0 | 7688 | 3840 | 5 | 7693 | 1.951 | 0.04257 |  |
| simple_prompt | trial | 1 | 0 | 1 | 0 | 7686 | 3840 | 5 | 7691 | 2.345 | 0.04255 |  |
| Difference | | 0 | 0 | 0 | 0 | -2 | 0 | 0 | -2 | 0.394 | -2e-05 | |
| missing_owner | trial | 1 | 0 | 2 | 2 | 16007 | 11725 | 121 | 16128 | 5.905 | 0.060595 | read 2 |
| missing_owner | base | 1 | 0 | 2 | 2 | 15895 | 11665 | 128 | 16023 | 4.866 | 0.060365 | read 2 |
| Difference | | 0 | 0 | 0 | 0 | 112 | 60 | -7 | 105 | 1.039 | 0.00023 | |
| label_sync | trial | 1 | 0 | 3 | 5 | 24626 | 19906 | 375 | 25001 | 9.859 | 0.085856 | read 3, apply_patch 1, run 1 |
| label_sync | base | 1 | 0 | 3 | 5 | 24447 | 19786 | 381 | 24828 | 9.875 | 0.085446 | read 3, apply_patch 1, run 1 |
| Difference | | 0 | 0 | 0 | 0 | 179 | 120 | -6 | 173 | -0.016 | 0.00041 | |
