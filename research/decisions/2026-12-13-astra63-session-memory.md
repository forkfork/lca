# Session memory across ten user requests

Each screen pairs two persistent Astra 6.3 high priority conversations on a small Python project. Controls and treatments keep the normal transcript. The same ten requests alternate label normalization and shipping fee changes, building on previous requirements. Before turn six the runner moves labels.py to keys.py and renames and updates its test script. Both arms get the same message about the move without the new names. A separate known-change signal clears the prototype memory. This tests invalidation when notified. It does not test detecting an external edit.

Every turn has its own before and after snapshots, serialized requests, responses, structured transcript, usage and timing. The runner checks scope and executes a public smoke test and cumulative hidden cases on a saved copy, then repeats grading in a separate copy. Each prior implementation failed the next hidden check in preflight. The two arithmetic controls are separate sessions. Timing excludes fixture setup and grading. Commands include extra model-written assertions, so milliseconds describe the whole command. Tables show one row per session and turn followed by the paired difference (verify minus base). Input includes cached tokens. Proxy weights per million are 10 uncached, 1 cached and 50 output.

Evidence lives under `~/.local/state/lca/experiments/astra63-{working,continuity}-1213`. The experiments overlapped in wall time and used separate workspaces. Do not compare timing between experiments. Within each experiment the control ran first. Neither comparison measures carryover to larger repositories or across sessions. Reproduce the paired coding totals from the LCA checkout with `python3 evals/analyze_conversation.py "$D/cell2" "$D/cell3"`, where D is the experiment directory. The saved summarize.py adds task-specific verification, stale reference checks and pricing.

## [Location and command receipts](../../evals/theories/frozen/astra63_working_1213.json)

**Drop for missing activation.** All 20 coding turns and both controls passed original and independent grading. The treatment emitted zero of the required four hints. It recognized only standalone test commands. All ten treatment turns paired the test with additional assertions in the same shell invocation. The first five baseline turns already showed this pattern. Both arms used 30 model responses and six repeat-turn inspections (turns 3–5 and 8–10). This is insufficient evidence about location hints. Total tools rose from 32 to 33, input from 294,897 to 297,415, output from 2,786 to 2,931, time from 98.949 to 100.629 seconds and proxy from 0.599950 to 0.600124.

