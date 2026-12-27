# Adaptive effort replication, 2026-12-26

**Drop the combined policy.** The [pilot](2026-12-26-adaptive-effort.md) speedup of 3.77% did not repeat. Keep explicit effort settings intact.

[Registration](../../evals/theories/frozen/effort_replica_1226.json). Fresh priority Astra sessions, four shuffled rounds with each arm first twice per task. All 44 runs passed grading, independent regrading and protocol checks. No false success observed. Two arithmetic pairs took 5.191 s high and 5.372 s adaptive, excluded from coding results. Total token cost proxy $5.045086 at $10/1/50 per million uncached/cached/output, excluding priority and grading costs.

Coding elapsed rose from 351.514 to 358.571 s. Speedup was −2.01% (95% within-task paired bootstrap interval −6.00% to +2.25%, 20,000 draws, seed 122625). This missed both the 3% target and positive lower bound. Adaptive won 6/20 pairs and only one task by median (three required). Speedup was −0.63% with high first and −3.41% with adaptive first.

Seconds by arm and adaptive minus high by round. All task time and cost increases stayed below 15%.

| Task | High | Adaptive | Paired differences (s) | Proxy change |
|---|---:|---:|---|---:|
| requests_charset | 78.346 | 80.281 | +0.057, +0.495, +0.367, +1.016 | +0.74% |
| click_options | 71.168 | 67.745 | +1.353, +0.178, -5.893, +0.939 | -4.90% |
| parcel_windows | 71.583 | 74.904 | +0.618, +0.167, +2.873, -0.337 | +4.43% |
| json_quote | 65.253 | 69.325 | +0.478, +1.236, -0.586, +2.944 | -3.24% |
| url_dir | 65.164 | 66.316 | -0.757, -0.042, -0.701, +2.652 | +0.12% |

High → adaptive coding totals were 81 → 81 model calls, 139 → 132 tools, 701712 → 697379 input tokens (584378 → 581148 cached, 117334 → 116231 uncached), 13908 → 13914 output. Proxy $2.453118 → $2.439158 passed the 5% cap.

Every coding opener had 3840 cached tokens. Provider seconds were 63.295 → 60.414 opening, 204.699 → 210.902 intermediate and 75.710 → 79.018 final. All adaptive runs used both levels with 20 post-check activations (minimum 10), all final. Only 19 high runs had eligible finals (70.219 s). Opening plus final time rose 0.426 s even including all high finals. The opening savings alone amounted to 0.82% of baseline elapsed. These phases depend on the trajectory, so the split cannot isolate causation.

Five repeated short fixtures limit generalization. No runtime change. Evidence under `~/.local/state/lca/experiments/effort-replica-1226/` includes frozen tree, manifest, study.py, contract.py, per-cell traces and grades, metrics.csv, paired.py and phases.py.
