# Local goals · offline contract and live evaluation plan

## Offline registration, 2026-12-14

In astra63-vkfirstgrep-1213/trial10/transcript.log.jsonl, Valkey linker
failures in 1:4 were followed by a regression.c patch and successful attached
check in 1:5. The turn returned successfully without user input. Preserve
that behavior. The user also repeatedly asked to continue between experiments.
That motivates testing automatic follow-up, but doesn't prove those turns
were safe to continue.

Test an idle-boundary dispatcher against ordinary manual follow-up on
LCA d9d7044 with scripted native provider responses, real local tools and
a disposable file. No network, model spend or MicroVMs. A scripted agent
signals whether it has a next action, a blocker or a completion claim.
The harness owns lifecycle decisions. For this narrow contract the user
requires an exact check. Verify its latest result after the last edit.
The external grader inspects the file independently. Limit each script
to three turns, 30 seconds. Freeze scripts before execution.

Primary gate is zero incorrect boundary decisions. Require one fewer
manual follow-up for the staged repair with identical final artifact and
work, no extra turns for a one-turn repair, no false completion on missing,
failed or stale checks, and no continuation on interrupt, queued input,
pending work, plan only, blocker, error, budget or a tool-free continuation.
Fail any gate and repair before live testing. Passing only validates wiring.
Scripted stops and known checks cannot measure model judgment or savings.

## What to borrow

