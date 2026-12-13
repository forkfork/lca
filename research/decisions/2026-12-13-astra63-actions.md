# Verification, patch recovery and prompt simplification

Three independently registered screens used commit 356c622, GPT-6.3 Astra high with priority service, adjacent randomized pairs within each screen and overlapping workers. All 16 cells passed their grades and separate-copy regrades. The coding fixtures rejected unmodified workspaces and accepted reference patches. The audit checked outgoing prompts, usage and successful post-patch unittest results. Timing and cache variation on a single pair per task limit inference. No defaults changed.

Evidence in `~/.local/state/lca/experiments/astra63-actions-1213/` includes setup.py, study.py, contract.py, metrics.py, hashes, frozen arms, manifests, transcripts, raw requests and workspaces. Cell numbers refer to the corresponding arm prefix, including controls. Proxy uses 10/1/50 per million uncached input, cached input and output tokens. Totals below exclude arithmetic. Changes subtract base. Attached counts successful patches supplying a check.

## [Refresh on context mismatch](../../evals/theories/frozen/astra63_refresh_actions_1213.json)

**Advance to fresh validation.** The earlier digest trial cell3/6 recovered immediately when given current source. Here the ordinary context matcher rejected a stale update in both cells without any digest or stored file state. The candidate appended the current update target from the same read only for Invalid Context errors on files up to 2,048 bytes without NUL. In refresh3 request four the function output contained the exact changed file. The next tool patched it successfully. The control issued a separate read. Both preserved the operator annotation and ran tests. Responses fell 6 → 5, input fell 17.1%, elapsed fell 23.6% and estimated cost fell 8.3%.

Test large files, missing and ambiguous anchors, permission boundaries, repeated concurrent edits and unrelated secrets before considering rollout. Prefer bounded matching lines over returning an entire file. The ordinary patch matcher only detects changes that invalidate context.

| Cell | Task | Arm | Passed | Responses | Tools | Attached | Patch failures | Input | Cached | Uncached | Output | Seconds | Proxy | Operations |
|---|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 | simple_prompt | base | True | 1 | 0 | 0 | 0 | 7715 | 3840 | 3875 | 5 | 2.195 | 0.04284 |  |
| 1 | simple_prompt | refresh | True | 1 | 0 | 0 | 0 | 7713 | 3840 | 3873 | 5 | 2.714 | 0.04282 |  |
| | Change | | | 0 | 0 | 0 | 0 | -2 | 0 | -2 | 0 | 0.519 | -2e-05 |  |
| 2 | stale_edit_recovery | base | True | 6 | 8 | 1 | 1 | 50216 | 44800 | 5416 | 383 | 17.569 | 0.11811 | apply_patch 2, find 2, read 3, run 1 |
| 3 | stale_edit_recovery | refresh | True | 5 | 7 | 1 | 1 | 41626 | 36224 | 5402 | 362 | 13.425 | 0.108344 | apply_patch 2, find 2, read 2, run 1 |
| | Change | | | -1 | -1 | 0 | 0 | -8590 | -8576 | -14 | -21 | -4.144 | -0.009766 | apply_patch 0, find 0, read -1, run 0 |

## [Explicit verification reminder](../../evals/theories/frozen/astra63_attach_actions_1213.json)

**Drop.** The earlier Valkey reuse cell2/4 ran verification separately. Here both configurations already attached both documented checks, leaving no opportunity for improvement on this metric. The reminder saved one response (9 → 8), 12.8% input, 24.4% elapsed and 12.8% estimated cost, but the difference came from inspection. In attach2 the control read tests and a single source line after grep. In attach3 grep supplied enough context. Both repeated-text tasks took checksums before mutation to verify preservation. Those shell calls were useful.

