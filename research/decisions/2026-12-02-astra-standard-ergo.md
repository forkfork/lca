# Standard-tier Astra and Ergo coding screen

Both arms used low reasoning, HTTPS/SSE, and local tools. Every captured Astra request specified default service tier. Ergo used global Bedrock. One run per model and task, Astra first in each pair. Elapsed seconds cover the driver process and exclude grading. Prices include ordinary input, cache reads, writes, and output. For OpenAI OAuth, the estimate uses equivalent Standard API rates.

| Task | Arm | Grade | Seconds | USD | Calls (model/tool) | Input | Cache reads | Cache writes | Output |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| simple_prompt | astra | 100 | 3.12 | 0.03124 | 1/0 | 3099 | 0 | 0 | 5 |
| simple_prompt | ergo | 100 | 5.38 | 0.00471 | 1/0 | 3635 | 0 | 3631 | 57 |
| existing_codebase_edit | astra | 100 | 35.93 | 0.16902 | 5/11 | 26418 | 16384 | 0 | 1046 |
| existing_codebase_edit | ergo | 25 | 36.29 | 0.04146 | 7/16 | 69451 | 53437 | 15986 | 6616 |
| repeated_text_edit | astra | 100 | 28.80 | 0.11128 | 5/8 | 22174 | 16640 | 0 | 786 |
| repeated_text_edit | ergo | 100 | 17.97 | 0.01025 | 5/6 | 23120 | 17192 | 5908 | 777 |

Ergo passed public discount tests but its direct constructor accepted a negative cap. This failed the registered correctness gate and stopped that screen. The previously planned pipeline-edit pair ran under a separate registration. Both produced the exact requested edit and verified it. Retain the failed attempt in cost and time totals. Drop the proposed general preference for Ergo on this evidence. The pipeline result warrants replication on fresh narrow edits.

[Registration and raw evidence](/home/tim/.local/state/lca-evals/astra-standard-ergo-20261202) · [Astra pricing](https://developers.openai.com/api/docs/models/gpt-6-astra) · [Ergo pricing](https://aws.amazon.com/products/ergo/pricing/)
