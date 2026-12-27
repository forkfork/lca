# Find and ship one worthwhile LCA improvement

Keep investigating, prototyping and testing until one improvement earns inclusion in LCA and is implemented, locally installed and verified. Start from the current checkout, AGENTS.md, evals/EXPERIMENTS.md and recent decisions. Preserve unrelated work. A failed experiment is a reason to try another approach within budget.

1. Rank problems by frequency, severity and potential benefit in real sessions. Check distinct projects and sessions so repeated fixtures do not dominate. Inspect the actual failed or expensive calls before choosing a mechanism.
2. Prefer the smallest reversible change. Consider correctness, latency, cost and simplification. Name the maintenance cost, expected reach, useful effect and unacceptable regressions before each experiment. Preserve user settings, visible progress, requested verification, recovery opportunities and useful diagnostics.
3. Reproduce defects offline. For model-dependent changes register a cheap paired screen with independent grading and activation checks. Keep complete evidence and account for failed runs. Drop misses, including changes that move work elsewhere. A promising screen earns fresh validation only.
4. Use repeated, counterbalanced validation on fresh representative tasks before shipping a model-dependent change. Include negative controls, failure cases and long tasks when relevant. For deterministic bug fixes, demonstrate the original failure and test the corrected behavior, compatibility and edge cases directly.
5. Implement the smallest validated change, add regression coverage, remove experimental switches, run focused tests, make local and the full suite. Record results, limitations, trade-offs and rollback. Do not commit, publish or push unless asked.

Choose the next experiment yourself. Continue after ordinary setbacks. Stop when a worthwhile fix is verified, the agreed time or spending budget is exhausted, or a concrete blocker requires my input. At a limit, report the best evidence, total spend estimate, remaining uncertainty and next experiment. Never relax a failed gate to declare success.

Suggested bounds for a new session are 60 minutes and $10 of estimated model-trial cost, whichever comes first. Include failed attempts, check before launches and report pricing exclusions. Estimates are not billing caps.
