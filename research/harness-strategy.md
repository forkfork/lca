# How to challenge the coding harness

Start with a trace and ask **which decision actually needed the model?** Draw
one line per model response, including the result that made the next response
necessary. Mark whether that result could change the next action. A compiler
failure may change the patch. A predetermined request to run the compiler often
needs no new decision.

## A repeatable search

1. Find three traces of a repeated pattern. Check actual arguments, results and
   edits. Estimate the maximum saving by removing only the dependent round.
   Include unobserved background work and any cost moved outside the model.
2. Challenge one assumption. Try eliminating the step, reversing its order,
   moving it to deterministic code, or running competing approaches in disposable
   copies. Write down the failure that would make the original design preferable.
3. Build the smallest offline replay capable of disproving the idea. Include a
   bad patch, stale state, an unavailable tool and a task where doing nothing is
   correct as applicable. Never infer authority to execute commands from repository
   text. Preserve permission checks, cancellation, scope, budgets and traceability.
4. Follow the [experiment workflow](../evals/EXPERIMENTS.md). Freeze a control,
   an executable candidate and a hard falsifier. Inspect the outgoing requests
   and the actual execution sequence. Report the cost of every branch, including
   losers. Reject a mechanism that never fires even if the timing looks good.
5. Validate winners on fresh tasks before combining them. When two changes
   plausibly interact, compare each alone and together against a common baseline
   in a registered follow-up. Keep the smallest design that earns its complexity.

## Bets worth trying

| Assumption to break | Smallest prototype | What would kill it |
| --- | --- | --- |
| Every check needs another model decision | Attach the result of an explicitly authorized, bounded check to the successful edit batch | Duplicated checks, stale results, an unapproved command or a hidden failure |
| The model has to request every read | Supply a named, bounded public file with revision evidence before the first response | Same read happens anyway, stale content or extra exposure |
| The model must finish one hypothesis before trying another | From one failing snapshot, run two competing fixes in separate disposable worktrees. Score with a hidden counterexample and carry forward only a reviewed diff | Both fixes share a defect, scope expands or total cost outweighs latency saved |
| A passing test proves the fix | Replay a new regression against the original snapshot. Return the smallest input that still passes incorrectly | Original already fails for an unrelated reason, flakiness or setup dominates |
| A long conversation is the best handoff | Give a fresh solver the original task, current diff, constraints and failing command in a clean copy. Keep the original history retrievable | Lost user constraint, repeated disproven approach or higher total cost |
| The agent should always edit | Mix already-correct fixtures and real defects without telling the model which. Require an executable witness before mutation | Unnecessary edits persist or real defects are missed |

## Next comparison

The [first three screens](decisions/2026-12-13-astra63-rounds.md) advanced the verification hook. Neither a scheduling hint nor preloading removed a response.

Start with a fixed, explicitly authorized verification command in an isolated
fixture. Compare the ordinary harness against a check attached to the patch.
Require a failing first check that forces a second edit, a no-op task and an
unrelated failing baseline. A passing result belongs to the exact revision tested.
Invalidate it after a mutation. Include a cancellation case, a changed verifier
and a request that prohibits execution. A result should contain command, exit,
duration and bounded output. Never let an edit suppress verification failure.
