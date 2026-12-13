# NanoJev context-routing evaluation — 2026-09-21

Decision: **do not integrate the tested NanoJev selectors into LCA**. The local replica is fast, but its released native Choice head and two supervised adaptations did not select useful context reliably. A different fixed-category classifier built on its features was competitive with simple rules, not demonstrably better. Hosted Jev was not tested: this environment has no configured gateway/API credentials for it. These results cannot be attributed to that separate model.

## What actually ran

We progressed beyond the earlier context-prefetch screens, which never tested a learned selector:

1. A five-way routing problem: fetch nothing, read a named source file, inspect project docs/map, read saved failure logs, or inspect fresh structured runtime/project state.
2. A frozen diagnostic corpus of 60 training requests, 25 calibration requests and 50 held-out requests. All five categories are balanced. Negatives include explicit prohibitions and irrelevant mentions of README/source/logs/processes.
3. Four selectors: conservative rules, train-only character-trigram TF-IDF nearest-neighbor scorer, released NanoJev, and a learned native decision head with the backbone frozen.
4. After that failed its preregistered gate, a separately registered training experiment using the SAME train/calibration sets and 50 newly written held-out requests. It tuned the last two backbone blocks, final norm and native decision head. It also tested a simpler fixed-five-category classifier on frozen features, explicitly a different architecture.
5. Astra/high through the existing LCA eval harness on those same 50 fresh routing questions, batched ten per request, twice. This is a routing reference, not a tool-prefetch/agent-completion speed comparison.

No real user data or secret values entered the datasets. There are 185 unique prompts across training, calibration and both test sets; exact wording does not overlap. They are still hand-written synthetic requests with shared semantic categories, not independent real-world task families. Labels specify the intended first evidence bundle, not measured downstream usefulness. Broader task completion, production task frequencies, relevance within a large repository and long-session behavior were not evaluated here.

## Results

Primary fresh held-out set, 50 requests:

| Method | Raw exact route | With calibration-selected abstention | Unwanted fetches on 10 no-local requests, deployed policy |
|---|---:|---:|---:|
| Conservative rules | 41/50 (82%) | 41/50 (82%) | 2 |
| Lexical nearest-neighbor | 39/50 (78%) | 35/50 (70%) | 0 |
| Released NanoJev Choice | 10/50 (20%) | 10/50 (20%) | 0; fetches nothing |
| Last-two-block adapted NanoJev Choice | 10/50 (20%) | 10/50 (20%) | 0; fetches nothing |
| Frozen-feature fixed-category classifier | 42/50 (84%) | 25/50 (50%) | 0 |
| Astra/high routing reference, repetition 1 | 50/50 (100%) | Not thresholded | 0 |
| Astra/high routing reference, repetition 2 | 50/50 (100%) | Not thresholded | 0 |

The two Astra repetitions are repeated judgments on the same 50 requests, not 100 independent tasks. Each request ID exposed to Astra is opaque; it does not reveal the category. The original dataset row IDs contain category names, but NanoJev's tokenization consumes only state/question/candidate text, not row IDs. A label-poisoning check confirms that gold, split and category fields do not affect its inference payload. Astra received no gold labels or demonstrations from the test set.

On the first 50-request held-out set: rules 38/50 (76%), lexical 33/50 raw (66%) or 28/50 with abstention, released NanoJev 10/50 raw, head-only adaptation 11/50 raw (22%). Both native NanoJev variants calibrated to abstain on every test request. Those failed results were preserved and not replaced by the second experiment.

Raw per-category accuracy on the fresh set:

| Method | None | Named file | Project | Logs | State |
|---|---:|---:|---:|---:|---:|
| Rules | 8/10 | 10/10 | 9/10 | 7/10 | 7/10 |
| Lexical | 10/10 | 3/10 | 9/10 | 10/10 | 7/10 |
| Released NanoJev | 1/10 | 9/10 | 0/10 | 0/10 | 0/10 |
| Deeper adapted NanoJev | 1/10 | 7/10 | 2/10 | 0/10 | 0/10 |
| Fixed-category classifier | 9/10 | 9/10 | 9/10 | 7/10 | 8/10 |
| Astra, each repetition | 10/10 | 10/10 | 10/10 | 10/10 | 10/10 |

The native model strongly favored the named-file option even when the request needed another bundle. Reversing candidate order caused no argmax changes, so this is not explained by a simple positional bias. Applying calibration-selected abstention removed unwanted reads by removing all useful reads too. The fixed-category classifier's raw 84% is only one extra correct request over rules; its threshold reduced coverage and accuracy on the new wording. Neither the small accuracy difference nor these confidence values establish a dependable routing benefit.

## Training and validity

Head-only: train normalization/scalar/set-attention layers, 200 epochs, select epoch 25 from 0/25/50/100/200 by calibration cross-entropy. Frozen feature extraction took 3.02 seconds; head optimization took 0.23 seconds. Native head replay was checked against the actual forward pass before training.

