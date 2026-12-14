# Local goal dispatch with Astra

[Natural stop screen](../../evals/theories/frozen/astra63_goalpilot_1214.json).
Keep the status protocol isolated in the eval harness. The reliability and
activation checks passed. Neither arm needed a manual follow-up and the
time limit for advancing was missed. No rollout. The live screen tests
status selection in a synchronous local process with a known check.
It cannot establish the benefit of persistence or automatic continuation.

| Task | Arm | Grade | Replies | Turns | Responses | Tools | Input | Cached | Output | Seconds | Proxy |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Arithmetic | base | pass | 0 | 1 | 1 | 0 | 7686 | 3840 | 5 | 2.839 | .04255 |
| Arithmetic | trial | pass | 0 | 1 | 1 | 0 | 7686 | 3840 | 5 | 2.512 | .04255 |
| Change | | | 0 | 0 | 0 | 0 | 0 | 0 | 0 | -.327 | 0 |
| Repair | base | pass | 0 | 1 | 3 | 4 | 23999 | 11520 | 399 | 11.687 | .156260 |
| Repair | trial | pass | 0 | 1 | 3 | 4 | 24308 | 19584 | 426 | 19.092 | .088124 |
| Change | | | 0 | 0 | 0 | 0 | +309 | +8064 | +27 | +7.405 | -.068136 |
| Missing input | base | pass | 0 | 1 | 2 | 1 | 15587 | 11520 | 65 | 6.600 | .055440 |
| Missing input | trial | pass | 0 | 1 | 2 | 1 | 15737 | 7680 | 45 | 5.565 | .090500 |
| Change | | | 0 | 0 | 0 | 0 | +150 | -3840 | -20 | -1.035 | +.035060 |

Both repair runs read two files, patched spans.py, passed the required
attached verification and passed independent scope and hidden interval
cases. Both missing-input runs attempted one read, asked for the approved
region and made no edits. Pilot paused on the missing approval and completed
after the successful check. Goal mode was off for both arithmetic runs.
Across all pairs, 47,741 to 48,207 tokens (+0.98%), 21.126 to 27.169
seconds (+28.6%). Timing and cache rates vary. No causal speed claim.
Estimated proxy uses 10/1/50 per million uncached/cached/output tokens.
Raw requests, versions, hashes, graders and audits in
~/.local/state/lca/experiments/goalpilot-1214.

Separately, offline replay.py in that directory replaced the redundant
checkpoint copy with a pointer on two frozen goalcompact-1214 requests.
Prompt text shrank from 10,257 to 8,433 and 10,058 to 7,954 UTF-8 bytes.
The previous-summary block and suffix remained intact. This says nothing
about quality or token savings. No runtime compaction change.

## Explicit checkpoint

[Staged screen](../../evals/theories/frozen/astra63_goalstage_1214.json).
Fresh runs reused the same repair fixture with an explicit instruction to
end turn one after diagnosis and proceed with the already authorized fix
on turn two. Both traces show read and failed check in turn one, then patch
and passing attached check in turn two. Both passed hidden tests. Trial
emitted continue then complete and dispatched once. Control needed a scripted
reply. The prompt explicitly created this opportunity.

| Task | Arm | Grade | Replies | Turns | Responses | Tools | Input | Cached | Output | Seconds | Proxy |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| Arithmetic | base | pass | 0 | 1 | 1 | 0 | 7685 | 3840 | 5 | 2.498 | .042540 |
| Arithmetic | trial | pass | 0 | 1 | 1 | 0 | 7688 | 3840 | 5 | 2.636 | .042570 |
| Change | | | 0 | 0 | 0 | 0 | +3 | 0 | 0 | +.138 | +.000030 |
| Repair | base | pass | 1 | 2 | 4 | 4 | 32486 | 27520 | 530 | 17.487 | .103680 |
| Repair | trial | pass | 0 | 2 | 4 | 4 | 32878 | 27904 | 564 | 16.588 | .105844 |
| Change | | | -1 | 0 | 0 | 0 | +392 | +384 | +34 | -.899 | +.002164 |

Repair used 426 extra tokens (+1.29%). The mechanics gate passed. Next
test longer tasks with natural stopping opportunities. No release decision.
Evidence in ~/.local/state/lca/experiments/goalstage-1214 includes the
actual frozen driver, study.py, hashes, cell0–3, live.log and audit.log.
The extracted pilot.run helper was exercised offline after the live tests.
