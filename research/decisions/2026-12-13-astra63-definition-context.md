# Focused definition context · 13 December 2026

Two separate Astra 6.3 high priority screens. Both use the same production base with optional patch verification. Only the verify arm changes source_evidence.lua. A grep with at most eight matches may extend a matched top-level C, Lua or Python definition through a closing line within 64 lines. This uses formatting heuristics and can misidentify boundaries. Synthetic nine-hit inputs stayed byte-identical in all three languages and focused fixtures expanded. The C check used Valkey memtoull offline. The [earlier live C screen](2026-12-13-astra63-valkey-body.md) used a different version without the eight-hit cutoff.

Frozen arms, manifests, graders, scripts, raw requests, trajectories, original grades and separate regrades are in `~/.local/state/lca/experiments/astra63-{xbody,locate}-1213`. Rows follow launch order. Changes subtract the paired base. Input includes cache hits. The proxy uses weights 10, 1 and 50 per million uncached input, cached input and output tokens. One pair per task gives little evidence about latency or cache variability.

## [Initial cross-language screen](../../evals/theories/frozen/astra63_xbody_1213.json)

**Do not advance.** All six grades passed, including required tests. Coding arms each used two pre-edit rounds, six responses and eight tools. Input rose 56,609 to 57,653 (+1.8%), proxy rose 0.205116 to 0.212048 (+3.4%) and elapsed fell 19.161 to 18.742 seconds (−2.2%).

In vk2 the Python result covered lines 1376–1419. The control in vk3 already got the bug at lines 1399–1403 from a separate match. Both edited in response two. Lua vk4 and vk5 both opened the two files directly, leaving the treatment inactive. This cannot establish a Lua tie. The second screen changes fixtures to test discovery without naming an implementation path.

| Cell | Arm | Task | Responses | Tools | Shell | Input | Cached | Uncached | Output | Seconds | Proxy | Tool counts |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 | base | simple_prompt | 1 | 0 | 0 | 7699 | 3840 | 3859 | 5 | 2.035 | 0.04268 |  |
| 1 | verify | simple_prompt | 1 | 0 | 0 | 7697 | 3840 | 3857 | 5 | 3.732 | 0.04266 |  |
| | | Change | 0 | 0 | 0 | -2 | 0 | -2 | 0 | 1.697 | -2e-05 | |
| 2 | verify | splits | 3 | 4 | 1 | 29381 | 22016 | 7365 | 315 | 9.8 | 0.111416 | grep 2, apply_patch 1, run 1 |
| 3 | base | splits | 3 | 4 | 1 | 28342 | 21504 | 6838 | 304 | 10.084 | 0.105084 | grep 2, apply_patch 1, run 1 |
| | | Change | 0 | 0 | 0 | 1039 | 512 | 527 | 11 | -0.284 | 0.006332 | |
| 4 | base | lua_number | 3 | 4 | 1 | 28267 | 21632 | 6635 | 241 | 9.077 | 0.100032 | read 2, apply_patch 1, run 1 |
| 5 | verify | lua_number | 3 | 4 | 1 | 28272 | 21632 | 6640 | 252 | 8.942 | 0.100632 | read 2, apply_patch 1, run 1 |
| | | Change | 0 | 0 | 0 | 5 | 0 | 5 | 11 | -0.135 | 0.0006 | |

## [Source discovery screen](../../evals/theories/frozen/astra63_locate_1213.json)

**Advance to repeated validation.** All six original and independent grades passed, including hidden checks, edit scope and requested tests. In a copied LCA Lua tree with a seeded number_field defect, vk3 returned lines 69–81 and removed the follow-up read in vk2. In more-itertools with a seeded first() defect, vk5 returned lines 198–252 and removed the read in vk4. The latter range also covered a neighboring function, illustrating the risk of excess expansion. Both treatment runs edited and checked the fix in response two.

Coding pre-edit rounds fell 4 to 2, responses 8 to 6 (−25%), tools 10 to 8, gross input 69,886 to 51,960 (−25.7%), output 614 to 541, proxy 0.203096 to 0.181466 (−10.7%) and seconds 21.848 to 18.486 (−15.4%). Uncached input was essentially unchanged at 11,390 versus 11,384. These discovery tasks were selected after the inactive initial screen and cannot estimate typical savings. Keep the installed version unchanged until repeated independent tasks cover direct hits, discovery, many definitions and large outputs near the size cap.

| Cell | Arm | Task | Responses | Tools | Shell | Input | Cached | Uncached | Output | Seconds | Proxy | Tool counts |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 | base | simple_prompt | 1 | 0 | 0 | 7696 | 3840 | 3856 | 5 | 2.363 | 0.04265 |  |
| 1 | verify | simple_prompt | 1 | 0 | 0 | 7699 | 3840 | 3859 | 5 | 2.018 | 0.04268 |  |
| | | Change | 0 | 0 | 0 | 3 | 0 | 3 | 0 | -0.345 | 3e-05 | |
| 2 | base | lua_negative | 4 | 5 | 1 | 33520 | 28288 | 5232 | 306 | 10.404 | 0.095908 | grep 1, read 2, apply_patch 1, run 1 |
| 3 | verify | lua_negative | 3 | 4 | 1 | 24639 | 19200 | 5439 | 242 | 9.064 | 0.08569 | grep 1, read 1, apply_patch 1, run 1 |
| | | Change | -1 | -1 | 0 | -8881 | -9088 | 207 | -64 | -1.34 | -0.010218 | |
| 4 | base | py_first | 4 | 5 | 1 | 36366 | 30208 | 6158 | 308 | 11.444 | 0.107188 | grep 2, read 1, apply_patch 1, run 1 |
| 5 | verify | py_first | 3 | 4 | 1 | 27321 | 21376 | 5945 | 299 | 9.422 | 0.095776 | grep 2, apply_patch 1, run 1 |
| | | Change | -1 | -1 | 0 | -9045 | -8832 | -213 | -9 | -2.022 | -0.011412 | |
