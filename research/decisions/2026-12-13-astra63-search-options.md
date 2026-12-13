# Search result experiments · 13 December 2026

Two separate six-launch screens with Astra 6.3 high priority. Each compared one representation with the current baseline on a simple control and fresh seeded Lua and Python faults. The same fixtures were reused for the second screen. Paired observations are single samples. Avoid cross-screen rankings. Frozen trees, scenario prompts, scripts, hashes, provider requests, responses, trajectories and independent regrades are in `~/.local/state/lca/experiments/astra63-{onebody,rawgrep}-1213`. Changes subtract the matching base. Input includes cached tokens. Proxy weights per million are 10 uncached, 1 cached and 50 output.

## [One short definition per search](../../evals/theories/frozen/astra63_onebody_1213.json)

**Drop this version.** Six original and independent grades passed. Required tests ran. Only one target activated. For last(), vk5 returned lines 225–252 and saved a response compared with vk4. For json.field, vk2 searched for the word field and got 39 matches, above the eight-hit threshold. Its follow-up read covered lines 59–77. The control vk3 searched for field or null and saw the faulty condition directly. Its better result cannot be attributed to the treatment since they made different searches. Pre-edit rounds tied 3–3 and responses tied 7–7. Tools fell 10 to 9. Input fell 64,713 to 64,525 (−0.3%), time 23.198 to 22.477 seconds (−3.1%) and proxy 0.222120 to 0.213536 (−3.9%).

The offline cap.lua reproduction showed a flaw in the prior locate prototype. A 45-line body with long lines hid a later match at the 20,000-byte cap. Falling back to the baseline on overflow restored the second match with byte-identical 1,279-byte output. A separate test with adjacent first and last definitions shortened the expanded range from 198–252 to 198–229. Keep the overflow test for future exploration. Neither prototype is in production.

| Cell | Arm | Task | Responses | Tools | Shell | Input | Cached | Uncached | Output | Seconds | Proxy | Tool counts |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 | verify | simple_prompt | 1 | 0 | 0 | 7696 | 3840 | 3856 | 5 | 1.787 | 0.04265 |  |
| 1 | base | simple_prompt | 1 | 0 | 0 | 7698 | 3840 | 3858 | 12 | 9.217 | 0.04302 |  |
| | | Change | 0 | 0 | 0 | -2 | 0 | -2 | -7 | -7.43 | -0.00037 | |
| 2 | verify | lua_bool | 4 | 5 | 1 | 37648 | 30976 | 6672 | 405 | 12.967 | 0.117946 | grep 1, read 2, apply_patch 1, run 1 |
| 3 | base | lua_bool | 3 | 4 | 1 | 27221 | 20992 | 6229 | 395 | 10.078 | 0.103032 | grep 1, read 1, apply_patch 1, run 1 |
| | | Change | 1 | 1 | 0 | 10427 | 9984 | 443 | 10 | 2.889 | 0.014914 | |
| 4 | base | py_last | 4 | 6 | 1 | 37492 | 30848 | 6644 | 436 | 13.12 | 0.119088 | grep 2, read 2, apply_patch 1, run 1 |
| 5 | verify | py_last | 3 | 4 | 1 | 26877 | 21120 | 5757 | 338 | 9.51 | 0.09559 | grep 2, apply_patch 1, run 1 |
| | | Change | -1 | -2 | 0 | -10615 | -9728 | -887 | -98 | -3.61 | -0.023498 | |

## [Literal code inside grep ranges](../../evals/theories/frozen/astra63_rawgrep_1213.json)

**Drop.** The treatment removed per-line numbers and tags from grep output while preserving range headers and ordinary read labels. Literal output reached both coding runs. All six grades and independent regrades passed, with no failed patches. Coding input rose 72,633 to 80,903 (+11.4%), elapsed 24.486 to 25.128 seconds (+2.6%) and proxy 0.227290 to 0.271072 (+19.3%). Responses tied 8–8 and tool calls 12–12. Different search choices limit attribution. Lua vk5 made two searches returning 6,147 characters combined versus vk4's single 1,879-character result. Python vk2 ran a failing test before fixing it. Python vk3 instead had a malformed regex in response 1 and recovered on response 2. Both ran passing checks after editing.

A descriptive audit (rawgrep/count.py) over 227 saved Astra trajectories with results found one regex parse failure among 176 completed grep calls, based on structured errors followed by diagnostic classification. This convenience sample includes simple controls and repeated tasks. It gives little reason to add silent retries. No runtime changes.

| Cell | Arm | Task | Responses | Tools | Shell | Input | Cached | Uncached | Output | Seconds | Proxy | Tool counts |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 | base | simple_prompt | 1 | 0 | 0 | 7697 | 3840 | 3857 | 5 | 2.148 | 0.04266 |  |
| 1 | verify | simple_prompt | 1 | 0 | 0 | 7701 | 3840 | 3861 | 5 | 2.147 | 0.0427 |  |
| | | Change | 0 | 0 | 0 | 4 | 0 | 4 | 0 | -0.001 | 4e-05 | |
| 2 | base | py_last | 4 | 7 | 2 | 37792 | 30976 | 6816 | 469 | 13.077 | 0.122586 | grep 2, read 2, run 2, apply_patch 1 |
| 3 | verify | py_last | 4 | 7 | 1 | 39951 | 31872 | 8079 | 456 | 12.335 | 0.135462 | grep 3, read 2, apply_patch 1, run 1 |
| | | Change | 0 | 0 | -1 | 2159 | 896 | 1263 | -13 | -0.742 | 0.012876 | |
| 4 | base | lua_bool | 4 | 5 | 1 | 34841 | 29184 | 5657 | 379 | 11.409 | 0.104704 | grep 1, read 2, apply_patch 1, run 1 |
| 5 | verify | lua_bool | 4 | 5 | 1 | 40952 | 32640 | 8312 | 397 | 12.793 | 0.13561 | grep 2, read 1, apply_patch 1, run 1 |
| | | Change | 0 | 0 | 0 | 6111 | 3456 | 2655 | 18 | 1.384 | 0.030906 | |