| Cell.turn | Arm | Task | Hints | Responses | Tools | Inspections | Input | Cached | Uncached | Output | Seconds | Proxy | Tool counts |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 1.1 | base | simple_prompt | 0 | 1 | 0 | 0 | 7705 | 3840 | 3865 | 5 | 1.789 | 0.04274 |  |
| 0.1 | verify | simple_prompt | 0 | 1 | 0 | 0 | 7705 | 3840 | 3865 | 5 | 1.971 | 0.04274 |  |
| | | Change | | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0.182 | 0.0 | |
| 2.1 | base | store_followups | 0 | 3 | 4 | 2 | 24024 | 19456 | 4568 | 256 | 9.388 | 0.077936 | read 2, apply_patch 1, run 1 |
| 3.1 | verify | store_followups | 0 | 3 | 4 | 2 | 24019 | 19456 | 4563 | 248 | 9.417 | 0.077486 | read 2, apply_patch 1, run 1 |
| | | Change | | 0 | 0 | 0 | -5 | 0 | -5 | -8 | 0.029 | -0.00045 | |
| 2.2 | base | store_followups | 0 | 3 | 4 | 2 | 25355 | 24448 | 907 | 286 | 9.315 | 0.047818 | read 2, apply_patch 1, run 1 |
| 3.2 | verify | store_followups | 0 | 3 | 4 | 2 | 25322 | 24448 | 874 | 277 | 8.918 | 0.047038 | read 2, apply_patch 1, run 1 |
| | | Change | | 0 | 0 | 0 | -33 | 0 | -33 | -9 | -0.397 | -0.00078 | |
| 2.3 | base | store_followups | 0 | 3 | 3 | 1 | 26515 | 25856 | 659 | 266 | 9.812 | 0.045746 | read 1, apply_patch 1, run 1 |
| 3.3 | verify | store_followups | 0 | 3 | 3 | 1 | 26438 | 25856 | 582 | 263 | 11.289 | 0.044826 | read 1, apply_patch 1, run 1 |
| | | Change | | 0 | 0 | 0 | -77 | 0 | -77 | -3 | 1.477 | -0.00092 | |
| 2.4 | base | store_followups | 0 | 3 | 3 | 1 | 27606 | 27008 | 598 | 302 | 11.344 | 0.048088 | read 1, apply_patch 1, run 1 |
| 3.4 | verify | store_followups | 0 | 3 | 3 | 1 | 27543 | 27008 | 535 | 322 | 11.045 | 0.048458 | read 1, apply_patch 1, run 1 |
| | | Change | | 0 | 0 | 0 | -63 | 0 | -63 | 20 | -0.299 | 0.00037 | |
| 2.5 | base | store_followups | 0 | 3 | 3 | 1 | 28681 | 28160 | 521 | 221 | 9.083 | 0.04442 | read 1, apply_patch 1, run 1 |
| 3.5 | verify | store_followups | 0 | 3 | 3 | 1 | 28643 | 28160 | 483 | 224 | 8.196 | 0.04419 | read 1, apply_patch 1, run 1 |
| | | Change | | 0 | 0 | 0 | -38 | 0 | -38 | 3 | -0.887 | -0.00023 | |
| 2.6 | base | store_followups | 0 | 3 | 3 | 1 | 29890 | 29056 | 834 | 253 | 9.632 | 0.050046 | grep 1, apply_patch 1, run 1 |
| 3.6 | verify | store_followups | 0 | 3 | 4 | 2 | 30221 | 23296 | 6925 | 300 | 9.717 | 0.107546 | find 1, grep 1, apply_patch 1, run 1 |
| | | Change | | 0 | 1 | 1 | 331 | -5760 | 6091 | 47 | 0.085 | 0.0575 | |
| 2.7 | base | store_followups | 0 | 3 | 3 | 1 | 31285 | 30592 | 693 | 316 | 9.861 | 0.053322 | read 1, apply_patch 1, run 1 |
| 3.7 | verify | store_followups | 0 | 3 | 3 | 1 | 31797 | 30976 | 821 | 328 | 10.643 | 0.055586 | read 1, apply_patch 1, run 1 |
| | | Change | | 0 | 0 | 0 | 512 | 384 | 128 | 12 | 0.782 | 0.002264 | |
| 2.8 | base | store_followups | 0 | 3 | 3 | 1 | 32541 | 32000 | 541 | 242 | 9.368 | 0.04951 | read 1, apply_patch 1, run 1 |
| 3.8 | verify | store_followups | 0 | 3 | 3 | 1 | 33061 | 32384 | 677 | 247 | 9.909 | 0.051504 | read 1, apply_patch 1, run 1 |
| | | Change | | 0 | 0 | 0 | 520 | 384 | 136 | 5 | 0.541 | 0.001994 | |
| 2.9 | base | store_followups | 0 | 3 | 3 | 1 | 33818 | 32896 | 922 | 360 | 11.703 | 0.060116 | read 1, apply_patch 1, run 1 |
| 3.9 | verify | store_followups | 0 | 3 | 3 | 1 | 34416 | 33536 | 880 | 447 | 12.626 | 0.064686 | read 1, apply_patch 1, run 1 |
| | | Change | | 0 | 0 | 0 | 598 | 640 | -42 | 87 | 0.923 | 0.00457 | |
| 2.10 | base | store_followups | 0 | 3 | 3 | 1 | 35182 | 27008 | 8174 | 284 | 9.443 | 0.122948 | read 1, apply_patch 1, run 1 |
| 3.10 | verify | store_followups | 0 | 3 | 3 | 1 | 35955 | 34944 | 1011 | 275 | 8.869 | 0.058804 | read 1, apply_patch 1, run 1 |
| | | Change | | 0 | 0 | 0 | 773 | 7936 | -7163 | -9 | -0.574 | -0.064144 | |

## [Small post-edit snapshots](../../evals/theories/frozen/astra63_continuity_1213.json)

**Drop this version.** The prototype captured successful update text from the patch operation for files up to 2,048 bytes beginning with a single Python function. After a successful command it kept a matching test runner and whole-call duration. For compound commands it accepted a narrow test-and-Python-assertion pattern, retaining only the leading test invocation. It never automatically replayed a command. The prior text was offered as potentially stale and the tool instructions allowed it to count as inspection if still applicable. This tests a bundle of changes, so it cannot separate command recognition from source recall.

