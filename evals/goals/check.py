"""Offline local goal contract. No credentials or model calls."""
import json
import os
from pathlib import Path
import subprocess
import tempfile

root = Path(__file__).resolve().parents[2]


def grade(work, second=False):
    expected = {"value": b"fixed\n"}
    if second:
        expected["second"] = b"fixed\n"
    return {p.name: p.read_bytes() for p in work.iterdir()} == expected


for task in ("single", "staged", "partial", "unrelated"):
    for mode in (("goal",) if task in ("partial", "unrelated") else ("manual", "goal")):
        with tempfile.TemporaryDirectory() as tmp:
            work = Path(tmp) / "workspace"
            work.mkdir()
            for value in ("fixed", "broken"):
                (work / "value").write_text(value + "\n")
                assert grade(work) == (value == "fixed")
            result = subprocess.check_output(
                ["lua5.5", root / "evals/goals/check.lua", root, mode, task],
                cwd=work, text=True, timeout=30,
                env=dict(os.environ, XDG_STATE_HOME=tmp))
            metrics = json.loads(result)
            print(task, mode, metrics, flush=True)
            assert grade(work, task == "partial")
            extra = int(task != "single")
            assert metrics == dict(turns=1+extra, nudges=extra if mode == "manual" else 0,
                                   tools=2+extra+int(task == "partial"), responses=2+2*extra)
