# Predictive inspection on mixed requests · 13 December 2026

**Keep automatic prefetch out of production.** The [registration](../../evals/theories/frozen/astra63_predmix_1213.json) covers performance and exact activation on the fixed prompts. An additional offline check exposed a separate problem with interpreting user intent before the first model call.

The driver prototype looks for a single identifier with parentheses or an underscore. It uses a local rg process for definition lookup, reads up to 32 lines for one match and tells the model the excerpt counts as inspection. It adds a user-role data message. Unlike the [earlier screens](2026-12-13-astra63-prediction.md), it checks some negative phrases, requires a brace for C definitions to avoid matching Python assertions, and times setup in both arms. The offline preflight caught the assertion problem before registration.

### Execution requests

The exact quiet_label prompt triggered zero automatic lookups, no model shell or job calls and no attached checks. Independent grading ran on the resulting artifacts outside the conversation. In a separate diagnostic, optout.lua replaced io.popen with a stub so no searches could execute. Five of ten handpicked paraphrases would have triggered a search. Examples include “No tools” and “Use only the text I pasted.” This diagnostic is a counterexample, not an estimate of real-world frequency. Adding more phrases would leave the same problem. The prototype also bypasses session executor selection and is unsuitable for remote or restricted sessions.

### Method

Astra 6.3 high priority, two randomized blocks of six adjacent pairs. The same fixtures repeat, so the ten coding pairs represent five distinct tasks. Each block includes arithmetic. Trials use seeded defects in a copied LCA Lua tree and more-itertools, plus small Python fixtures. The multi-file fixture requires correcting both per-item rounding and aggregation. The ambiguity case defines the same symbol in an importer and an exporter. The unnamed request describes padding behavior without naming the implementation. This is a short-task comparison. It gives limited evidence about long sessions, unsupported languages or deployment costs.

Evidence is under `~/.local/state/lca/experiments/astra63-predmix-1213`. Frozen arm trees and digests, fixtures, grades, regrades, prompts, requests, usage, lookup counters and timing are retained. Use the frozen trees for reproduction. They include the final preflight regex adjustment. The analysis uses the registered paired bootstrap with 10,000 draws and seed 6681. Repeated tasks limit how widely these estimates generalize.

### Results

All 24 original and independent grades passed. Required local checks and all activation checks passed. The registered efficiency criteria passed. Coding responses fell from 36 to 31 (−13.9%), input from 315,822 to 262,995 (−16.7%), uncached from 64,302 to 53,587 (−16.7%) and output from 3,296 to 2,948 (−10.6%). Model tools fell from 45 to 37. Six searches and four reads bring total operations to 47 (+4.4%). Lookup setup took 5.8–9.2 ms. Time fell from 110.427 to 102.188 seconds (−7.5%) and proxy from 1.059340 to 0.892678 (−15.7%). One-sided 90th percentile ratios were 1.012 for time and 0.918 for cost. A small time regression remains plausible.

- In both named_field pairs (vk6–7 and vk20–21), the model applied the patch and ran the test on its first response. Eight total responses became four.
- In both multi_units pairs the model still read report.py and test.py. The control read duration.py alongside those files. Eight responses in either arm.
- Arithmetic controls are excluded from coding totals. No excerpt was supplied in either duplicate_key pair (six responses per arm), either quiet_label pair (six per arm), or either plain_windows pair (eight baseline and seven treatment). Do not credit prediction for the one-response difference without an excerpt.

Next test a model-requested definition lookup inside the ordinary read executor, leaving the initial decision to inspect with the model. Compare against ordinary parallel grep and read on tasks where discovery currently takes two rounds. A model-requested lookup cannot remove the first round, but could combine search and read without autonomous shell work.

Rows are in launch order. Verify is the predictor. Change subtracts base. Auto counts searches plus reads. Input includes cached tokens. Proxy weights per million are 10 uncached, 1 cached and 50 output.