All 22 grades and independent regrades passed. All required scripts ran after edits. All six hints matched pre-edit source and the right runner, including after reset. No superseded label path was used after the move. Only turn ten skipped the read. The treatment saved one of the required two responses (30 to 29). Repeat inspections fell 6 to 5, tools 32 to 31, input 298,716 to 289,666, output 3,175 to 2,991, time 105.736 to 94.983 seconds and proxy 0.632246 to 0.614338. Uncached input rose from 19,420 to 19,458. No automatic command execution or source lookup was added. The replay driver has an explicit change event and one session. Arbitrary shell commands can still change files. The next screen checks the actual file during the ordinary patch read.

| Cell.turn | Arm | Task | Hints | Responses | Tools | Inspections | Input | Cached | Uncached | Output | Seconds | Proxy | Tool counts |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0.1 | base | simple_prompt | 0 | 1 | 0 | 0 | 7708 | 3840 | 3868 | 13 | 1.795 | 0.04317 |  |
| 1.1 | verify | simple_prompt | 0 | 1 | 0 | 0 | 7720 | 3840 | 3880 | 5 | 2.532 | 0.04289 |  |
| | | Change | | 0 | 0 | 0 | 12 | 0 | 12 | -8 | 0.737 | -0.00028 | |
| 2.1 | base | store_followups | 0 | 3 | 4 | 2 | 24030 | 19456 | 4574 | 250 | 9.119 | 0.077696 | read 2, apply_patch 1, run 1 |
| 3.1 | verify | store_followups | 0 | 3 | 4 | 2 | 24074 | 19456 | 4618 | 257 | 9.444 | 0.078486 | read 2, apply_patch 1, run 1 |
| | | Change | | 0 | 0 | 0 | 44 | 0 | 44 | 7 | 0.325 | 0.00079 | |
| 2.2 | base | store_followups | 0 | 3 | 4 | 2 | 25334 | 24448 | 886 | 275 | 9.01 | 0.047058 | read 2, apply_patch 1, run 1 |
| 3.2 | verify | store_followups | 0 | 3 | 4 | 2 | 25406 | 24576 | 830 | 286 | 8.308 | 0.047176 | read 2, apply_patch 1, run 1 |
| | | Change | | 0 | 0 | 0 | 72 | 128 | -56 | 11 | -0.702 | 0.000118 | |
| 2.3 | base | store_followups | 0 | 3 | 3 | 1 | 26444 | 25856 | 588 | 240 | 8.848 | 0.043736 | read 1, apply_patch 1, run 1 |
| 3.3 | verify | store_followups | 1 | 3 | 3 | 1 | 26695 | 26112 | 583 | 249 | 9.076 | 0.044392 | read 1, apply_patch 1, run 1 |
| | | Change | | 0 | 0 | 0 | 251 | 256 | -5 | 9 | 0.228 | 0.000656 | |
| 2.4 | base | store_followups | 0 | 3 | 3 | 1 | 27563 | 27008 | 555 | 331 | 9.948 | 0.049108 | read 1, apply_patch 1, run 1 |
| 3.4 | verify | store_followups | 1 | 3 | 3 | 1 | 27933 | 21888 | 6045 | 312 | 9.965 | 0.097938 | read 1, apply_patch 1, run 1 |
| | | Change | | 0 | 0 | 0 | 370 | -5120 | 5490 | -19 | 0.017 | 0.04883 | |
| 2.5 | base | store_followups | 0 | 3 | 3 | 1 | 28732 | 28160 | 572 | 240 | 9.032 | 0.04588 | read 1, apply_patch 1, run 1 |
| 3.5 | verify | store_followups | 1 | 3 | 3 | 1 | 29192 | 28160 | 1032 | 231 | 8.135 | 0.05003 | read 1, apply_patch 1, run 1 |
| | | Change | | 0 | 0 | 0 | 460 | 0 | 460 | -9 | -0.897 | 0.00415 | |
| 2.6 | base | store_followups | 0 | 3 | 3 | 1 | 30037 | 29184 | 853 | 274 | 10.106 | 0.051414 | grep 1, apply_patch 1, run 1 |
| 3.6 | verify | store_followups | 0 | 3 | 3 | 1 | 30452 | 29312 | 1140 | 283 | 9.606 | 0.054862 | grep 1, apply_patch 1, run 1 |
| | | Change | | 0 | 0 | 0 | 415 | 128 | 287 | 9 | -0.5 | 0.003448 | |
| 2.7 | base | store_followups | 0 | 3 | 3 | 1 | 31566 | 24320 | 7246 | 378 | 10.991 | 0.11568 | grep 1, apply_patch 1, run 1 |
| 3.7 | verify | store_followups | 0 | 3 | 3 | 1 | 31966 | 30336 | 1630 | 328 | 10.172 | 0.063036 | grep 1, apply_patch 1, run 1 |
| | | Change | | 0 | 0 | 0 | 400 | 6016 | -5616 | -50 | -0.819 | -0.052644 | |
| 2.8 | base | store_followups | 0 | 3 | 3 | 1 | 33228 | 31872 | 1356 | 324 | 10.126 | 0.061632 | grep 1, apply_patch 1, run 1 |
| 3.8 | verify | store_followups | 1 | 3 | 3 | 1 | 33678 | 31616 | 2062 | 283 | 10.455 | 0.066386 | grep 1, apply_patch 1, run 1 |
| | | Change | | 0 | 0 | 0 | 450 | -256 | 706 | -41 | 0.329 | 0.004754 | |
| 2.9 | base | store_followups | 0 | 3 | 3 | 1 | 35011 | 34048 | 963 | 517 | 17.003 | 0.069528 | read 1, apply_patch 1, run 1 |
| 3.9 | verify | store_followups | 1 | 3 | 3 | 1 | 35487 | 34560 | 927 | 438 | 11.579 | 0.06573 | read 1, apply_patch 1, run 1 |
| | | Change | | 0 | 0 | 0 | 476 | 512 | -36 | -79 | -5.424 | -0.003798 | |
| 2.10 | base | store_followups | 0 | 3 | 3 | 1 | 36771 | 34944 | 1827 | 346 | 11.553 | 0.070514 | read 1, apply_patch 1, run 1 |
| 3.10 | verify | store_followups | 1 | 2 | 2 | 0 | 24783 | 24192 | 591 | 324 | 8.243 | 0.046302 | apply_patch 1, run 1 |
| | | Change | | -1 | -1 | -1 | -11988 | -10752 | -1236 | -22 | -3.31 | -0.024212 | |

