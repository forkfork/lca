# Defer parallel verification on short tasks

Offline accounting of all 20 [natural-use sessions](2026-12-26-natural-focus.md).
Both arms are pooled for latency attribution because the focused read
never activated. No new model runs. For example, cell 4, call 1:5 spent
about 1.75 seconds in the model request and 103 ms running the test.
Cell 6 calls 1:2–3 show verification inside patch batches.

| Component | 16 coding turns | 4 arithmetic turns |
|---|---:|---:|
| Elapsed | 282.301 s | 12.852 s |
| Model requests | 280.077 s | 12.838 s |
| Tool batches | 2.056 s | 0 s |
| Model and batch overlap | 0 s | 0 s |
| Remaining time | 0.168 s | 0.014 s |

Model requests include client and network latency. Of 67 coding requests,
15.371 seconds in aggregate elapsed before their first transport chunks.
A chunk need not contain visible text. Last responses took 58.780 seconds
of model time (20.8% of elapsed). This includes reasoning and transport,
so shortening the final text cannot recover all that time. Thirty attached
checks occupied 1.045 seconds inside batches. Standalone tests are counted
in batch time but not the attached subset. Tool batch share ranged from
0.11% to 1.32% per coding turn, median 0.59%.

Even eliminating all foreground batch intervals saves at most 0.73%
overall under unchanged model behavior. No case for scheduling complexity
on these tasks. Profile long builds separately and check for independent
work before testing concurrency. For short edits prioritize model calls
whose only purpose is predictable verification or reporting. Preserve
red/green evidence, unexpected failures, user-requested detail and caveats.

Use `python3 evals/trace_latency.py LOG.jsonl ...` with complete single-turn
eval traces. It unions paired monotonic intervals and rejects incomplete
spans. All coding durations matched runner metrics to within 2 ms. Inputs
and derived coding-latency.jsonl and control-latency.jsonl are under
~/.local/state/lca/experiments/natural-focus-1226/.