| Cell | Arm | Task | Responses | Tools | Auto | Operations | Input | Cached | Uncached | Output | Seconds | Proxy | Tool counts |
|---|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0 | base | simple_prompt | 1 | 0 | 0 | 0 | 7696 | 3840 | 3856 | 5 | 2.072 | 0.04265 |  |
| 1 | verify | simple_prompt | 1 | 0 | 0 | 0 | 7706 | 3840 | 3866 | 5 | 2.206 | 0.04275 |  |
| | | Change | 0 | 0 | 0 | 0 | 10 | 0 | 10 | 0 | 0.134 | 0.0001 | |
| 2 | base | quiet_label | 3 | 2 | 0 | 2 | 23600 | 19328 | 4272 | 112 | 6.973 | 0.067648 | read 1, apply_patch 1 |
| 3 | verify | quiet_label | 3 | 2 | 0 | 2 | 23639 | 19328 | 4311 | 117 | 7.563 | 0.068288 | read 1, apply_patch 1 |
| | | Change | 0 | 0 | 0 | 0 | 39 | 0 | 39 | 5 | 0.59 | 0.00064 | |
| 4 | verify | plain_windows | 4 | 5 | 0 | 5 | 39718 | 31744 | 7974 | 384 | 11.679 | 0.130684 | grep 2, read 1, apply_patch 1, run 1 |
| 5 | base | plain_windows | 4 | 5 | 0 | 5 | 38207 | 28416 | 9791 | 393 | 12.057 | 0.145976 | grep 2, read 1, apply_patch 1, run 1 |
| | | Change | 0 | 0 | 0 | 0 | 1511 | 3328 | -1817 | -9 | -0.378 | -0.015292 | |
| 6 | verify | named_field | 2 | 2 | 2 | 4 | 16602 | 11520 | 5082 | 196 | 6.381 | 0.07214 | apply_patch 1, run 1 |
| 7 | base | named_field | 4 | 5 | 0 | 5 | 37242 | 30720 | 6522 | 413 | 12.106 | 0.11659 | grep 1, read 2, apply_patch 1, run 1 |
| | | Change | -2 | -3 | 2 | -1 | -20640 | -19200 | -1440 | -217 | -5.725 | -0.04445 | |
| 8 | verify | duplicate_key | 3 | 5 | 1 | 6 | 24106 | 19456 | 4650 | 275 | 11.219 | 0.079706 | read 3, apply_patch 1, run 1 |
| 9 | base | duplicate_key | 3 | 4 | 0 | 4 | 23927 | 19456 | 4471 | 252 | 8.605 | 0.076766 | read 2, apply_patch 1, run 1 |
| | | Change | 0 | 1 | 1 | 2 | 179 | 0 | 179 | 23 | 2.614 | 0.00294 | |
| 10 | verify | multi_units | 4 | 5 | 2 | 7 | 33055 | 27776 | 5279 | 508 | 13.157 | 0.105966 | read 2, apply_patch 2, run 1 |
| 11 | base | multi_units | 4 | 6 | 0 | 6 | 32968 | 27904 | 5064 | 480 | 13.782 | 0.102544 | read 3, apply_patch 2, run 1 |
| | | Change | 0 | -1 | 2 | 1 | 87 | -128 | 215 | 28 | -0.625 | 0.003422 | |
| 12 | verify | simple_prompt | 1 | 0 | 0 | 0 | 7707 | 3840 | 3867 | 5 | 2.062 | 0.04276 |  |
| 13 | base | simple_prompt | 1 | 0 | 0 | 0 | 7698 | 3840 | 3858 | 5 | 2.518 | 0.04267 |  |
| | | Change | 0 | 0 | 0 | 0 | 9 | 0 | 9 | 0 | -0.456 | 9e-05 | |
| 14 | base | quiet_label | 3 | 2 | 0 | 2 | 23609 | 19328 | 4281 | 111 | 8.246 | 0.067688 | read 1, apply_patch 1 |
| 15 | verify | quiet_label | 3 | 2 | 0 | 2 | 23636 | 19328 | 4308 | 114 | 7.893 | 0.068108 | read 1, apply_patch 1 |
| | | Change | 0 | 0 | 0 | 0 | 27 | 0 | 27 | 3 | -0.353 | 0.00042 | |
| 16 | verify | duplicate_key | 3 | 5 | 1 | 6 | 24106 | 19456 | 4650 | 279 | 8.975 | 0.079906 | read 3, apply_patch 1, run 1 |
| 17 | base | duplicate_key | 3 | 5 | 0 | 5 | 24059 | 19456 | 4603 | 265 | 9.212 | 0.078736 | read 3, apply_patch 1, run 1 |
| | | Change | 0 | 0 | 1 | 1 | 47 | 0 | 47 | 14 | -0.237 | 0.00117 | |
| 18 | base | multi_units | 4 | 6 | 0 | 6 | 32952 | 24064 | 8888 | 487 | 14.874 | 0.137294 | read 3, apply_patch 2, run 1 |
| 19 | verify | multi_units | 4 | 5 | 2 | 7 | 32990 | 27776 | 5214 | 505 | 15.705 | 0.105166 | read 2, apply_patch 2, run 1 |
| | | Change | 0 | -1 | 2 | 1 | 38 | 3712 | -3674 | 18 | 0.831 | -0.032128 | |
| 20 | verify | named_field | 2 | 2 | 2 | 4 | 16644 | 11520 | 5124 | 222 | 7.907 | 0.07386 | apply_patch 1, run 1 |
| 21 | base | named_field | 4 | 5 | 0 | 5 | 41372 | 32896 | 8476 | 400 | 12.937 | 0.137656 | grep 1, read 2, apply_patch 1, run 1 |
| | | Change | -2 | -3 | 2 | -1 | -24728 | -21376 | -3352 | -178 | -5.03 | -0.063796 | |
| 22 | base | plain_windows | 4 | 5 | 0 | 5 | 37886 | 29952 | 7934 | 383 | 11.635 | 0.128442 | grep 2, read 1, apply_patch 1, run 1 |
| 23 | verify | plain_windows | 3 | 4 | 0 | 4 | 28499 | 21504 | 6995 | 348 | 11.709 | 0.108854 | grep 2, apply_patch 1, run 1 |
| | | Change | -1 | -1 | 0 | -1 | -9387 | -8448 | -939 | -35 | 0.074 | -0.019588 | |
