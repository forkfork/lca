# Cancellation during patch preparation

**Keep the patch cancellation fix. Withhold the attached checklist.** The [earlier screen](2026-12-27-plan-with-edit.md) measured tool events. Its 13.77% timing gain does not establish an opportunity to intervene.

## Offline checklist gate

Before testing, the offline protocol required an event-loop opportunity before writing and no mutation on cancellation, invalid or empty checklists, duplicate or late placement and restricted scope. A failure vetoed more live trials of this version. The scripted provider exercised the frozen prototype in fresh temporary workspaces. The tests used the real core, TUI state, tool executor and libuv callbacks. No actual approval was requested or granted.

| Scenario | Observation |
|---|---|
| Separate checklist | A queued callback ran before the edit started. |
| Attached checklist | The patch started before the queued callback ran. |
| Cancellation at checklist receipt | No file created. |
| Cancellation dispatched during setup | The callback ran before the target existed. The patch still created it. |
| Invalid, empty, duplicate, late or local-only | No file created. The prototype rejects even local-only attachments. |
| Missing update target | The error reached the next model request. |

In plan-patch-1227 cells 3 and 4, first patch starts followed the checklist result by 0.69 and 70.33 ms. The first edits finished by 24.26 and 70.41 ms. Controls had 4.71 and 6.91 seconds before the first edit. A headless replay of the recorded tool events at 110 columns, with the first frame 40 ms after the receipt, showed the first step at that frame in all four cases. This is a simulated frame schedule, not a measurement of an actual user's screen. Receipt alone does not guarantee time to read, interrupt or approve.

Historical opportunity check across 57 patch turns from 7 sessions and 6 working directories found 16 where a standalone plan was the last tool before the first patch in another response. Fifteen came from one directory. No prompts in that subset matched the simple explicit plan/approval keyword filter. That filter cannot establish intent or model uptake. Natural-choice speedup remains unverified. Do not run a paid efficacy trial on a candidate that fails the intervention gate. No checklist dispatch or approval behavior was added to LCA.

## Reproduction and fix in ordinary patches

On the current checkout without the prototype, schedule cancellation on the next libuv tick after patch start. The callback confirmed the target was still absent for creation or unchanged for update. The executor processes input while waiting for syntax validation and directory creation. A check before the batch action leaves a window in which cancellation has been observed but the file mutation still runs.

The fix checks the existing cooperative cancellation callback at commit entry, after validation, and again after directory setup before exclusive creation. Cancellation returns an error with summary `cancelled`. No new flags, tool arguments, dependencies, model requests or subprocesses. Existing stale-content checks and exclusive creation remain in place.

| Temporary operations | Before | After |
|---|---:|---:|
| Cancelled text creates that wrote | 5/5 | 0/5 |
| Cancelled Python updates that wrote | 5/5 | 0/5 |
| Uncancelled operations completed | 10/10 | 10/10 |

The regression test covers creation during mkdir, update during syntax checking and delete after tool start. A separate three-file replay cancelled while preparing the second creation, verified rollback of the first update and absence of both new files. Its uncancelled control completed. These are constructed cases. No frequency estimate or latency gain is claimed.

This guard cannot undo a write already in progress, process input that has not reached the callback, or remove parent directories already made. It does not add an approval boundary. Roll back by removing the cancellation helper and two checks in lua/agent/tools/apply_patch.lua and the corresponding case in tests/test_parallel.lua, then rebuild locally.

Evidence lives under `~/.local/state/lca/experiments/checklist-gate-1227/` including protocol.md, probe.log, natural.py, frame.lua, cancellation.md, ordinary.lua, batch.lua, red.log and verification logs. Zero model-trial spend.

The new test failed before the change. Both focused suites (test_parallel and test_patch_protocol), make local, make test and git diff --check passed afterward. No push or commit.
