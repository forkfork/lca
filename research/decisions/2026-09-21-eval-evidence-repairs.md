# Evaluation evidence repairs — 2026-09-21

Fixed before the fresh failure-context screen:

1. `verification_evidence.MUTATIONS` omitted `apply_patch`. A pass before a patch could incorrectly count as verification after the final mutation. Added patch recognition and a regression covering pass→patch (reject), patch→pass (accept), and unsuccessful patch (does not invalidate an earlier pass).
2. A final successful shell command could hide a Python traceback after a passing unittest summary. Reject such evidence even when the outer tool reports success; a later completed passing test summary still has its usual meaning.
3. The environment-recovery grader conditioned its diagnostic observation on outer shell failure. Added a shared `observed_diagnostic` helper independent of final status and a compound-success regression. It reports an event containing diagnostic evidence, not a count of shell subcommands or authenticated process receipts. Historical command/output cannot establish arbitrary command ordering.
4. The synthetic test-runner fixture expected three suites after the working runner had added a fourth local-install suite. Updated the fixture and expected result, preserving the new runner behavior.
5. A parallel-executor test expected job ID in the summary even though current job summaries can use names. It now checks the ID in content and the current name-or-ID summary contract. No job runtime behavior was changed.

Focused checks passed, followed by full `make check`. Logs: `/home/tim/git/ljev/test-repair-check-v2.log`, `/home/tim/git/ljev/parallel-repair.log`. Existing user changes were preserved.

A symmetric audit of all eight coding trajectories from the prior prefetch and environment screens found valid verification after their final edits under the corrected helper. Both broken-runtime arms contain one observed failure diagnostic, including the compound-success treatment. The earlier artifact pass conclusions stand; the earlier environment failure-avoidance mechanism remains unproven. Raw data and original grades were not overwritten. Audit: `/home/tim/git/ljev/lca-failure-context-screen/prior-evidence-reaudit.json`.

The corrections do not make arbitrary console text authoritative or parse general shell control flow. Future experiments needing exact per-process invocation/exit counts should record subprocess receipts, not infer counts from the outer shell status.