## [Guarded update with a test receipt](../../evals/theories/frozen/astra63_guarded_1213.json)

**Drop this version for insufficient activation.** This separate screen used the same ordinary baseline and ten requests, with evidence under `~/.local/state/lca/experiments/astra63-guarded-1213`. The treatment paired a direct-edit instruction with a content comparison in the patch tool's existing update read. The guard covers the offered update target on its first update attempt. An offline test changed an unrelated line, verified rejection without writing, then verified a matching patch preserved the unrelated line. This comparison does not provide atomic protection from concurrent writes after the read.

Both controls and all 20 coding turns passed both grades, with the matching post-edit test script and no superseded test command after the move. Hints on turns 3–5 skipped all three inspection rounds. The known move cleared the cache and turn six learned the new path. On turn seven the model used a Python heredoc. The strict command matcher discarded the memory and turns 8–10 received no hints. Only three of four required hints activated. Repeat inspections fell 6 to 3 and responses 30 to 27. Tools fell 32 to 30, input 294,517 to 271,774 and elapsed 103.452 to 93.022 seconds. Uncached input rose 17,653 to 20,638, output 2,725 to 2,932 and proxy 0.589644 to 0.604116 (+2.5%). Turn ten alone recorded 9,265 uncached tokens versus 626 in the control. Keep that variation in the totals.

