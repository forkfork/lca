# Shorter standing instructions

**Drop.** [Registration](../../evals/theories/frozen/concise_screen_1227.json). The [earlier Focused study](2026-12-15-focused-validation.md) lost batching on complex work. This experiment explicitly retained dependencies, progress, planning, grounding and verification obligations while shortening static guidance. All six Astra high priority runs passed checks, grading and independent regrading. Opening prompts fell by 981–984 tokens but coding proxy rose $0.281320 → $0.283131, missing the 4% saving. Time rose 43.314 → 47.484 s. Policy rose 36.4%, exceeding the 25% per-task limit. Its extra read and edge-case probe coincided with shorter instructions. One pair cannot establish causation. Nothing installed.

Baseline → concise. Tokens input/cached/uncached/output. Total $0.630991 proxy at 10/1/50 per million uncached/cached/output excluding priority and grading. Evidence in `~/.local/state/lca/experiments/concise-screen-1227/` includes frozen source, manifest, wire bodies, traces and regrades.

| First cell and task | Seconds (delta) | Model | Tools | Tokens | Proxy USD (delta) | Operations |
|---|---|---|---|---|---|---|
| 0 simple_prompt | 2.976 → 3.312 (+0.336) | 1 → 1 | 0 → 0 | 7250/3840/3410/5 → 6266/3840/2426/5 | 0.038190 → 0.028350 (-0.009840) | — → — |
| 2 multi_location_edit | 17.337 → 23.649 (+6.312) | 5 → 6 | 7 → 9 | 40536/35468/5068/533 → 45475/40522/4953/786 | 0.112798 → 0.129352 (+0.016554) | apply_patch1 find2 grep1 read2 run1 → apply_patch1 find2 grep1 read3 run2 |
| 4 existing_codebase_edit | 25.977 → 23.835 (-2.142) | 5 → 5 | 11 → 11 | 45795/38542/7253/1149 → 42322/35899/6423/1073 | 0.168522 → 0.153779 (-0.014743) | apply_patch3 find2 read5 run1 → apply_patch3 find2 grep1 read4 run1 |