Deeper adaptation: 31,663,490 trainable parameters, last two blocks plus final norm/head, batch 4, 24 epochs, learning rates 2e-5 for blocks and 3e-4 for head. Checkpoints 0/1/3/6/12/24 selected by calibration CE; epoch 6 won. Training took 45.87 seconds. Separate saved-checkpoint audit confirms 35 parameter tensors changed. Selected-checkpoint training accuracy was 40/60 (66.7%), calibration 7/25 (28%); this was real parameter training with poor transfer, not a no-op optimizer.

The fixed-category diagnostic uses a linear head on mean candidate embeddings, standardized with training statistics only. It is not the native dynamic-candidate Choice architecture and does not establish Jev-specific value. It was not selected for integration based on its raw test accuracy.

No old or new held-out labels were used in optimization or checkpoint/threshold selection. The second experiment was informed by the first experiment's aggregate failure, so this is sequential exploration, not one untouched research program. Both registrations and all failures remain available. No further fitting was performed after the fresh test results.

The routing advance gate required at least 85% exact route, at least five percentage points above both cheap baselines, at most one unwanted fetch out of ten negatives, no candidate-order disagreement and warm p90 at most 100ms. Both native learned policies failed accuracy/usefulness gates. The fixed-category alternative also fails the required advantage and abstention behavior. No thresholds were relaxed after results.

Astra's calibration campaign passed 160 offline tests and all 14 live runs: two smoke runs plus two pilot repetitions of six scenarios (five routing batches and one simple control). Exact JSON answers were independently checked against frozen gold, with no tool calls. Source/model/prompt activation checks passed. Smoke duplicates are excluded from the primary pilot accuracy.

## Speed and resources

NanoJev warm single-request routing, including tokenization and backbone: roughly 30 ms median/p90 on RTX 3090. Released cold load: 3.95 seconds. Head-only variant uses cached features for training, but reported inference latency includes a fresh backbone forward, not just the cheap head. Deeper adapted native inference: 30.23 ms median, 30.65 ms p90. Native inference uses no autoregressive decoding.

Rules took about 0.011 ms median; lexical scoring about 0.176 ms median in the first measurement. Native methods were faster than a generative model request but much slower than these code baselines. Cold loading can consume the entire possible turn saving; resident-service/session amortization would need to be tested, not assumed.

Astra routing batches of ten took 3.209 seconds median (2.773–3.583 s). This is NOT a matched single-decision latency comparison and NOT evidence that adding a router speeds up complete coding tasks. Ordinary Astra already decides tools while solving the task; it does not necessarily need a separate classification call.

Astra totals: 14 launches, 114,207 input tokens including 53,504 cached tokens, 651 output tokens; $0.693084 standard API-equivalent estimate, not the subscription bill. Active campaign time 42.679 seconds. Local model training/inference used no hosted API; electricity/hardware cost is not priced. No failed hosted attempts or unknown usage were omitted.

## Interpretation for LCA

The earlier navigation preparation experiment suggests that the right cheap observations can eliminate a model round. These tests show why deciding which observations are relevant is a separate challenge. Native NanoJev Choice did not solve it, even after these bounded adaptations. It would currently add inference overhead and either choose the wrong bundle or abstain everywhere.

The one modest positive signal is that a tiny fixed-category head can extract useful task semantics from frozen model features. That supports investigating a conventional compact router with better real-task labels; it does not show this model is preferable to rules, a smaller classifier or Astra. Since Astra is mostly free here, the useful target remains measured end-to-end time or better correctness, not nominal token-price savings.

A justified next investment would be actual hosted-Jev evaluation on this frozen corpus if access becomes available, or real LCA task/evidence-utility data followed by a held-out calibrated router. A failure of game-trained NanoJev is not evidence that hosted Jev or properly trained system-one models cannot work. There is currently no measured reason to add the tested replica to the harness.

## Artifacts

- First registration/dataset/scripts/raw probabilities: /home/tim/git/ljev/jev-routing-study/
- Deeper-adaptation registration, fresh test set, model deltas and training audit: /home/tim/git/ljev/jev-routing-adaptation/
- Astra theory, frozen harness and complete raw provider evidence: /home/tim/git/ljev/jev-routing-astra/engine/evals/results/routing-astra-reference/
- Astra repeatable analysis: /home/tim/git/ljev/jev-routing-astra/analyze.py
- Input immutability and no-label-leak checks: /home/tim/git/ljev/jev-routing-study/validation.log

Setup mistakes (shell working directory and calibration minimum-run validation) were corrected before any corresponding model/API launch; no registered finished result was overwritten. No production LCA code changed this turn. No inference server was started; all temporary model/experiment workers exited and GPU usage returned to 15 MiB.