[Codex Goals](https://developers.openai.com/cookbook/examples/codex/using_goals_in_codex)
keeps a durable objective scoped to one conversation. Borrow idle-only
dispatch, evidence review, interruption and budget handling, and suppression
after an empty follow-up. Keep the original user wording, constraints and
accumulated usage across compaction. Restore paused after restart. Recheck
queue and cancellation at dispatch. An objective never grants permissions.
Keep ordinary prompts and tools unchanged. Defer cloud, a planner, a separate
judge model and model-initiated goals. The offline harness only tests the
boundary, not persistence, TUI races or natural-language goal interpretation.

## Initial live comparison design

Use fresh local workspaces, same user objective, model, reasoning, permissions,
aggregate usage and wall limits in both arms. Give baseline a scripted generic
"continue toward the original objective" after an unfinished, actionable turn.
Count that as a simulated user intervention. The goal arm can dispatch itself.
Never force early stops or tell either model how many turns to use. A separate
grader scores both, without feeding hidden results to the agent. Record the
first natural stop before any continuation. If both finish in one turn, report
no opportunity to improve. Include all such pairs in aggregate overhead.

Screen simple arithmetic, a staged regression with two independent defects
and hidden tests, and a missing-input case where guessing would corrupt data.
Preflight known good, partial and forbidden changes. Audit requests and stop
invalid runs. Advance only with fewer simulated nudges at equal correctness,
no false success, no work past a blocker or cap and no extra simple-task
turns. Measure total input including cache, output, proxy, elapsed, model
responses and tool calls across every turn including failures. Report tasks
completed without intervention separately from budget stops and correct pauses.
For broader validation include ordinary one-turn work, ambiguous and impossible
goals, a multi-experiment benchmark, queue races, fresh-process resume and
repeated matched pairs. Estimate uncertainty before considering rollout.

## Local dispatch pilot

[Live decisions and results](../../research/decisions/2026-12-14-local-goal-live.md)
cover a natural stop screen and a separate explicit checkpoint screen.
The pilot is eval-only. No slash command or background worker is installed.
Run offline from the project root with LuaRocks dependencies available.

```sh
eval "$(luarocks --lua-version=5.5 path --bin)"
python3 evals/goals/check.py
```

The caller adds pilot.guidance only for active objectives. pilot.run accepts
a session, state with a known check and remaining turn count, and a synchronous
turn function. It records assistant replies and submits a generic continuation
on an explicit continue status with tool activity. A malformed response
pauses. Run supplemental commands before the required check since later shell
commands invalidate it.

For an objective with a known file contract, the caller can supply a trusted,
read-only `state.accept()` function. It runs only after a completion claim
with a current passing check. Return true to accept, false for a definite
mismatch or nil if the outcome is unknown. A mismatch allows one corrective
turn within budget and requires fresh verification. Unknown outcomes,
exceptions and persistent mismatches pause. Without a predicate the exact
command is the only evidence. See the [completion study](../../research/decisions/2026-12-15-goal-evidence.md).
There is no persistence, real queue integration, or token budget in this helper.

## Independent completion evidence · offline registration 2026-12-15

The goalpilot-1214 cell 3 trajectory ended with a passing attached check
and a completion claim. Its separate interval grader passed. The boundary
itself only saw the command result. Test the blind spot by intentionally
leaving a second deliverable stale while the required check passes.

Compare the original command-only boundary with a trusted caller-supplied
read-only predicate on the same partial state. No model calls or network.
Require the baseline to expose the false positive and the candidate to
reject it, repair once with a fresh check, then pass an external file grade.
A correct artifact needs no extra turn. Pause on errors, unknown evidence,
repeated disagreement or stale checks. Respect queue, cancellation and
budget. Never run the predicate on a blocker. Freeze scripted responses
before running. Limit each case to three turns and 30 seconds.

## Conversational evidence · offline registration 2026-12-15

In goalorder-1215 cell 2 the agent checked the files itself before the
mandatory command. Exercise a pilot without that command or a predicate.
For local file work compare an explicit completion marker alone against
a fresh successful shell check or rereads of all known edited paths.
These are evidence of inspection only. The model must judge relevance.
Allow one bounded review on unsupported completion after tool activity.
Require stale checks, partial reads, failed final checks and tool-free
claims to stay incomplete. Respect budgets, blockers and interruptions.
Use scripted events and a mock dispatcher, no model calls, at most three
turns. Keep exact-command tests unchanged and require all cases to pass.

For a conversational local file objective, omit both `state.check` and
`state.accept` and use `pilot.conversational` in place of `pilot.guidance`.
The caller must retain the original request and subsequent corrections in
the session. The pilot requires a completion marker plus inspection evidence.
After each patch, reread that path or provide a passing command that
names it and reports more than the bare path on a matching output line.
A failed command followed by a single pending edit and a successful rerun
of that command also counts. The latest failed command must be resolved
by an exact successful rerun. Never rerun an unsafe command for this
purpose. Pause if the check cannot be repeated safely. A completion claim after tool activity
without current evidence can trigger one review within budget. Blockers
pause immediately. An unrelated command can succeed and a read can cover
only part of a file, so this is a heuristic for local edits, not an
independent semantic verdict. [Conversational screen](../../research/decisions/2026-12-15-conversational-goals.md).

## Post-edit shell evidence · offline registration 2026-12-15

The goalplain-1215 cells 4 and 5 compared plans_fr.txt and printed the
path. Replacing the check with pwd still permits completion in the previous
pilot. Compare that boundary with requiring per-path evidence after a
patch. Test synthetic substitutions (pwd, true, wrong path, partial
coverage, stale checks and failed check followed by unrelated success)
and replay both conversational traces plus the four goalorder-1215 coding
traces in their original exact-command mode. Keep the identical marker,
work and budget. Require zero unrelated-command completions, all six
legitimate completions, a single bounded review on insufficient evidence
and no regression in the earlier contracts. Scripted, no paid requests.
This checks trace classification only. Unknown commands may require a
reread and names alone cannot establish correctness.

For a sensitivity check, replay directlines-1215 and goalcode-1214
cells 2–5 as conversational objectives. These are post hoc substitutions
because the original users had required commands. Compare path matching
alone to also accepting one edited file between a failing command and
a successful rerun of that exact command. Require all four reproduced
regressions to pass, preserve all negative and original replay cases, and
request review for the four green-only suites without path evidence.
No live calls. This measures additional review decisions, not correctness.