| Cell.turn | Arm | Task | Hints | Responses | Tools | Inspections | Input | Cached | Uncached | Output | Seconds | Proxy | Tool counts |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0.1 | base | simple_prompt | 0 | 1 | 0 | 0 | 7708 | 3840 | 3868 | 5 | 1.744 | 0.04277 |  |
| 1.1 | verify | simple_prompt | 0 | 1 | 0 | 0 | 7732 | 3840 | 3892 | 5 | 2.455 | 0.04301 |  |
| | | Change | | 0 | 0 | 0 | 24 | 0 | 24 | 0 | 0.711 | 0.00024 | |
| 2.1 | base | store_followups | 0 | 3 | 4 | 2 | 24025 | 19456 | 4569 | 242 | 10.868 | 0.077246 | read 2, apply_patch 1, run 1 |
| 3.1 | verify | store_followups | 0 | 3 | 4 | 2 | 24106 | 19456 | 4650 | 251 | 9.674 | 0.078506 | read 2, apply_patch 1, run 1 |
| | | Change | | 0 | 0 | 0 | 81 | 0 | 81 | 9 | -1.194 | 0.00126 | |
| 2.2 | base | store_followups | 0 | 3 | 4 | 2 | 25310 | 20352 | 4958 | 278 | 10.106 | 0.083832 | read 2, apply_patch 1, run 1 |
| 3.2 | verify | store_followups | 0 | 3 | 4 | 2 | 25417 | 24576 | 841 | 283 | 10.001 | 0.047136 | read 2, apply_patch 1, run 1 |
| | | Change | | 0 | 0 | 0 | 107 | 4224 | -4117 | 5 | -0.105 | -0.036696 | |
| 2.3 | base | store_followups | 0 | 3 | 3 | 1 | 26380 | 25856 | 524 | 219 | 9.491 | 0.042046 | read 1, apply_patch 1, run 1 |
| 3.3 | verify | store_followups | 1 | 2 | 2 | 0 | 17761 | 17280 | 481 | 208 | 5.708 | 0.03249 | apply_patch 1, run 1 |
| | | Change | | -1 | -1 | -1 | -8619 | -8576 | -43 | -11 | -3.783 | -0.009556 | |
| 2.4 | base | store_followups | 0 | 3 | 3 | 1 | 27374 | 25728 | 1646 | 261 | 9.162 | 0.055238 | read 1, apply_patch 1, run 1 |
| 3.4 | verify | store_followups | 1 | 2 | 2 | 0 | 18442 | 17408 | 1034 | 264 | 7.064 | 0.040948 | apply_patch 1, run 1 |
| | | Change | | -1 | -1 | -1 | -8932 | -8320 | -612 | 3 | -2.098 | -0.01429 | |
| 2.5 | base | store_followups | 0 | 3 | 3 | 1 | 28416 | 27264 | 1152 | 226 | 10.0 | 0.050084 | read 1, apply_patch 1, run 1 |
| 3.5 | verify | store_followups | 1 | 2 | 2 | 0 | 19102 | 18048 | 1054 | 189 | 6.935 | 0.038038 | apply_patch 1, run 1 |
| | | Change | | -1 | -1 | -1 | -9314 | -9216 | -98 | -37 | -3.065 | -0.012046 | |
| 2.6 | base | store_followups | 0 | 3 | 3 | 1 | 29627 | 28544 | 1083 | 262 | 10.386 | 0.052474 | grep 1, apply_patch 1, run 1 |
| 3.6 | verify | store_followups | 0 | 3 | 4 | 2 | 30061 | 29184 | 877 | 292 | 9.723 | 0.052554 | find 1, grep 1, apply_patch 1, run 1 |
| | | Change | | 0 | 1 | 1 | 434 | 640 | -206 | 30 | -0.663 | 8e-05 | |
| 2.7 | base | store_followups | 0 | 3 | 3 | 1 | 31019 | 29696 | 1323 | 282 | 10.077 | 0.057026 | grep 1, apply_patch 1, run 1 |
| 3.7 | verify | store_followups | 0 | 3 | 3 | 1 | 31668 | 30976 | 692 | 360 | 11.007 | 0.055896 | read 1, apply_patch 1, run 1 |
| | | Change | | 0 | 0 | 0 | 649 | 1280 | -631 | 78 | 0.93 | -0.00113 | |
| 2.8 | base | store_followups | 0 | 3 | 3 | 1 | 32455 | 31744 | 711 | 254 | 9.546 | 0.051554 | grep 1, apply_patch 1, run 1 |
| 3.8 | verify | store_followups | 0 | 3 | 3 | 1 | 33266 | 32512 | 754 | 301 | 9.516 | 0.055102 | grep 1, apply_patch 1, run 1 |
| | | Change | | 0 | 0 | 0 | 811 | 768 | 43 | 47 | -0.03 | 0.003548 | |
| 2.9 | base | store_followups | 0 | 3 | 3 | 1 | 34085 | 33024 | 1061 | 413 | 11.875 | 0.064284 | grep 1, apply_patch 1, run 1 |
| 3.9 | verify | store_followups | 0 | 3 | 3 | 1 | 35038 | 34048 | 990 | 438 | 11.059 | 0.065848 | grep 1, apply_patch 1, run 1 |
| | | Change | | 0 | 0 | 0 | 953 | 1024 | -71 | 25 | -0.816 | 0.001564 | |
| 2.10 | base | store_followups | 0 | 3 | 3 | 1 | 35826 | 35200 | 626 | 288 | 11.941 | 0.05586 | grep 1, apply_patch 1, run 1 |
| 3.10 | verify | store_followups | 0 | 3 | 3 | 1 | 36913 | 27648 | 9265 | 346 | 12.335 | 0.137598 | grep 1, apply_patch 1, run 1 |
| | | Change | | 0 | 0 | 0 | 1087 | -7552 | 8639 | 58 | 0.394 | 0.081738 | |

