"""Fresh-process pilot tests using a real compiler, no model or network."""
import json
import os
from pathlib import Path
import subprocess
import tempfile

ROOT = Path(__file__).resolve().parents[2]
PILOT = ROOT / "evals/memory"


def invoke(repo, state, session, action="probe", question="Fix transform and add a test",
           command="gcc -ffunction-sections sample.c regression.c -Wl,--gc-sections -o check && ./check",
           expected=False):
    p = subprocess.run(["lua5.5", PILOT / "exercise.lua", ROOT, action, session, question,
                        command, state / "broken", state / "fixed"], cwd=repo,
                       env=dict(os.environ, XDG_STATE_HOME=str(state)), text=True,
                       capture_output=True, timeout=30)
    assert not p.returncode, p.stderr
    result = json.loads(p.stdout)
    assert all(bool(s) == expected for s in result["prompts"]), result
    if expected:
        assert all("setup" in s and "missing_helper" in s for s in result["prompts"])
    if action != "probe":
        first, edit, last = result["events"]
        assert first[0] == "run" and "undefined reference" in first[2], result
        assert edit[0] == "apply_patch" and last[:2] == ["run", "exit 0"], result
    return result


def main():
    with tempfile.TemporaryDirectory() as tmp:
        state = Path(tmp)
        source = """extern int missing_helper(void);
int setup(void) { return missing_helper(); }
int transform(int n) { return n + 1; }
"""
        for repo in [state / "other", state / "repo"]:
            subprocess.run(["git", "init", "-q", str(repo)], check=True)
            (repo / "sample.c").write_text(source)
            (repo / "sample.h").write_text("int transform(int n);\n")
        (state / "broken").write_text("int setup(void);\nint main(void) { return setup(); }\n")
        (state / "fixed").write_text("int transform(int);\nint main(void) { return transform(0) != 1; }\n")
        invoke(repo, state, "first", "learn")
        invoke(repo, state, "first", "attached")
        invoke(repo, state, "second")
        invoke(repo, state, "second", "attached")
        invoke(repo, state, "third", expected=True)
        invoke(repo, state, "third", question="Explain transform")
        invoke(repo, state, "third", question="Fix another_function")
        invoke(state / "other", state, "third")
        store, = (state / "lca/link-memory").glob("*.json")
        assert store.stat().st_mode & 0o777 == 0o600
        data = store.read_text()
        assert "gcc " not in data and "return " not in data and "undefined reference" not in data
        assert len(json.loads(data)) == 1
        for file in ("sample.c", "sample.h"):
            path = repo / file
            original = path.read_text()
            path.write_text(original + "/* drift */\n")
            invoke(repo, state, "third")
            path.write_text(original)
        invoke(repo, state, "third", expected=True)
        records = json.loads(data)
        records[0]["time"] = 1
        store.write_text(json.dumps(records))
        invoke(repo, state, "third")
        store.write_text(data)
        instructions = repo / "AGENTS.md"
        instructions.write_text("Check with gcc -O2 sample.c regression.c -o other")
        invoke(repo, state, "third")
        instructions.write_text("Check with gcc -ffunction-sections sample.c regression.c -Wl,--gc-sections -o other")
        invoke(repo, state, "third", expected=True)
        invoke(repo, state, "third", question="Can you review transform and its tests?")
        invoke(repo, state, "third", question="Fix a typo in the README")
        store.write_text("{")
        invoke(repo, state, "third")
        print("PASS fresh sessions, attached checks, deduplication, scope, drift, privacy and bad store")


if __name__ == "__main__":
    main()
