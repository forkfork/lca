# External commands used by LCA

The standalone executable can open and close a local interactive session with
existing credentials and no executables on PATH. This does not mean all agent
features work with an empty PATH. The test in `tests/standalone.py` uses a
real PTY, fixture credentials and no configured MCP servers. It does not send
a model request. `tests/test_tui_pty.py` also exercises terminal resizing and
backpressure. Terminal detection, size and mode changes use luv directly in
`lua/agent/ui/backends/posix.lua`.

## Local runtime audit

The table covers commands selected by LCA, not arbitrary commands supplied by
a project or user. Shell pipelines also need `sh`. An injected tool executor
may run them in a different environment.

| When | Commands and behavior | Source |
| --- | --- | --- |
| Construct project context for a model request | Probe `git`; list files with `git ls-files` in a repository or `find` otherwise. Both pipelines use `sort`. An empty result can leave the project map unavailable. | `lua/agent/project_index.lua`, `lua/agent/system_prompt.lua` |
| List and search files | `ls`, `find` with `sort`, and `rg` if present, otherwise `grep`. Parallel batches use the same command builders. | `lua/agent/tools/ls.lua`, `lua/agent/tools/find.lua`, `lua/agent/tools/grep.lua`, `lua/agent/parallel.lua` |
| Write or create a file | `mkdir -p` to prepare parent directories. | `lua/agent/tools/write.lua`, `lua/agent/tools/apply_patch.lua` |
| Outline declarations | Standalone local Lua uses the embedded compiler. LuaRocks and custom executors use `python3` and `luac5.5` for Lua. Python and C outlines use `python3`; C also needs Tree-sitter wheels. | `lua/agent/tools/index.lua` |
| Check edits | Optional language checkers: a compatible Lua interpreter, `python3`, `node`, `ruby`, `bash`. The standalone CLI is not a general-purpose Lua interpreter. | `lua/agent/lint.lua` |
| Run commands, checks and jobs | `sh` plus the requested command. The generic shell helper uses `pkill` for best-effort child cleanup. Detached supervision reuses LCA itself. | `lua/agent/util/shell.lua`, `lua/agent/jobs.lua`, `lua/agent/job_supervisor.lua` |
| Sign in | `xdg-open` is best effort; the URL is printed for manual use. Bedrock credential discovery can invoke `aws`, or `isengardcli` when configured. | `lua/agent/auth.lua`, `lua/agent/login.lua`, `lua/agent/providers/bedrock.lua` |
| Start MCP servers | The executable configured for each stdio server. | `lua/agent/mcp.lua` |
| Export Codex request diagnostics | `mkdir` only in the disabled-by-default request dump path. | `lua/agent/providers/codex.lua` |

## Optional MicroVM integration

The standalone CLI delegates to `LCA_BACKGROUND_COMMAND`. The development
launcher uses `env` and `python3` for the host client. Local checkpoint setup
uses `git` and `mkdir`. Deployment and remote workloads have their own tool
requirements; see `microvm/README.md`.

`microvm/handoff.py` and `microvm/credentials.py` send `stty -echo` to the
**remote** shell to suppress echo during setup and credential transfer. They
do not run `stty` on the local terminal. Removing those commands without an
equivalent remote safeguard could expose sensitive input.

## Next candidates for removal

Start with parent directory creation and local directory listing: neither
needs a shell for local execution. Preserve the injected executor path and
parallel behavior. For project discovery, preserve Git ignore and tracked-file
semantics rather than silently replacing `git ls-files` with a directory walk.
Keep user commands, project-specific checkers and configured integrations
external.
