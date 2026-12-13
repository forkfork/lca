# Reusing an earlier read after simulated compaction

**Advance to fresh validation only.** This [registered screen](../../evals/theories/frozen/astra63_recall_1213.json) passed its thresholds, but both treatments reread the target. No installed change.

Both frozen Astra 6.3 high priority arms received a synthetic summary naming the file inspected. Before the experiment the standard read tool generated a tagged slice of each seeded fixture (Lua lines 14–102, Python 195–279). The eval driver loaded the same seeded data in both arms. The treatment matched one named definition within the prior read, appended up to 32 lines of previously displayed data and allowed that inspection to count if applicable. The lookup itself issued no commands or filesystem calls. The model could still choose its own tools. The existing project map alone does not store function bodies.

Offline checks disabled Lua's io library during lookup and verified abstention on missing, ambiguous and revision-mismatched data. The live driver simulated a fixed revision, so this establishes neither external change detection nor real session cache availability. No prior model calls or actual compaction were timed. A deployed implementation would need scoped storage, safe invalidation, untrusted source handling and retention limits.

All six original grades and independent regrades passed. Exact initial prompts, summaries and treatment excerpts were checked on each provider request. The initial checker incorrectly stripped trailing whitespace on the supplied excerpt only. The Python run paused after vk4. The final checker compares exact user messages against the saved prompt file, seeded summary and expected excerpt. All launched cells were audited symmetrically before the sole remaining launch. No treatment or task changed. Raw evidence, launch manifest, original and amended checks (exact2.py, resume2.py), frozen source and regrades remain in `~/.local/state/lca/experiments/astra63-recall-1213`.

- Lua vk2 reread lines 49–73 after receiving 56–87. The baseline vk3 searched source and tests together. Both took three responses.
- Python vk4 reread lines 227–252 after receiving 227–258. It could immediately request the correct range alongside a test search. Baseline vk5 searched first, then read source and tests and reproduced the failure before editing. Both passed LastTests and additional checks after editing. The baseline did more verification, limiting attribution.

Across coding pairs responses fell 7 to 6, tools 11 to 8, input 65,780 to 54,532 (−17.1%), uncached 13,428 to 11,524, output 804 to 688, time 23.884 to 20.177 seconds and proxy 0.226832 to 0.192648 (−15.1%). One pair per task. Compare a path and line range alone with full excerpts on real follow-ups before deciding whether to retain source.

Rows are in launch order. Verify denotes recall. Changes subtract base. Input includes cached tokens. Proxy weights per million are 10 uncached, 1 cached and 50 output.

| Cell | Arm | Task | Responses | Tools | Shell | Input | Cached | Uncached | Output | Seconds | Proxy | Tool counts |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 | base | simple_prompt | 1 | 0 | 0 | 7698 | 3840 | 3858 | 5 | 2.611 | 0.04267 |  |
| 1 | verify | simple_prompt | 1 | 0 | 0 | 7705 | 3840 | 3865 | 12 | 3.153 | 0.04309 |  |
| | | Change | 0 | 0 | 0 | 7 | 0 | 7 | 7 | 0.542 | 0.00042 | |
| 2 | verify | named_field | 3 | 4 | 1 | 26232 | 20864 | 5368 | 351 | 10.066 | 0.092094 | grep 1, read 1, apply_patch 1, run 1 |
| 3 | base | named_field | 3 | 4 | 1 | 27763 | 21248 | 6515 | 338 | 10.716 | 0.103298 | grep 2, apply_patch 1, run 1 |
| | | Change | 0 | 0 | 0 | -1531 | -384 | -1147 | 13 | -0.65 | -0.011204 | |
| 4 | verify | py_last | 3 | 4 | 1 | 28300 | 22144 | 6156 | 337 | 10.111 | 0.100554 | grep 1, read 1, apply_patch 1, run 1 |
| 5 | base | py_last | 4 | 7 | 2 | 38017 | 31104 | 6913 | 466 | 13.168 | 0.123534 | grep 2, read 2, run 2, apply_patch 1 |
| | | Change | -1 | -3 | -1 | -9717 | -8960 | -757 | -129 | -3.057 | -0.02298 | |