## [Guarded source only](../../evals/theories/frozen/astra63_sourceonly_1213.json)

**Advance to fresh validation.** All 22 grades and regrades passed. This prototype kept the guarded update and removed the command dependency. Its extra session memory contains only the last written path and text per recognized symbol. The experiment handles small single-function Python files starting with a top-level definition. It does not automatically search, reread or run commands. Ordinary history still contains tool results. The model selects tests. As with the previous screen, it receives an explicit direct-edit instruction and the normal update read checks for differences before attempting the first patch. The prior content in every hint was audited against the pre-turn workspace. Evidence is in `~/.local/state/lca/experiments/astra63-sourceonly-1213`.

The ordinary session took three model responses on each request. On turns 3–5 and 8–10 the prototype took two instead, with zero repeat inspections versus six. Turns 1, 2, 6 and 7 stayed at three. The renamed paths were learned through normal discovery after the reset. Each turn retained the requested passing test and cumulative hidden checks. Source-only memory passed the offline intervening-change test and a multiline-command regression check.

| Coding metric | Base | Candidate | Change |
|---|---:|---:|---:|
| Model responses | 30 | 24 | −20.0% |
| Tool calls | 33 | 27 | −18.2% |
| Inspections | 13 | 7 | −46.2% |
| Input tokens | 296,663 | 232,206 | −21.7% |
| Uncached input | 11,607 | 10,382 | −10.6% |
| Output tokens | 2,813 | 2,535 | −9.9% |
| Seconds | 92.900 | 82.446 | −11.3% |
| Cost proxy | 0.541776 | 0.452394 | −16.5% |

This is one pair on a small synthetic project used during iteration. It establishes a useful mechanism, not a default. Validate on unseen multi-function files, duplicate names, concurrent external edits and multi-file patches with repetitions and reversed order. A production implementation would also need bounded memory lifetime, trusted separation of source from instructions, path and executor scope, and invalidation after stale rejection. No runtime changes from these screens.

