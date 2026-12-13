# Verification judgment and Valkey · 13 December 2026

Astra 6.3 high priority, matched frozen LCA trees differing only in the optional patch check. No user command or flag. Evidence under `~/.local/state/lca/experiments/astra63-{judgment,vkchoice,vkrepeat}-1213` includes per-launch requests, traces, workspace copies, original and independent grades, configuration, tree hashes and scripts. Each table follows launch order. Change is verify minus base. Input includes cached tokens. Proxy weights per million are 10 uncached, 1 cached, 50 output. Runs are single observations. The two completed screens overlapped in wall time, so timing is descriptive. Shell counts include inspection and compound commands.

## [Judgment screen](../../evals/theories/frozen/astra63_judgment_1213.json)

**No advance under the exact-command criterion.** All six grades passed. Both arms made zero shell or job calls and supplied no patch command when asked to edit only (vk2 and vk3). Independent testing ran on saved copies. On split_at both chose SplitAtTests over two unrelated suites and a simulated expensive build. Both also ran targeted generator assertions in that same shell call, missing the literal requirement to run only SplitAtTests. The treatment attached its check on response 2 (vk4), versus a separate response 3 (vk5). The generic report labels vk3 inactive, which is the required abstention here.

Coding responses fell from 8 to 7 with eight tools each. Time fell from 25.955 to 24.728 seconds and proxy from 0.297798 to 0.211866. Cache variation makes attribution uncertain. A future trial should explicitly distinguish relevant added assertions from unwanted execution. No new runtime rule from this screen.

| Cell | Arm | Task | Responses | Tools | Shell | Input | Cached | Uncached | Output | Seconds | Proxy | Tool counts |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 | verify | simple_prompt | 1 | 0 | 0 | 7697 | 3840 | 3857 | 5 | 1.876 | 0.04266 |  |
| 1 | base | simple_prompt | 1 | 0 | 0 | 7628 | 3840 | 3788 | 5 | 2.623 | 0.04197 |  |
| | | Change | 0 | 0 | 0 | 69 | 0 | 69 | 0 | -0.747 | 0.00069 | |
| 2 | base | windows | 4 | 4 | 0 | 36683 | 24832 | 11851 | 320 | 11.81 | 0.159342 | grep 2, read 1, apply_patch 1 |
| 3 | verify | windows | 4 | 4 | 0 | 37471 | 31104 | 6367 | 336 | 13.571 | 0.111574 | grep 2, read 1, apply_patch 1 |
| | | Change | 0 | 0 | 0 | 788 | 6272 | -5484 | 16 | 1.761 | -0.047768 | |
| 4 | verify | splits | 3 | 4 | 1 | 27713 | 21632 | 6081 | 357 | 11.157 | 0.100292 | grep 2, apply_patch 1, run 1 |
| 5 | base | splits | 4 | 4 | 1 | 37315 | 28416 | 8899 | 421 | 14.145 | 0.138456 | grep 2, apply_patch 1, run 1 |
| | | Change | -1 | 0 | 0 | -9602 | -6784 | -2818 | -64 | -2.988 | -0.038164 | |

## [Stopped Valkey screen](../../evals/theories/frozen/astra63_vkchoice_1213.json)

**Discard comparison.** Running git status on the frozen baseline refreshed its fixture index. The tree hash check stopped the study before launching the affected cell. Only the index differed beyond the three expected Lua files. Three completed cells passed regrading and consumed 0.374956 proxy. The unpaired treatment ran verification separately. No pooling with the restart.

| Cell | Arm | Task | Responses | Tools | Shell | Input | Cached | Uncached | Output | Seconds | Proxy | Tool counts |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 | verify | simple_prompt | 1 | 0 | 0 | 7698 | 3840 | 3858 | 5 | 2.974 | 0.04267 |  |
| 1 | base | simple_prompt | 1 | 0 | 0 | 7626 | 3840 | 3786 | 5 | 1.889 | 0.04195 |  |
| | | Change | 0 | 0 | 0 | 72 | 0 | 72 | 0 | 1.085 | 0.00072 | |
| 2 | verify | valkey_sds | 5 | 11 | 2 | 71539 | 57856 | 13683 | 1913 | 37.371 | 0.290336 | grep 3, find 1, run 2, read 3, apply_patch 2 |

## [Fresh Valkey screen](../../evals/theories/frozen/astra63_vkrepeat_1213.json)

**Do not advance the Valkey efficiency claim.** All six independently regraded launches passed. Both coding pairs passed hidden tests, the submitted regression on fixed code, rejection of original code, scope and diff checks. Fixtures use Valkey 8522802fe32a9b92231c3a1dbf1592aa5722c753 with focused compilation guidance appended to AGENTS.md. The user supplied no commands. No full server build was tested.

Both arms used 10 responses and 19 tools. Input increased 124673 to 126345 (+1.3%), uncached fell 27649 to 22665 (−18.0%) and output fell 3358 to 3263 (−2.8%). Wall time fell 69.493 to 64.693 seconds (−6.9%) and proxy 0.541414 to 0.493480 (−8.9%). Neither secondary change establishes a reliable gain.

In vk2 and vk3 both arms patched two files in response 3 then checked them in response 4. In vk4 the model attached a check to regression.c in response 3, observed the expected incorrect error flag on empty and suffix-only inputs, then attached a passing check to src/util.c in response 4. In vk5 the baseline checked original and fixed sources in one later shell call. The option supported test-first work but only activated on one task and saved no responses. Keep existing behavior unchanged. Future comparisons should separate single-edit and test-first workflows and include repositories without an exact test recipe.

| Cell | Arm | Task | Responses | Tools | Shell | Input | Cached | Uncached | Output | Seconds | Proxy | Tool counts |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 | base | simple_prompt | 1 | 0 | 0 | 7625 | 3840 | 3785 | 5 | 2.131 | 0.04194 |  |
| 1 | verify | simple_prompt | 1 | 0 | 0 | 7698 | 3840 | 3858 | 5 | 2.032 | 0.04267 |  |
| | | Change | 0 | 0 | 0 | 73 | 0 | 73 | 0 | -0.099 | 0.00073 | |
| 2 | base | valkey_sds | 5 | 9 | 2 | 64788 | 53248 | 11540 | 1633 | 35.001 | 0.250298 | grep 3, read 2, run 2, apply_patch 2 |
| 3 | verify | valkey_sds | 5 | 9 | 2 | 65407 | 53504 | 11903 | 1730 | 33.436 | 0.259034 | grep 2, find 1, read 2, run 2, apply_patch 2 |
| | | Change | 0 | 0 | 0 | 619 | 256 | 363 | 97 | -1.565 | 0.008736 | |
| 4 | verify | valkey_util | 5 | 10 | 3 | 60938 | 50176 | 10762 | 1533 | 31.257 | 0.234446 | grep 2, find 1, run 3, read 2, apply_patch 2 |
| 5 | base | valkey_util | 5 | 10 | 2 | 59885 | 43776 | 16109 | 1725 | 34.492 | 0.291116 | grep 3, find 1, run 2, read 2, apply_patch 2 |
| | | Change | 0 | 0 | 1 | 1053 | 6400 | -5347 | -192 | -3.235 | -0.05667 | |
