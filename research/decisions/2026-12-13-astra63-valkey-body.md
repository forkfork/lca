# Returning bounded C definitions from grep

**Advance to fresh validation.** [Registered screen](../../evals/theories/frozen/astra63_vkbody_1213.json), Astra 6.3 high priority. No production change. Both arms used normal model-selected verification. The verify arm alone expanded matching column-zero single-line C definitions through a standalone closing brace within 64 lines. This formatting heuristic can miss multiline signatures and expand unrelated matches. The existing output cap still applies.

All six launches passed original and independent grades. Hidden tests, requested scope, regression against original and fixed code, and diff checks passed for both fixes in each arm. Verification used standalone compilation, with build instructions in project guidance. No full Valkey build. Frozen trees, requests, trajectories, scripts and regrades remain in `~/.local/state/lca/experiments/astra63-vkbody-1213`. The only tree difference was source_evidence.lua. Activation was audited with inspect_body.py on the returned source ranges. The reused report script's inline-check and consecutive-shell warnings concern a different mechanism. The shell calls included preparation and checks against different revisions.

- memtoull (vk2 → vk3) expanded lines 240–244 to 240–295. Pre-edit rounds fell from two to one, reads from two to zero, responses from five to four. Uncached input rose from 11,429 to 18,348 despite lower gross input.
- sdstrim (vk5 → vk4) also returned the full target body. Both arms needed two pre-edit rounds, four reads and seven responses. Related helpers and headers still mattered. Both encountered a failing verification in response four and recovered. The treatment hit an unresolved _serverAssert when linking its test. All attempts are counted.

Across coding tasks responses fell 12 to 11, pre-edit rounds 4 to 3, input 164,518 to 149,964 and proxy 0.718078 to 0.653472. Tools stayed at 24. Elapsed rose 79.225 to 80.720 seconds and output 3,945 to 4,020. All registered screen gates passed. One observation per task and opposite cache effects limit confidence. Repeat on unseen tasks including broad searches where expansion might displace useful matches before changing defaults.

Rows follow launch order. Change subtracts base. Input includes cached tokens. Proxy weights per million are 10 uncached, 1 cached and 50 output.

| Cell | Arm | Task | Responses | Tools | Shell | Input | Cached | Uncached | Output | Seconds | Proxy | Tool counts |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 | verify | simple_prompt | 1 | 0 | 0 | 7698 | 3840 | 3858 | 12 | 3.271 | 0.04302 |  |
| 1 | base | simple_prompt | 1 | 0 | 0 | 7697 | 3840 | 3857 | 5 | 1.828 | 0.04266 |  |
| | | Change | 0 | 0 | 0 | 1 | 0 | 1 | 7 | 1.443 | 0.00036 | |
| 2 | base | valkey_util | 5 | 11 | 3 | 59301 | 47872 | 11429 | 1695 | 33.438 | 0.246912 | grep 3, find 1, run 3, read 2, apply_patch 2 |
| 3 | verify | valkey_util | 4 | 9 | 3 | 46252 | 27904 | 18348 | 1652 | 30.68 | 0.293984 | grep 3, find 1, run 3, apply_patch 2 |
| | | Change | -1 | -2 | 0 | -13049 | -19968 | 6919 | -43 | -2.758 | 0.047072 | |
| 4 | verify | valkey_sds | 7 | 15 | 4 | 103712 | 88448 | 15264 | 2368 | 50.04 | 0.359488 | grep 2, find 1, run 4, read 4, apply_patch 4 |
| 5 | base | valkey_sds | 7 | 13 | 3 | 105217 | 77056 | 28161 | 2250 | 45.787 | 0.471166 | grep 2, find 1, run 3, read 4, apply_patch 3 |
| | | Change | 0 | 2 | 1 | -1505 | 11392 | -12897 | 118 | 4.253 | -0.111678 | |
