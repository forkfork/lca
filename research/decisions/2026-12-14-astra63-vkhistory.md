# Search existing local traces after repeated failures

[Registered screen](../../evals/theories/frozen/astra63_vkhistory_1214.json).
Keep the prototype in the pilot. All four cells passed independent regrading
and the registered retrieval and overhead gates. This is one coding pair with
a scripted history and a required retry. It cannot establish a default benefit.

Both agents could search. Only the pilot received a hint after the second
failure. It found E_CODEC_41, opened the matching timeline and saw the
delta8 patch and successful check. It also investigated independently in
the same round. Both fixed the task in six responses. Search added two calls,
673 input tokens, 112 output tokens and 1.654 seconds. The lower cost proxy
reflects 4096 more cached tokens. Cache variation alone could explain it.
A useful next test would include stale and absent history and spontaneous retries.

Offline replay of vkfirstgrep trial10 with the trace cwd remapped into a
temporary checkout found _serverAssert, the regression.c SDS_TYPE_5 change
and the passing attached check. This tests retrieval only. The two real
commands differed and ran in one round, so the hint would not have fired.

Evidence in ~/.local/state/lca/experiments/astra63-vkhistory-1214 includes
study.py, hashes, trial0 through trial3, regrades, replay.py and replay.log.
Proxy weights are 10/1/50 per million uncached input, cached input and output.

| Cell | Task | Arm | Passed | Responses | Tools | Attached | Patch failures | Input | Cached | Uncached | Output | Seconds | Proxy | Operations |
|---|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 | simple_prompt | base | True | 1 | 0 | 0 | 0 | 7709 | 3840 | 3869 | 5 | 2.368 | 0.04278 |  |
| 1 | simple_prompt | trial | True | 1 | 0 | 0 | 0 | 7706 | 3840 | 3866 | 5 | 2.323 | 0.04275 |  |
| | Change | | | 0 | 0 | 0 | 0 | -3 | 0 | -3 | 0 | -0.045 | -3e-05 |  |
| 2 | codec_history | base | True | 6 | 8 | 1 | 0 | 49518 | 40064 | 9454 | 400 | 18.781 | 0.154604 | apply_patch 1, read 3, run 4 |
| 3 | codec_history | trial | True | 6 | 10 | 1 | 0 | 50191 | 44160 | 6031 | 512 | 20.435 | 0.13007 | apply_patch 1, read 3, run 6 |
| | Change | | | 0 | 2 | 0 | 0 | 673 | 4096 | -3423 | 112 | 1.654 | -0.024534 | apply_patch 0, read 0, run 2 |
