# Astra and Ergo at low reasoning

Both models scored 100/100 on the bounded-discount change, including hidden cases for invalid caps, correct tax after a cap, scope, and verification after editing. Advance the cheaper Ergo workflow to replication on fresh coding tasks. A single paired observation cannot establish a default.

| Task | Provider | Seconds | Model/tool calls | Input | Cache reads | Cache writes | Output | Estimated USD |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| Arithmetic | OpenAI GPT-6 Astra | 1.92 | 1/0 | 3,091 | 0 | 0 | 5 | 0.06232 |
| Arithmetic | Bedrock Ergo 1.0 global | 4.98 | 1/0 | 3,607 | 0 | 3,603 | 69 | 0.00471 |
| Bounded discount | OpenAI GPT-6 Astra | 21.99 | 5/12 | 26,911 | 19,968 | 0 | 1,076 | 0.28640 |
| Bounded discount | Bedrock Ergo 1.0 global | 36.64 | 8/17 | 65,321 | 51,833 | 13,456 | 4,951 | 0.03326 |

Elapsed time covers the driver process through exit, excluding the external grader. Both used HTTPS/SSE, low reasoning, local tools and isolated fixture copies. The seeded order placed Astra first in both pairs. The providers had different tokenizers, cache behavior, and service tiers. Cache reads and writes are included in total input.

Astra requested priority. The table uses OpenAI Fast list prices as an API-equivalent estimate for OAuth traffic. The registered Standard-rate estimates were $0.03116 and $0.14320. Ergo uses global Standard list prices. [OpenAI pricing](https://developers.openai.com/api/docs/pricing) and [AWS pricing](https://aws.amazon.com/products/ergo/pricing/).

The arithmetic grader accepted Astra and scored Ergo 20/100 for restating the question with the correct answer. The screen stopped. A symmetric wording regrade accepted both original answers, with original grades retained. The coding pair ran under a separate registration with the original coding grader. Raw requests, responses, registration hashes, elapsed times, tool counts and grades are under ~/.local/state/lca-evals/astra-ergo-20261202/.