| Cell | Task | Arm | Passed | Responses | Tools | Attached | Patch failures | Input | Cached | Uncached | Output | Seconds | Proxy | Operations |
|---|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 | simple_prompt | base | True | 1 | 0 | 0 | 0 | 7715 | 3840 | 3875 | 5 | 2.464 | 0.04284 |  |
| 1 | simple_prompt | attach | True | 1 | 0 | 0 | 0 | 7746 | 3840 | 3906 | 5 | 2.412 | 0.04315 |  |
| | Change | | | 0 | 0 | 0 | 0 | 31 | 0 | 31 | 0 | -0.052 | 0.00031 |  |
| 2 | multi_location_edit | base | True | 5 | 8 | 1 | 0 | 44779 | 38400 | 6379 | 499 | 18.771 | 0.12714 | apply_patch 1, find 2, grep 1, read 3, run 1 |
| 3 | multi_location_edit | attach | True | 4 | 6 | 1 | 0 | 34574 | 28800 | 5774 | 476 | 13.515 | 0.11034 | apply_patch 1, find 2, grep 1, read 1, run 1 |
| | Change | | | -1 | -2 | 0 | 0 | -10205 | -9600 | -605 | -23 | -5.256 | -0.0168 | apply_patch 0, find 0, grep 0, read -2, run 0 |
| 4 | repeated_text_edit | attach | True | 4 | 7 | 1 | 0 | 34509 | 28544 | 5965 | 491 | 15.623 | 0.112744 | apply_patch 1, find 2, read 2, run 2 |
| 5 | repeated_text_edit | base | True | 4 | 7 | 1 | 0 | 34464 | 28416 | 6048 | 793 | 19.746 | 0.128546 | apply_patch 1, find 1, ls 1, read 2, run 2 |
| | Change | | | 0 | 0 | 0 | 0 | 45 | 128 | -83 | -302 | -4.123 | -0.015802 | apply_patch 0, find 1, ls -1, read 0, run 0 |

## [Remove four overlapping instructions](../../evals/theories/frozen/astra63_lean_actions_1213.json)

**Advance to broader simplification tests.** Transfer cell10/4 patched directly. This candidate removes separate directions to batch implementation with tests, combine same-file hunks, group imports with body replacements, and avoid narration-only tool rounds. The general batching instructions and patch schema remain. No new user or runtime obligations. Both arms used nine responses, fifteen tools, two successful attached checks and zero patch failures. Input fell 1.1%, output increased by 111 tokens, cost rose 0.4% and elapsed rose 8.8%. Each opening prompt saved 125 tokens on arithmetic. Test multi-file implementations with new tests, dependent import changes and long conversations before removing these instructions.

| Cell | Task | Arm | Passed | Responses | Tools | Attached | Patch failures | Input | Cached | Uncached | Output | Seconds | Proxy | Operations |
|---|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 | simple_prompt | lean | True | 1 | 0 | 0 | 0 | 7590 | 3840 | 3750 | 5 | 2.224 | 0.04159 |  |
| 1 | simple_prompt | base | True | 1 | 0 | 0 | 0 | 7715 | 3840 | 3875 | 5 | 2.041 | 0.04284 |  |
| | Change | | | 0 | 0 | 0 | 0 | -125 | 0 | -125 | 0 | 0.183 | -0.00125 |  |
| 2 | multi_location_edit | base | True | 5 | 8 | 1 | 0 | 44764 | 32768 | 11996 | 502 | 16.651 | 0.177828 | apply_patch 1, find 2, grep 1, read 3, run 1 |
| 3 | multi_location_edit | lean | True | 5 | 8 | 1 | 0 | 44246 | 37504 | 6742 | 560 | 18.961 | 0.132924 | apply_patch 1, find 2, grep 1, read 3, run 1 |
| | Change | | | 0 | 0 | 0 | 0 | -518 | 4736 | -5254 | 58 | 2.31 | -0.044904 | apply_patch 0, find 0, grep 0, read 0, run 0 |
| 4 | repeated_text_edit | base | True | 4 | 7 | 1 | 0 | 34265 | 28416 | 5849 | 482 | 14.781 | 0.111006 | apply_patch 1, find 1, ls 1, read 2, run 2 |
| 5 | repeated_text_edit | lean | True | 4 | 7 | 1 | 0 | 33882 | 23168 | 10714 | 535 | 15.245 | 0.157058 | apply_patch 1, find 1, ls 1, read 2, run 2 |
| | Change | | | 0 | 0 | 0 | 0 | -383 | -5248 | 4865 | 53 | 0.464 | 0.046052 | apply_patch 0, find 0, ls 0, read 0, run 0 |
