# First search guidance on Valkey

**Drop the global hint.** The [registered comparison](../../evals/theories/frozen/astra63_vkfirstgrep_1213.json)
missed both response and input gates. The [Python screen](2026-12-13-astra63-firstgrep.md)
showed that replacing an initial header read could save a round trip. On Valkey
all eight coding runs already searched for the target in response one.

We compared stock d9d7044 against the same driver with one sentence appended
to read. Neither had experimental patch tools. The user named the function
and project instructions supplied the path and standalone test command.
We used Valkey 8522802fe32a9b92231c3a1dbf1592aa5722c753 and Astra 6.3 high
priority. Two fresh pairs per task reversed arm order between repeats.

All 12 runs passed original and independent grades. We checked outgoing requests,
tool descriptions and prompt delivery. All eight fixes stayed in scope, passed
hidden tests and showed a regression test failing on the original and passing
on the fix. Agents compiled and ran standalone tests and checked diffs.
The exercise excluded a full server build.

Coding totals for stock → guided were 20 → 23 responses (+15%), 39 → 48 tools,
244,108 → 291,948 input (+19.6%), 43,532 → 48,876 uncached, 6,665 → 7,119 output
(+6.8%), 136.06 → 144.34 seconds (+6.1%) and 0.969146 → 1.087782 estimated cost
(+12.2%). The threshold required at least two responses saved and lower input.

* sdstrim took 4 → 7 and 6 → 6 responses. In trial2 the guided arm read more
  source and recovered from an unresolved _serverAssert in the test. Stock
  also hit that linker issue in trial10. The first pair alone accounts for
  the pooled response increase and more than the net input increase.
* memtoull took 5 → 5 twice. First searches in src/util.c returned 6 → 38
  and 6 → 12 matches. All four runs still read more source before editing.

Two tasks cannot establish a general slowdown. The intended behavior already
occurred in every control, leaving no opportunity to save a first search.
For a future trial, sample stock traces where the first read missed a named
definition and test on fresh tasks in similar repositories.

Changes subtract stock from guided. Proxy rates are 10/1/50 per million
uncached, cached and generated tokens. Local evidence including frozen trees,
manifests, requests, trajectories, scripts and regrades is in
`~/.local/state/lca/experiments/astra63-vkfirstgrep-1213/`.

| Cell | Task | Arm | Passed | Responses | Tools | Attached | Patch failures | Input | Cached | Uncached | Output | Seconds | Proxy | Operations |
|---|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 | simple_prompt | trial | True | 1 | 0 | 0 | 0 | 7730 | 3840 | 3890 | 5 | 2.6 | 0.04299 |  |
| 1 | simple_prompt | base | True | 1 | 0 | 0 | 0 | 7705 | 3840 | 3865 | 5 | 2.061 | 0.04274 |  |
| | Change | | | 0 | 0 | 0 | 0 | 25 | 0 | 25 | 0 | 0.539 | 0.00025 |  |
| 2 | valkey_sds | trial | True | 7 | 13 | 1 | 0 | 94236 | 78720 | 15516 | 2121 | 44.19 | 0.33993 | apply_patch 3, find 1, grep 3, read 3, run 3 |
| 3 | valkey_sds | base | True | 4 | 8 | 0 | 0 | 44430 | 35712 | 8718 | 1326 | 28.333 | 0.189192 | apply_patch 2, find 1, grep 2, run 3 |
| | Change | | | 3 | 5 | 1 | 0 | 49806 | 43008 | 6798 | 795 | 15.857 | 0.150738 | apply_patch 1, find 0, grep 1, read 3, run 0 |
| 4 | valkey_util | trial | True | 5 | 10 | 2 | 0 | 60402 | 49536 | 10866 | 1405 | 28.183 | 0.228446 | apply_patch 2, find 1, grep 2, read 2, run 3 |
| 5 | valkey_util | base | True | 5 | 8 | 0 | 0 | 56705 | 46848 | 9857 | 1586 | 31.949 | 0.224718 | apply_patch 2, grep 3, read 1, run 2 |
| | Change | | | 0 | 2 | 2 | 0 | 3697 | 2688 | 1009 | -181 | -3.766 | 0.003728 | apply_patch 0, find 1, grep -1, read 1, run 1 |
| 6 | simple_prompt | base | True | 1 | 0 | 0 | 0 | 7704 | 3840 | 3864 | 5 | 2.216 | 0.04273 |  |
| 7 | simple_prompt | trial | True | 1 | 0 | 0 | 0 | 7730 | 3840 | 3890 | 5 | 2.19 | 0.04299 |  |
| | Change | | | 0 | 0 | 0 | 0 | 26 | 0 | 26 | 0 | -0.026 | 0.00026 |  |
| 8 | valkey_util | base | True | 5 | 9 | 0 | 0 | 58074 | 46848 | 11226 | 1705 | 34.374 | 0.244358 | apply_patch 2, grep 3, read 2, run 2 |
| 9 | valkey_util | trial | True | 5 | 12 | 0 | 0 | 59055 | 48512 | 10543 | 1631 | 32.213 | 0.235492 | apply_patch 2, grep 3, read 2, run 5 |
| | Change | | | 0 | 3 | 0 | 0 | 981 | 1664 | -683 | -74 | -2.161 | -0.008866 | apply_patch 0, grep 0, read 0, run 3 |
| 10 | valkey_sds | base | True | 6 | 14 | 1 | 0 | 84899 | 71168 | 13731 | 2048 | 41.404 | 0.310878 | apply_patch 3, find 1, grep 2, read 3, run 5 |
| 11 | valkey_sds | trial | True | 6 | 13 | 3 | 0 | 78255 | 66304 | 11951 | 1962 | 39.758 | 0.283914 | apply_patch 3, find 1, grep 3, read 2, run 4 |
| | Change | | | 0 | -1 | 2 | 0 | -6644 | -4864 | -1780 | -86 | -1.646 | -0.026964 | apply_patch 0, find 0, grep 1, read -1, run -1 |
