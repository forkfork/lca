"""Check local history selection and safe rendering."""
import json
import os
from pathlib import Path
import subprocess
import tempfile

CLI = Path(__file__).resolve().parents[2] / "scripts/lca-history"


def main():
    with tempfile.TemporaryDirectory() as tmp:
        home = Path(tmp)
        logs = home / "lca/logs"
        logs.mkdir(parents=True)
        repo = home / "repo"
        other = home / "other"
        for directory in (repo, other):
            (directory / ".git").mkdir(parents=True)
        (repo / "sub").mkdir()

        def search(*args):
            return subprocess.check_output([CLI, *args], text=True, cwd=repo / "sub",
                                           env=dict(os.environ, XDG_STATE_HOME=tmp))

        def event(kind, turn=1, **data):
            return json.dumps(dict(event=kind, trace_id="example", turn_id=turn,
                                   timestamp="2026-12-14T00:00:00Z", data=data)) + "\n"

        def run(turn, cmd, failed, text):
            return event("tool_result", turn, name="run", model_call_id="1:1",
                         args={"command": cmd}, result={"is_error": failed,
                         "summary": "exit 1" if failed else "exit 0", "content": text})

        artifact = logs / "sample.jsonl"
        artifact.write_text(
            event("turn_start", cwd=str(repo), messages=["private-prompt"]) +
            event("transport_chunk", text="private-response") +
            run(1, "make check", True, "missing Dependency API_KEY=example-secret") +
            event("automatic_verification", args={"command": "make check"},
                  result={"summary":"exit 0","is_error":False},model_call_id="1:2") +
            event("tool_result", name="apply_patch", args={"path":"module.lua","diff":"+fixed"},
                  result={"is_error":False},model_call_id="1:2") +
            run(1, "echo ok", False, "failure successful-private") +
            event("turn_end", status="returned") +
            event("turn_start", 2, cwd=str(other)) + run(2, "other-private",True,"missing") +
            event("turn_end", 2, status="returned") +
            event("turn_start", 3, cwd=str(repo)) + run(3, "unfinished",True,"missing") +
            '{"event":"tool_result"')
        output = search("--failed", "MISSING", "dependency")
        assert "make check" in output and "module.lua" in output and "[redacted]" in output
        key = output.splitlines()[1].split()[0]
        timeline = search("--show", key)
        assert timeline.index("+fixed") < timeline.index("check  exit 0")
        assert "No matching" in search("--failed", "echo")
        assert "No matching" in search("private-prompt")
        for hidden in ("private", "unfinished", "example-secret"):
            assert hidden not in output + timeline + search("--failed")
        print("PASS project boundaries, redaction, incomplete logs, structured failures, attached checks")


if __name__ == "__main__":
    main()