| Cell.turn | Arm | Task | Hints | Responses | Tools | Inspections | Input | Cached | Uncached | Output | Seconds | Proxy | Tool counts |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 1.1 | base | simple_prompt | 0 | 1 | 0 | 0 | 7705 | 3840 | 3865 | 5 | 2.218 | 0.04274 |  |
| 0.1 | verify | simple_prompt | 0 | 1 | 0 | 0 | 7731 | 3840 | 3891 | 5 | 2.107 | 0.043 |  |
| | | Change | | 0 | 0 | 0 | 26 | 0 | 26 | 0 | -0.111 | 0.00026 | |
| 2.1 | base | store_followups | 0 | 3 | 4 | 2 | 24035 | 19456 | 4579 | 257 | 8.774 | 0.078096 | read 2, apply_patch 1, run 1 |
| 3.1 | verify | store_followups | 0 | 3 | 4 | 2 | 24089 | 19456 | 4633 | 248 | 9.04 | 0.078186 | read 2, apply_patch 1, run 1 |
| | | Change | | 0 | 0 | 0 | 54 | 0 | 54 | -9 | 0.266 | 9e-05 | |
| 2.2 | base | store_followups | 0 | 3 | 4 | 2 | 25367 | 24320 | 1047 | 278 | 9.001 | 0.04869 | read 2, apply_patch 1, run 1 |
| 3.2 | verify | store_followups | 0 | 3 | 4 | 2 | 25382 | 24576 | 806 | 276 | 9.237 | 0.046436 | read 2, apply_patch 1, run 1 |
| | | Change | | 0 | 0 | 0 | 15 | 256 | -241 | -2 | 0.236 | -0.002254 | |
| 2.3 | base | store_followups | 0 | 3 | 3 | 1 | 26450 | 25856 | 594 | 213 | 8.142 | 0.042446 | read 1, apply_patch 1, run 1 |
| 3.3 | verify | store_followups | 1 | 2 | 2 | 0 | 17665 | 17280 | 385 | 189 | 6.275 | 0.03058 | apply_patch 1, run 1 |
| | | Change | | -1 | -1 | -1 | -8785 | -8576 | -209 | -24 | -1.867 | -0.011866 | |
| 2.4 | base | store_followups | 0 | 3 | 3 | 1 | 27470 | 26624 | 846 | 298 | 9.369 | 0.049984 | read 1, apply_patch 1, run 1 |
| 3.4 | verify | store_followups | 1 | 2 | 2 | 0 | 18256 | 17792 | 464 | 219 | 6.556 | 0.033382 | apply_patch 1, run 1 |
| | | Change | | -1 | -1 | -1 | -9214 | -8832 | -382 | -79 | -2.813 | -0.016602 | |
| 2.5 | base | store_followups | 0 | 3 | 3 | 1 | 28539 | 27648 | 891 | 222 | 9.138 | 0.047658 | read 1, apply_patch 1, run 1 |
| 3.5 | verify | store_followups | 1 | 2 | 2 | 0 | 18817 | 18176 | 641 | 162 | 6.073 | 0.032686 | apply_patch 1, run 1 |
| | | Change | | -1 | -1 | -1 | -9722 | -9472 | -250 | -60 | -3.065 | -0.014972 | |
| 2.6 | base | store_followups | 0 | 3 | 4 | 2 | 30122 | 29184 | 938 | 299 | 9.162 | 0.053514 | find 1, grep 1, apply_patch 1, run 1 |
| 3.6 | verify | store_followups | 0 | 3 | 4 | 2 | 29569 | 28544 | 1025 | 291 | 9.226 | 0.053344 | find 1, grep 1, apply_patch 1, run 1 |
| | | Change | | 0 | 0 | 0 | -553 | -640 | 87 | -8 | 0.064 | -0.00017 | |
| 2.7 | base | store_followups | 0 | 3 | 3 | 1 | 31701 | 30976 | 725 | 322 | 9.769 | 0.054326 | read 1, apply_patch 1, run 1 |
| 3.7 | verify | store_followups | 0 | 3 | 3 | 1 | 31128 | 30336 | 792 | 333 | 10.65 | 0.054906 | read 1, apply_patch 1, run 1 |
| | | Change | | 0 | 0 | 0 | -573 | -640 | 67 | 11 | 0.881 | 0.00058 | |
| 2.8 | base | store_followups | 0 | 3 | 3 | 1 | 32973 | 32384 | 589 | 245 | 8.28 | 0.050524 | read 1, apply_patch 1, run 1 |
| 3.8 | verify | store_followups | 1 | 2 | 2 | 0 | 21642 | 21120 | 522 | 215 | 7.601 | 0.03709 | apply_patch 1, run 1 |
| | | Change | | -1 | -1 | -1 | -11331 | -11264 | -67 | -30 | -0.679 | -0.013434 | |
| 2.9 | base | store_followups | 0 | 3 | 3 | 1 | 34283 | 33536 | 747 | 394 | 11.184 | 0.060706 | read 1, apply_patch 1, run 1 |
| 3.9 | verify | store_followups | 1 | 2 | 2 | 0 | 22444 | 21888 | 556 | 341 | 10.542 | 0.044498 | apply_patch 1, run 1 |
| | | Change | | -1 | -1 | -1 | -11839 | -11648 | -191 | -53 | -0.642 | -0.016208 | |
| 2.10 | base | store_followups | 0 | 3 | 3 | 1 | 35723 | 35072 | 651 | 285 | 10.081 | 0.055832 | read 1, apply_patch 1, run 1 |
| 3.10 | verify | store_followups | 1 | 2 | 2 | 0 | 23214 | 22656 | 558 | 261 | 7.246 | 0.041286 | apply_patch 1, run 1 |
| | | Change | | -1 | -1 | -1 | -12509 | -12416 | -93 | -24 | -2.835 | -0.014546 | |
