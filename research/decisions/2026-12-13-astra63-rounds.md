# Removing an entire model round

**Advance the verification hook to fresh validation. Drop the queue hint and preloaded snapshot implementations.** No runtime changes from these three screens. See the [strategy](../harness-strategy.md) for follow-up cases.

The originating trace was astra63-create-1213/literal4/transcript.log.jsonl, calls 1:1–3. One response requested a manifest, another edited two files, a third requested the command already specified by the user. Each screen compared a single intervention with its own fresh literal-creation baseline. Each coding task required byte-exact creation, an existing-file edit and python3 verify.py. Each pair ran adjacently in seeded order on Astra 6.3 high reasoning, priority. Arithmetic served as a no-tool control. All 18 attempts passed grade and regrade, with no failed tool, protocol or transport events. Outgoing requests confirmed activation. Runs include real verification and all requested changes. Input includes cached tokens. Proxy USD uses $10/$1/$50 per million uncached input, cached input and output. Differences are treatment minus control.

- **Queue.** We told the model that verification could be submitted last in the same response, where LCA already skips run after failed edits. Both treatments still scheduled it separately, including queue2 call 1:3. Pooled responses were 8 vs 8. Shorter outputs and favorable cache behavior do not demonstrate the proposed mechanism.
- **Preload.** We injected a restricted public index.txt snapshot as prior data. Both treatments read index.txt again, including preload2 call 1:1. Responses were 8 vs 8. The table counts model tools. Add one harness file read per coding treatment for actual work, bringing reads plus other operations to 11 vs 10. The existing instruction to inspect before editing might explain the behavior. The screen cannot isolate that explanation.
- **Hook.** The fixture-only harness ran the explicitly requested fixed check after a successful patch batch without a run and attached its outcome to the last patch result. Both hook3 and hook4 executed verify-2 after both patches, exactly once, then included the exit status in provider-request-0003.json. The same nine total tool operations used six responses vs eight. Elapsed fell 23.4%, input 25.4%, output 27.6% and estimated cost 30.4%. Cache differences amplified the cost result. The offline mock returned a real verification failure to the model request. Live tasks only tested success. This prototype uses a fixed fixture command and does not implement general authorization, budget accounting, cancellation during execution or stale-revision detection. Do not execute arbitrary prompt or repository text as a check.

The two small tasks were reused from creation validation. One observation per cell gives no reliable estimate of general savings. Fresh validation should include real bug fixes and changed or failing checks. Freeze explicit, authorized checks outside model-provided instructions. Include elapsed and cost of every verification, even if triggered automatically.

Evidence under ~/.local/state/lca/experiments/astra63-rounds-1213/ (queue and preload) and astra63-hook-1213/ (hook) includes source trees, driver, hashes, manifests, request/response pairs, raw traces, activation checks, hidden grades and regrades. Cell directories concatenate the screen name and cell number. Graders checked known valid and deliberately damaged artifacts before launch.

## Queue

[Registration](../../evals/theories/frozen/astra63_queue_1213.json)

| Cell | Task | Arm | Model | Tools | Input | Cached | Output | Seconds | Proxy USD | Breakdown |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---|
| 0 | simple_prompt | base | 1 | 0 | 7626 | 3840 | 5 | 2.278 | 0.04195 |  |
| 1 | simple_prompt | queue | 1 | 0 | 7637 | 3840 | 5 | 2.906 | 0.04206 |  |
| | | Change | 0 | 0 | 11 | 0 | 0 | 0.628 | 0.00011 | |
| 2 | literal_delta | queue | 4 | 4 | 31750 | 27264 | 221 | 10.604 | 0.083174 | read 1, apply_patch 2, run 1 |
| 3 | literal_delta | base | 4 | 4 | 31700 | 27264 | 209 | 9.424 | 0.082074 | read 1, apply_patch 2, run 1 |
| | | Change | 0 | 0 | 50 | 0 | 12 | 1.18 | 0.0011 | |
| 4 | make_tabs | queue | 4 | 4 | 31635 | 27136 | 189 | 9.188 | 0.081576 | read 1, apply_patch 2, run 1 |
| 5 | make_tabs | base | 4 | 5 | 32211 | 23680 | 337 | 11.469 | 0.12584 | read 2, apply_patch 2, run 1 |
| | | Change | 0 | -1 | -576 | 3456 | -148 | -2.281 | -0.044264 | |

## Preload

[Registration](../../evals/theories/frozen/astra63_preload_1213.json)

| Cell | Task | Arm | Model | Tools | Input | Cached | Output | Seconds | Proxy USD | Breakdown |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---|
| 0 | simple_prompt | preload | 1 | 0 | 7626 | 3840 | 5 | 2.207 | 0.04195 |  |
| 1 | simple_prompt | base | 1 | 0 | 7625 | 3840 | 5 | 2.187 | 0.04194 |  |
| | | Change | 0 | 0 | 1 | 0 | 0 | 0.02 | 1e-05 | |
| 2 | make_tabs | preload | 4 | 4 | 31790 | 27264 | 210 | 10.461 | 0.083024 | read 1, apply_patch 2, run 1 |
| 3 | make_tabs | base | 4 | 5 | 32248 | 27520 | 343 | 14.056 | 0.09195 | read 2, apply_patch 2, run 1 |
| | | Change | 0 | -1 | -458 | -256 | -133 | -3.595 | -0.008926 | |
| 4 | literal_delta | base | 4 | 5 | 32213 | 27520 | 311 | 11.07 | 0.09 | read 2, apply_patch 2, run 1 |
| 5 | literal_delta | preload | 4 | 5 | 32403 | 27392 | 360 | 10.937 | 0.095502 | read 2, apply_patch 2, run 1 |
| | | Change | 0 | 0 | 190 | -128 | 49 | -0.133 | 0.005502 | |

## Hook

[Registration](../../evals/theories/frozen/astra63_hook_1213.json)

| Cell | Task | Arm | Model | Tools | Input | Cached | Output | Seconds | Proxy USD | Breakdown |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---|
| 0 | simple_prompt | hook | 1 | 0 | 7652 | 3840 | 5 | 2.346 | 0.04221 |  |
| 1 | simple_prompt | base | 1 | 0 | 7627 | 3840 | 5 | 1.992 | 0.04196 |  |
| | | Change | 0 | 0 | 25 | 0 | 0 | 0.354 | 0.00025 | |
| 2 | make_tabs | base | 4 | 5 | 32238 | 27520 | 351 | 10.458 | 0.09225 | read 2, apply_patch 2, run 1 |
| 3 | make_tabs | hook | 3 | 5 | 23973 | 19456 | 223 | 9.041 | 0.075776 | read 2, apply_patch 2, run 1 |
| | | Change | -1 | 0 | -8265 | -8064 | -128 | -1.417 | -0.016474 | |
| 4 | literal_delta | hook | 3 | 4 | 23666 | 19328 | 171 | 6.38 | 0.071258 | read 1, apply_patch 2, run 1 |
| 5 | literal_delta | base | 4 | 4 | 31659 | 23040 | 193 | 9.668 | 0.11888 | read 1, apply_patch 2, run 1 |
| | | Change | -1 | 0 | -7993 | -3712 | -22 | -3.288 | -0.047622 | |
