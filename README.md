# lca — lua coding agent

A small coding-agent harness, written in Lua 5.5, with a carefully made terminal
interface. The aim is simple: make working with a model feel clear, useful, and
lovely—not like watching an opaque process churn.

![LCA coding agent demo](demo.gif)
LCA supports **Amazon Bedrock and OpenAI** because that's what I use. If you want
the vibes but with a different provider, I recommend forking, adding your provider
support, and removing the Bedrock / OpenAI code—it'll take you about five minutes.
The model brings the reasoning. LCA provides the working environment: files,
tools, conversation state, background jobs, and a readable account of what happened.
Use it to understand a codebase, make a change, and check the result.

**[Install LCA](#install)** · [Start working](#start-working) · [Providers and models](#providers-and-models)

While LCA works, press **Ctrl-T** to inspect a tool, use `/steer` to correct
the current turn, or press Enter to queue a follow-up. For longer tasks,
use `/goal` to set a completion check and `/jobs` to see running commands.

## Why

LCA is a place to experiment with coding-agent harness ideas that feel too
bleeding-edge for Codex: high-risk approaches, unusual interactions, and things
that might fail before they become useful. A small personal harness gives me room
to try them, measure what happens, and throw away what doesn't work.

Self-improvement is part of that experiment: use evidence from real runs to find
where the harness gets in the model's way, test a change, and make the next run
better. Logs, regression tests, and experiments in `research/` help distinguish
an improvement from something that merely sounds clever.

Another idea is making a session independent of the machine it started on. Start
locally, move to the cloud mid-session, keep interacting while the agent works
there, then bring the session and its changes home. The aim is for that handoff
to feel seamless, with your conversation, plan, and queued work coming along.

### How LCA used fewer model turns than Codex on Valkey

We gave LCA and Codex CLI 0.177.3 the same two Valkey bug fixes using
GPT-6.3 Astra with high reasoning. Each harness ran each task six times in
fresh sessions. **Both passed all 12 coding runs.** Every fix passed hidden C
checks and included a regression test that failed on the original source.

| Across 12 coding runs per harness | Codex CLI | LCA |
|---|---:|---:|
| Model responses | 85 | 63 |
| Input tokens, including cache hits | 1,757,873 | 784,810 |
| Uncached input tokens | 170,417 | 136,746 |
| Output tokens | 20,114 | 20,792 |
| Total tokens | 1,777,987 | 805,602 |
| Estimated cost at illustrative rates | $4.30 | $3.06 |
| Elapsed time | 454.1 s | 427.9 s |

LCA used **55% fewer total tokens** overall, with savings of 26% to 72%
across the 12 pairs. It used fewer model responses in ten pairs, tied in one
and used one more in the other. The biggest difference was input. The two
harnesses generated similar amounts of output.

#### Where the tokens go

Each model request includes conversation history, so a tool result can count
toward input several times. In the first `memtoull` pair, LCA started with
a smaller request and finished two responses earlier. Here are the actual
input tokens per request, including cache hits.

```text
LCA      9,232 + 10,656 + 12,060 + 13,256 + 13,615                   =  58,819
Codex   14,495 + 15,099 + 17,596 + 18,323 + 18,899 + 19,331 + 19,806 = 123,549
```

Two things help keep that sum down. Send less source on each request, and
avoid asking the model to make a decision when the next step is already known.
The examples below are pseudocode. The benchmark measured both harnesses as
a whole, so it can't assign a share of the savings to each technique.

#### 1. Group independent inspections

The [tool instructions](lua/agent/tool_registry.lua) encourage the model to
request independent operations together. In that first run, LCA issued four
calls in one response. It waited for the search results before choosing which
lines to read, then requested both slices in the next response.

```text
# Model response 1
request_together(
    grep("src/util.h", "memtoull"),
    grep("src/util.c", "memtoull|strtoull|ULLONG_MAX|#include <limits.h>"),
    find("src", "AGENTS.md", max_depth=1),
    run("check Git status, look for clang-format and reserve a temp path")
)

# Model response 2, using the locations returned above
request_together(
    read("src/util.c", offset=239, limit=62),
    read("src/util.h", offset=29,  limit=44)
)
```

That took six tool calls but only two model responses. The saving comes from
returning a batch of results together, even when some tools run sequentially.

#### 2. Reuse enough source to make a precise edit

When [grep returns source context](lua/agent/tools/source_evidence.lua), it
merges overlapping windows around matches and caps the evidence at 20,000
bytes. The model can use that text directly. It still needs a focused read
when a match is ambiguous, incomplete or likely to have changed.

```text
source = relevant_text_already_in_conversation(file)
if source_is_uncertain(source):
    source = request_focused_read(file, missing_lines)

# Both changes are known and refer to the same version of the file.
patch = make_contextual_diff(source, [
    reject_missing_digits,
    check_for_overflow_before_multiplying
])
```

Both guards went into one patch to `src/util.c`. The patch tool located
each change using the surrounding source text, so the model could make
both edits without reading the file again.

#### 3. Return the test result with the patch

When a fast, safe check is known, the model can supply it with the final
patch in a batch. The [execution loop](lua/agent/core.lua) runs the check
after the edit succeeds and sends both outcomes back together. The model
still gets to decide what to do with a failure.

For long commands, [run](lua/agent/tools/run.lua) keeps the opening
diagnostics and roughly the last 4,000 bytes within a 20,000-byte limit.
It marks the omitted middle so the model can see the final test count or
error and tell when it needs a narrower check.

```text
# Model response 3
apply_patch(create="regression.c", content=test, check=compile_and_run)
# Result: file created, test failed on the original implementation.

# Model response 4, after confirming the failure was the expected bug
apply_patch(update="src/util.c", diff=patch,
            check=compile_and_run + " && git diff --check")
# Result: patch applied, regression passed, whitespace check passed.

# Model response 5
report_fix_and_checks()
```

The [verification rules](lua/agent/verification.lua) skip the attached check
if a tool failed or the batch included a shell command or background job.
The check consumes a tool call. It saves a model request when the alternative
would be a separate response just to launch the test. In this pair Codex
used separate responses for both checks. It combined editing and testing in
later runs too.

#### What that means for cost and speed

**Why the cost difference was smaller.** Most of the input LCA avoided
was cached. At $10 per million uncached input tokens, $1 per million cached
tokens and $50 per million output tokens, LCA cost an estimated 29% less
overall and less in 11 of 12 pairs. These are comparison rates, not a bill.

**Speed varied.** LCA took 6% less time overall and finished first in eight
pairs. Individual runs ranged from 25% faster to 35% slower than Codex.
On `memtoull`, LCA used about half as many tokens but took three seconds
longer across six runs. All the net time savings came from `sdstrim`.
Repeating two fixes tells us how consistent these results are on those
tasks. Other workloads may behave differently.

[Per-run results, tool sequences and measurement limits](research/decisions/2026-12-13-valkey-codex-lca.md)

## Let a session keep working in the cloud

The standalone binary needs the optional [MicroVM host client](microvm/README.md)
configured through `LCA_BACKGROUND_COMMAND` for these commands. Local
[background jobs](#durable-command-jobs) need neither AWS nor the host client.

LCA runs locally by default. Two reasons to move work to an AWS MicroVM are
to keep a long task running while your laptop is off and to limit which
credentials a project script can access.

**Close your laptop during a long job.** Start a refactor or a test suite,
then use `/bg`. Once the handoff completes, you can shut down your laptop.
The agent and its tools run on AWS. Reconnect with `lca fg` and use `/local`
to bring the session and changes home and terminate the VM. Return before
the VM expires (eight hours by default). The model token can expire sooner.

**Keep unrelated keys out of reach.** A build script running locally as
your user may be able to read and send away SSH keys or AWS credentials
from your home directory. With `/sandbox`, the script runs on a copy of
the project. LCA leaves `~/.ssh`, `~/.aws` and the Codex refresh token on
your laptop. You can review the resulting diff before applying it.

The VM has internet access, its own AWS execution role and a temporary
Codex access token. Code running there can still send out anything it can
read, including secrets in project files, Git history or the conversation.
Only use projects you can send to AWS, and review returned code before
running it locally. See [what gets transferred](microvm/HANDOFF.md#project-and-credential-boundaries).

### Run one task and review the changes

Use `/sandbox fix the failing tests` in LCA, or start a fresh task from your shell:

```bash
lca sandbox "Fix the failing tests"
```

Stay attached to download the result automatically. LCA confirms VM termination
and shows a local diff. Type `apply`, `discard`, or press Enter to decide later
with `lca local`. The original Git staging area stays intact. Use `/sandbox auto`
or `lca sandbox --auto` for [verified automatic return](microvm/HANDOFF.md#one-task-sandbox).
This uploads project data to AWS and may incur charges.

### Keep chatting while the work runs remotely

Use `/cloud` to move your current session to an AWS Lambda MicroVM and
stay attached in the same terminal. Your project files, conversation, plan
and queued requests move with the agent. The indicator turns orange. You
can keep chatting, queue requests or use `/bg` to detach.

This is experimental and needs an AWS account. The first `/cloud` or `/bg` builds a reusable
LCA image and explains the extra wait; later handoffs reuse it. Backup storage is
set up automatically, with S3 checkpoints for recovery if the VM dies.
Local-only use needs no AWS setup. See the [MicroVM guide](microvm/HANDOFF.md)
for setup, lifetime limits, recovery, and what gets uploaded.

## Install

Binary releases and signed updates target Linux x86_64 and ARM64 only.
On macOS, build from source and rebuild to update. See the macOS instructions below.

### Standalone Linux (x86_64 and ARM64)

Download the binary from the [latest release](https://github.com/forkfork/lca/releases/latest)
and compare its SHA-256 with the release notes before installing. The
v0.1.20 binaries require glibc 2.34 or newer and system CA certificates.

| `uname -m` | Download |
| --- | --- |
| `x86_64` | `lca-linux-x86_64` |
| `aarch64` | `lca-linux-arm64` |

Run these commands in the download directory, changing the filename for ARM64:

```sh
mkdir -p "$HOME/.local/bin"
install -m 755 lca-linux-x86_64 "$HOME/.local/bin/lca"
"$HOME/.local/bin/lca" doctor
```

If `~/.local/bin` is on your `PATH`, run `lca` from your project directory.
Otherwise use `~/.local/bin/lca`. See [Start working](#start-working) for login.

```sh
lca update --check  # verify the latest signed release without installing
lca update          # install it, then restart LCA
lca rollback        # restore the previous binary saved by lca update
```

Updates are manual. `lca --version` shows the revision, UTC build date,
platform and release sequence. `lca --build-info` prints JSON including
the dependency lock, and `lca --licenses` prints the bundled notices.

The binary includes Lua. You can run it without installing a development
toolchain. Your project's build and test commands still need their usual tools.

### Build the standalone binary from source

On either Linux architecture, use Python 3.12+, curl, GNU Make,
a C toolchain, Perl and CMake (plus binutils for the smoke test):

```sh
make standalone-fetch  # download and verify pinned archives
make standalone        # offline build, smoke test and install
make standalone-test   # alternatively, build and test without installing
```

Keep `build/standalone/archives` for offline builds. Remove
`build/standalone/deps` to rebuild dependencies after a toolchain change.
Build on the oldest glibc you intend to support. Set `SOURCE_DATE_EPOCH`
to fix the UTC build date shown at startup.

`make standalone` atomically replaces `~/.local/bin/lca` after tests pass,
leaving running sessions and any linked LuaRocks launcher intact. Override
the directory with `LCA_BINDIR`. Builds embed the project public key by
default. Set `LCA_UPDATE_PUBLIC_KEY=` when building to disable updates.
See [release builds](docs/releases.md) for the Linux compatibility build,
signing, offline updates and rollback.

### LuaRocks installation

The LuaRocks build needs Lua 5.5, LuaRocks, a POSIX terminal, a C compiler, and OpenSSL 3+
development headers and libraries.

### macOS (build from source)

Install the Xcode command-line tools and the Homebrew prerequisites, then build
with Homebrew's OpenSSL prefix rather than an architecture-specific path:

```bash
brew install lua@5.5 luarocks curl openssl@3 cmake
LUA_PREFIX="$(brew --prefix lua@5.5)"
luarocks --lua-version=5.5 --local --lua-dir="$LUA_PREFIX" install lca OPENSSL_DIR="$(brew --prefix openssl@3)"
eval "$(luarocks --lua-version=5.5 --local --lua-dir="$LUA_PREFIX" path --bin)"
```

The native binding is tested locally on Ubuntu; macOS build verification is still
outstanding.

### Ubuntu

Ubuntu 26.04 provides Lua 5.5 and its development headers, but its `luarocks`
package is currently version 3.8 and cannot validate Lua 5.5 headers. Install the
runtime and build prerequisites from Ubuntu:

```bash
sudo apt install lua5.5 liblua5.5-dev build-essential curl libssl-dev libcrypt-dev
```

Then install LuaRocks 3.13 or newer from an
[upstream release](https://github.com/luarocks/luarocks/releases), rather than
Ubuntu's `luarocks` package:

```bash
curl -LO https://luarocks.org/releases/luarocks-3.13.0.tar.gz
tar xzf luarocks-3.13.0.tar.gz
cd luarocks-3.13.0
./configure --with-lua=/usr --lua-version=5.5
make
sudo make install
```

If the new executable is not the first `luarocks` on `PATH`, select it
explicitly. To install the published rock:

```bash
/usr/local/bin/luarocks --lua-version=5.5 --local install lca
eval "$(/usr/local/bin/luarocks --lua-version=5.5 --local path --bin)"
```

For a checkout, select it with (for example)
`make local LUAROCKS=/usr/local/bin/luarocks`.

### From a checkout

Install the prerequisites above and Python 3 for the build and test scripts.
From the repository root, run:

```bash
make local
eval "$(luarocks --lua-version=5.5 --local path --bin)"
# On macOS, use this instead of plain make local:
# make local OPENSSL_DIR="$(brew --prefix openssl@3)"
```

`make local` first reports the selected Lua executable, version, header directory,
and LuaRocks executable/version if the toolchain is incomplete. It then uses
`luarocks` from your PATH; `make test` uses `lua5.5`.
Lua-only edits reuse native modules when their cached sources, rockspec, build
configuration, and binaries are unchanged. The first install rebuilds them;
delete `.lca/native-build.json` to force a rebuild after system compiler/header
updates. Rebuilds unlink checkout libraries first so a running LCA process keeps
its old mappings rather than having loaded libraries overwritten in place.
This protection applies to `make local`, not direct `luarocks make` invocations.
Use LuaRocks 3.13 or newer for Lua 5.5: older versions can reject valid 5.5
headers with "Lua header mismatches configured version". Pointing `LUA_INCDIR`
at those same headers will not fix an outdated LuaRocks.

Override `LUAROCKS`, `LUA`, or `LUA_INCDIR` on the make command line, or save
machine-specific settings in the ignored `config.local.mk`, for example:

```make
LUAROCKS = /path/to/luarocks-3.13/bin/luarocks
LUA = /path/to/lua5.5
LUA_INCDIR = /path/to/include/lua5.5
```

Command-line overrides take precedence over this file. Build once before
running Lua entry points directly from the checkout. `make test` loads the local
rock tree automatically. For manual commands such as `lua5.5 bin/agent.lua`, run
`make env` and evaluate the command it prints first; otherwise dependencies such
as `luv` are not on Lua's module path.

## Start working

The default provider is Codex/OpenAI, using OAuth:

```bash
lca login
lca
```

On a headless machine, open the printed login URL in a browser on another
device. If the local callback fails, wait for LCA's prompt and paste the final
redirect URL or code into the terminal running `lca login`.

Credentials are stored in `~/.lca-credentials.json`. Start in the project you want
to work on, then ask for an explanation, a change, or a focused investigation.

```bash
lca run "explain this project"
lca run "add the feature" --reasoning low
lca repl
```

For an extra check after edits, start an interactive session with
`lca --thorough` or run `lca run "Fix the parser" --thorough`.
The same model looks for a concrete way the change could fail your request.
It can run a focused check, repair a demonstrated defect and verify the fix.
This can add several model calls and extra wait time.

The check runs at most once per turn after a successful file-edit tool call,
within the existing tool budget. It skips read-only turns, shell-only changes,
turns already audited for research and turns near the tool limit. For active
goals it runs only on a proposed completion. The flag applies to this launch.
Pass it again when resuming if you want to keep using it.

For self-contained work, use `lca run "Fix the parser" --no-web-search`
or start an interactive session with `lca --no-web-search`. This omits
Codex hosted search from each request to reduce input cost. The setting
persists when you resume that session. Local tools, patch checks and MCP
remain available. Shell and MCP tools can still access the network.
Leave the flag off for tasks that may need hosted search.

### Editing and verification

When LCA stages patches to several files together, it checks them before
writing. If a write fails, it attempts to restore the files already changed
in that batch. A failing test is different: the edits stay in place so the
model can inspect the failure and fix it.

Ask for a fix in ordinary language. When the model knows a fast local check,
it can attach the command to the last patch and see the result with the edit.
No setup is needed. The model can also run tests separately. If the right
check is unclear, it can leave the command out.

For one-shot scripts, `--verify` takes precedence over a model-selected patch check.

```bash
lca run "Fix the parser" --verify 'python3 -B -m unittest -v tests.test_parser'
```

LCA runs this shell command in the workspace after each successful file-edit
batch and includes the result with the edit. Each check counts toward the
tool budget. Batches with a failed tool, a shell command or a job action
skip automatic verification. Read-only batches never trigger it. A cancelled
task or an exhausted budget can leave an edit unverified. The model can still
run other checks. For verbose Python unittest results, LCA summarizes routine
passing lines while retaining failures and the final summary.

Use this only with trusted code and a fast, safe command that can run multiple
times on intermediate changes. The model sees the command. Keep credentials
out of it. The option applies to this invocation only.

Interactive startup is fresh. Enter `/resume` to load the previous conversation.
The latest project session lives in `.lca-session.json`; replaced sessions are
archived under `.lca-sessions/`. Resuming keeps the launch model and credentials.

### Stay in control

| Control | Purpose |
| --- | --- |
| `/steer <correction>` | Redirect an active TUI turn before its next local batch |
| `/jobs`, `/job-output job_1`, `/job-stop job_1` | List local jobs, inspect output, or stop a command |
| `/goal <objective>` | Run a durable local goal across turns until verified (`status`, `pause`, `resume`, `stop`, `clear`, `--turns`, `--minutes`, `--tokens`, `--check`) |
| `/help`, `/status` | Commands and current session state |
| `/reasoning` | Reasoning settings |
| `/resume`, `/clear`, `/exit` | Manage the conversation |
| **Ctrl-T** | Inspect tools, then return to the live river |
| **Tab**, **↑/↓** in inspection | Select a tool and scroll its details |
| `/tools on`, `/tools off` | Show or hide the detailed tool board |
| `/river` | Inspect tools, failures, concurrency, and per-response token and cache usage |
| `/effect NAME` | Change the visual style |

Tool inspection retains bounded argument/result previews: all active tools and
18 completed tools, up to 8 KB of arguments and 16 KB of results per tool.
After each turn, the summary reports work time, context usage, changed files,
verification results, and prompt-cache share when available.

### Recovering from a failed goal check

With `/goal --check "make test" Fix the parser`, LCA runs the required
command after eligible edits. If the model claims completion despite a
nonzero exit from that automatic check, LCA gives it one opportunity to
review the failure within the goal budget. The model must still verify
the fix. A second failed completion claim pauses the goal. A blocked
response, cancellation or queued input takes priority over recovery.

### Redirecting a turn

In the interactive TUI, send `/steer` followed by a correction while LCA is
working. For example, `/steer Keep the public API unchanged. Fix the caller instead.`
Ordinary Enter still queues a separate follow-up.

LCA reads the correction before its next model step. If a model response is
already in flight, LCA lets it finish, discards its proposed local actions
and asks again with your correction. That response can still cost tokens.
The correction appears in the transcript when accepted.

A batch already dispatched, including attached verification, can finish.
Steering cannot undo changes, cancel hosted actions, or stop a running
command. Use Ctrl-C to interrupt. Existing tool restrictions and explicit
goal checks still apply. A correction never jumps ahead of queued work.
If it reaches the prompt without an active turn, LCA reports it as unapplied.

### Experimental source outlines

Start with `LCA_INDEX=1 lca` to give the model an optional `index` tool.
For example, ask it to index `lua/agent/tui_effects.lua` with the filter
`render` and read the relevant line ranges. Filters are case-insensitive
substrings. The tool returns about 6 KB at most and marks omitted matches.

Python outlines include imports, classes, methods, functions and simple
assignments. Lua outlines cover common named functions and methods.
Anonymous callbacks and unusual declarations can be missing. Use grep
for those. Files must be UTF-8 source up to 1 MiB. The standalone CLI uses
its embedded compiler for local Lua files. Python outlines require Python
3.9+. LuaRocks and custom workspace executors still use Python and `luac5.5`
for Lua. Neither parser runs the source.

For C files and headers, install the optional Tree-sitter wheels in the
workspace environment with the same Python interpreter used by LCA.

```bash
uv pip install --python python3 --only-binary :all: \
  --target "$HOME/.local/share/lca/index-c-v1" \
  tree-sitter==0.25.2 tree-sitter-c==0.24.1
```

C outlines include functions, prototypes, typedefs, named structs, unions,
enums and function-like macros. Large outlines switch to names and ranges
when that fits more symbols. Filter by name to recover signatures. Both
branches of conditional compilation can appear. The parser does not expand
macros or resolve includes. Check partial results against source.

### Run your tests directly

Use `/test make test` to run a command without a model request or adding its output
to model context. `/test` repeats that exact command in the current session and
project directory; LCA never guesses it from repository files. A fresh session
requires selecting the command again.

Ctrl-C cancels the process group. The terminal shows exit status and bounded
output tails; full output is in the displayed job logs, subject to job pruning.
The command waits for completion or cancellation, with no automatic timeout.

### Durable command jobs

The model uses three command tools.

- `run({command = "make test"})` waits up to five seconds, then returns a job ID
  if the command is still running. Set `yield_ms` to change the initial wait.
- `run({command = "make serve", yield_ms = 0})` starts immediately in the
  background. The same review and time limits apply to both forms.
- `wait({id = "job_1"})` returns status, exit code when available, and new output.
  For active jobs it reports elapsed time, output size and time since the last
  write, or indicates that no output has appeared.
  It waits up to 30 seconds by default. Use `yield_ms = 0` to check immediately.
  With `tail` or `search`, inspection is immediate unless you specify `yield_ms`.
  For example, `wait({id = "job_1", tail = 10, yield_ms = 30000})` waits up to
  30 seconds and returns the last ten lines without advancing the output cursor.
  Cancelling a wait leaves the job running. To wait for the first completion,
  use `wait({ids = {"job_1", "job_2"}})` and remove completed IDs from later waits.
- `stop({id = "job_1"})` stops the process group.

By default, a local command still running after two minutes gets a one-time
review. LCA returns early from an active wait or notifies the model on its next
step, reporting output size and time since the last write. The process keeps
running while the model decides whether to wait, inspect output or stop it.
The review does not wake an idle session.

An explicit `timeout` in milliseconds sets a hard deadline instead of the review.
A one-hour safety ceiling applies to model-launched local commands, including
background commands and longer explicit timeouts. Set `LCA_JOB_MAX_MS` to a
positive integer in milliseconds to change that ceiling for new commands.
For example, `LCA_JOB_MAX_MS=7200000 lca` allows up to two hours. Automatic
verification and custom executors keep their synchronous timeouts.

The terminal shows up to three command rows above the input. Long foreground
commands appear on the first progress update and keep their row if they move
into the background. Each row shows the command, status, elapsed time and,
where space allows, output size and the hard deadline.
During a blocking wait the footer identifies the job or shows how many jobs
are being watched for the first completion. Ctrl-C cancels the turn and leaves
those background jobs running. On single commands and waits, six seconds of
unchanged output samples can show a quiet interval where space permits.
Silent commands may still be working. A count beside the input shows requests
queued for a later turn. Queuing a request does not interrupt the current one.
Press Ctrl-T to inspect recent output, Tab to switch tools and Ctrl-T to close.
Use `/jobs` for the list, `/job-output job_1` to print recent output or
`/job-stop job_1` to stop a command.

Each session tracks its own read position. Repeat `wait` to drain additional
output, including after exit. Each response reads up to 20,000 bytes per stream.
Use `tail` or literal `search` on one job without moving the read position.
Inspection is immediate unless you supply `yield_ms`. The next model step reports completed tracked jobs once.
A successful inspection can report a failed command. Check its status and exit code.

Local commands that can yield start under the job supervisor. Foreground
completion removes the temporary job record. Background metadata and logs live
under `.lca/jobs` in the caller's project, even when `cwd` selects another directory.
`run` combines stdout and stderr in the stdout log. Existing jobs with separate
streams remain readable. Automatic verification still waits for an exit status.

New jobs also get a persistent silly name, such as `pending-a-vibe-1` or
`approved-ish-2`. Names rotate through curated phrases; the store's job sequence
provides the unique suffix. Use either the name or the original `job_1` ID in
job tools' `id` field and slash commands (for example, `/job pending-a-vibe-1`).
Names are saved, not regenerated on reload. Existing unnamed jobs keep working
by ID, and job directories continue to use the original IDs. Names are scoped
to the project job store, not globally unique.

Job-store updates use OS-managed locks, released automatically if a writer dies.
Stopping during startup either prevents the command from launching or targets its
published process group. Stop and timeout escalation also kill descendants that
ignore `TERM`, even if the shell exits first. Signal exits include the signal
number and a nonzero exit code (`128 + signal`).

If a supervisor disappears, a wait returns control instead of polling indefinitely.
A surviving command stays running and stoppable, with `supervisor_lost: true`.
If both supervisor and command have disappeared, the job is marked `lost`; its exit
code is unknown, not assumed successful. Startup jobs are excluded from pruning.
On Linux, process-group checks include surviving descendants and recorded boot/
process start identifiers. Stop refuses a mismatched identity or a live legacy
job without identity metadata. These checks reduce stale-PID risk; they are not
an atomic process-tree ownership boundary such as a cgroup.

## Providers and models

**Codex/OpenAI and Bedrock both default to GPT-6.3 Astra.**
Both use native function calling.

### Codex/OpenAI

Use `--model gpt-5.6-sol` (also Terra or Luna) for a comparison. Astra supports
reasoning `low`, `medium`, `high`, `xhigh`, and `max`; legacy `none`/`minimal`
settings map to `low`.

For GPT-6.3 Astra, regular Codex requests keep the opening paragraph in
`instructions` and send the remaining guidance as the first developer message
to improve prompt cache reuse. This happens during serialization, so saved
history and compaction summaries retain their existing format.

LCA uses WebSockets by default and falls back to HTTPS/SSE. To force HTTPS/SSE:

```bash
LCA_CODEX_WEBSOCKET=0 lca
```

### Amazon Bedrock

Bedrock is an alternative provider through its OpenAI-compatible Responses endpoint.
A minimal credentials profile can use your AWS environment or CLI credential chain:

```json
{
  "provider": "bedrock",
  "providers": {
    "bedrock": {
      "region": "us-east-1"
    }
  }
}
```

Save it as `~/.lca-bedrock-credentials.json` and select it with `--credentials`.
Plain `lca` prefers valid Codex/OpenAI credentials; when those are absent, it
selects a configured Bedrock profile automatically. If no LCA profile exists,
startup also detects `AWS_BEARER_TOKEN_BEDROCK`, AWS environment credentials,
or a usable AWS CLI credential chain and creates the minimal Bedrock profile.

To run Amazon Ergo through the Bedrock Runtime Responses API, set the profile's
`region` to `us-west-2` and select the global inference profile:

```bash
lca run "Explain this project" --credentials ~/.lca-bedrock-credentials.json --model global.amazon.ergo-1.0 --reasoning medium
```

The same flags work in the interactive UI. [AWS Ergo coding tools guide](https://docs.aws.amazon.com/bedrock/latest/userguide/model-card-amazon-ergo-1-0-coding-tools.html)

The Bedrock profile also accepts `apiKey`, or `accessKeyId`, `secretAccessKey`,
and optional `sessionToken`/`expiresAt`. Keep credential files private. Refreshed
CLI credentials are saved back to the profile. The AWS CLI is only needed when
using its credential chain.

The optional transport `model` defaults to `global.openai.gpt-6.3-astra`;
explicit request models take precedence. Short GPT names map to global OpenAI
inference profiles. Bedrock uses HTTPS/SSE and local native tools; OpenAI's
hosted web search is not available on this path.

### Six-model coding comparison

Ergo ran on global Bedrock in us-west-2. The GPT models ran through local OpenAI OAuth with Standard tier requested. Token rates are USD per million for short-context requests, checked December 4, 2026. GPT costs are API-equivalent estimates for OAuth usage.

We excluded Claude and Gemini because we wanted to avoid risking an account ban by using consumer sign-in credentials with LCA. This benchmark did not evaluate either provider through its developer API.

| Model | Input | Cache read | 30-minute cache write | Output | Coding passes | Time | Est. cost |
|---|---:|---:|---:|---:|---:|---:|---:|
| [Amazon Ergo 1.0](https://docs.aws.amazon.com/bedrock/latest/userguide/model-card-amazon-ergo-1-0.html) | $1.00 | $0.03 | $1.25 | $3.00 | 2/2 | 52 s | $0.049 |
| [GPT-6.2 Astra](https://developers.openai.com/api/docs/models/gpt-6.2-astra) | $8.00 | $0.40 | $10.00 | $40.00 | 2/2 | 70 s | $0.280 |
| [GPT-6.2 Sol](https://developers.openai.com/api/docs/models/gpt-6.2-sol) | $2.00 | $0.10 | $2.50 | $10.00 | 2/2 | 47 s | $0.090 |
| [GPT-6.1 Terra](https://developers.openai.com/api/docs/models/gpt-6.1-terra) | $1.00 | $0.05 | $1.25 | $5.00 | 2/2 | 35 s | $0.020 |
| [GPT-6 Luna](https://developers.openai.com/api/docs/models/gpt-6-luna) | $0.10 | $0.01 | $0.125 | $0.50 | 1/2 | 31 s | $0.003 |
| [GPT-6 Astra](https://developers.openai.com/api/docs/models/gpt-6-astra) | $10.00 | $1.00 | $12.50 | $50.00 | 2/2 | 55 s | $0.285 |

Each model ran two Python tasks once, adding a discount cap and editing one of three similar pipelines. Time and estimated cost cover both attempts, including failures. All models used low reasoning. [Per-task grades, token usage and timings](research/decisions/2026-12-04-six-model-coding.md).

## The terminal experience

The divider after a turn with tool activity rotates through river styles.
Run `lca --tui-effect kaomoji` or `LCA_RIVER_STYLE=kaomoji lca` for moving neon faces
and table flips from startup. Switch live with `/effect kaomoji`.
Preview the styles with `lua5.5 scripts/river-gallery.lua 80 --expressive --color`.

Pin a launch effect with `--tui-effect NAME` or `LCA_TUI_EFFECT`. Use `/effect NAME`
to change it live, `/effect manual` to stop rotation, and `/effect auto` to restore
occasional changes at safe turn boundaries.

Styles include **duet**, a two-voice model/tool counterpoint; **squall**, slate-blue
rain and small lightning flashes; and **nightfall**, a quiet braille sky. Effects
stay in the activity area rather than erasing the conversation. The status bar
shows delivered animation FPS, including stalls and excluding repaint-only draws.

## Development and diagnostics

```bash
make local   # build and install this checkout into local LuaRocks
make test    # run the test suites
make check   # local install followed by tests
make rock    # pack the rock
```

On Linux, also run `python3 tests/test_tui_pty.py` with the LuaRocks environment
loaded for real-terminal polling, backpressure, transcript writes, and clean exit.
After terminal polling changes, restart LCA in a fresh terminal.

To investigate the latest run from a checkout, start with
`python3 scripts/inspect-trace.py --failures`. For a failed job, check its
exit status as well as the result of the tool that inspected it.

Raw logs persist under `$XDG_STATE_HOME/lca/logs` (default `~/.local/state/lca/logs`).
Each readable `lca-*.log` has an append-only `.log.jsonl` with run/turn/call IDs,
model exchanges, tool results and transport chunks. Action boundaries are synced
to disk; token chunks do not force individual syncs. `--transcript`/`LCA_LOG`
override the path, and `/tmp/lca.log` remains a best-effort latest-log symlink.
Authentication headers are excluded, but conversation and file contents remain
private local evidence, not automatically redacted data. No model receives extra
context or runs automatically. Use `scripts/inspect-trace.py` for bounded debugging
and `scripts/export-routing-data.py` for offline weak-label datasets; see
[trace storage and dataset contracts](docs/trace-datasets.md).

The terminal runtime is in `lua/agent/ui/`; agent-facing layout and interaction are
in `lua/agent/tui.lua`. See `docs/architecture.md` for the module layout. The eval
CLI also defaults to Astra; pass `--model gpt-5.6-sol` for historical Sol runs.

The native binding uses OpenSSL's one-shot APIs:
<https://docs.openssl.org/3.0/man3/EVP_DigestInit/> and
<https://docs.openssl.org/3.0/man3/EVP_MAC/>.

## License and credits

BSD 2-Clause, with MIT-licensed terminal UI modules. See `LICENSE`.

Salvatore Sanfilippo's [Alternatives for the EDIT tool of LLM agents](https://antirez.com/news/166)
inspired LCA's experiments with source editing.

Production uses the JSON function `apply_patch`. Each operation takes a `type`
and a `path`.

- `create_file` takes complete literal text in `content`. Preserve indentation
  and leading plus signs. A missing final newline is added to nonempty files.
  Existing targets are protected. Older callers can still send plus-prefixed
  lines in `diff`. Supply only one of these fields.
- `update_file` takes V4A contextual hunks in `diff`. Combine changes to one
  file into one operation. All hunks and syntax checks finish before writing.
- `delete_file` needs only the operation type and path.

Read and grep show numbered source lines. Omit the line numbers from patches.
Include enough unchanged source around each edit to distinguish repeated text.

The Lua parser is ported from OpenAI Agents SDK 0.22.3 under the MIT license; see
[PATCH_PARSER.md](PATCH_PARSER.md) for provenance and equivalence tests.
