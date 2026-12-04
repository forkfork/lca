# Six models on two LCA coding tasks

Each model ran once on each fixture at low reasoning using local OpenAI OAuth with explicit default (Standard) tier for GPT, and global Bedrock in us-west-2 for Ergo, with local tools and fresh workspaces. A separate arithmetic control checked the transport. The eval checkout extended the session model allowlist so the four additional GPT IDs could use the existing OpenAI provider. Outgoing requests were checked for the exact profile, reasoning effort and tool settings. Elapsed time includes model inference and tool execution. Costs use observed tokens and published rates, including cache reads and writes.

| Model | Task | Grade | Seconds | USD | Input | Cache reads | Cache writes | Output | Model/tool calls |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| ergo | simple_prompt | 100 | 3.4 | 0.00460 | 3612 | 0 | 3608 | 30 | 1/0 |
| ergo | existing_codebase_edit | 100 | 30.6 | 0.03319 | 54887 | 41097 | 13762 | 4909 | 7/18 |
| ergo | repeated_text_edit | 100 | 21.1 | 0.01589 | 40403 | 32689 | 7686 | 1759 | 7/9 |
| 6.2-astra | repeated_text_edit | 100 | 46.6 | 0.13610 | 18742 | 3200 | 0 | 262 | 5/4 |
| 6.2-astra | simple_prompt | 100 | 2.1 | 0.02503 | 3104 | 0 | 0 | 5 | 1/0 |
| 6.2-astra | existing_codebase_edit | 100 | 23.0 | 0.14409 | 19965 | 5888 | 0 | 728 | 4/7 |
| 6.2-sol | repeated_text_edit | 100 | 21.5 | 0.03816 | 20574 | 3328 | 0 | 334 | 5/4 |
| 6.2-sol | simple_prompt | 100 | 1.3 | 0.00626 | 3103 | 0 | 0 | 5 | 1/0 |
| 6.2-sol | existing_codebase_edit | 100 | 25.1 | 0.05176 | 26298 | 5376 | 0 | 938 | 5/10 |
| 6.1-terra | existing_codebase_edit | 100 | 24.3 | 0.01280 | 26391 | 19456 | 0 | 978 | 5/11 |
| 6.1-terra | simple_prompt | 100 | 2.1 | 0.00313 | 3104 | 0 | 0 | 5 | 1/0 |
| 6.1-terra | repeated_text_edit | 100 | 11.2 | 0.00742 | 19737 | 14720 | 0 | 334 | 5/6 |
| 6-luna | simple_prompt | 100 | 4.1 | 0.00031 | 3100 | 0 | 0 | 5 | 1/0 |
| 6-luna | existing_codebase_edit | 10 | 18.4 | 0.00204 | 30336 | 14848 | 0 | 680 | 5/10 |
| 6-luna | repeated_text_edit | 100 | 12.5 | 0.00091 | 21409 | 15872 | 0 | 398 | 5/8 |
| 6-astra | existing_codebase_edit | 100 | 30.2 | 0.17846 | 27016 | 16128 | 0 | 1069 | 5/12 |
| 6-astra | simple_prompt | 100 | 1.6 | 0.03124 | 3099 | 0 | 0 | 5 | 1/0 |
| 6-astra | repeated_text_edit | 100 | 25.0 | 0.10619 | 21189 | 16000 | 0 | 766 | 5/7 |

The coding totals include failed attempts and exclude the arithmetic control. Both coding graders run independent artifact checks. The discount task checks public and hidden behavior, scope and verification. The pipeline task checks that the intended edit was made and that surrounding files and configuration were preserved. One run per cell gives no estimate of run-to-run variation. Keep these results descriptive and require broader replication before changing the default.

Raw requests, responses, workspaces, grades and frozen configuration are in `~/.local/state/lca-evals/six-model-local-openai-20261204/` (GPT) and its sibling `six-model-20261204/` (Ergo). Preliminary Bedrock GPT access checks failed before inference and are excluded.
