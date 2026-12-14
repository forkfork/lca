"""Eval-only, trusted fixtures. Run a fixed probe on separate copies of the same inputs.

This isolates relative file writes, not arbitrary code or network access. Only the
Python module varies. Neither the command nor the file paths come from the model.
"""
import concurrent.futures
import json
import subprocess
import sys
import tempfile
from pathlib import Path


def check(label, policy, probe, workload):
    with tempfile.TemporaryDirectory(prefix="lca-trial-") as folder:
        root = Path(folder)
        (root / "subject.py").write_text(policy)
        (root / "probe.py").write_text(probe)
        (root / "workload.csv").write_text(workload)
        with tempfile.TemporaryFile() as log:
            try:
                result = subprocess.run(
                    [sys.executable, "-I", "-B", "probe.py"], cwd=root,
                    stdin=subprocess.DEVNULL, stdout=log, stderr=subprocess.STDOUT,
                    env={"HOME": folder, "TMPDIR": folder}, timeout=5,
                )
                status = f"exit {result.returncode}"
            except subprocess.TimeoutExpired:
                status = "timeout"
            log.seek(0)
            data = log.read(1025)
        output = data[:1024].decode(errors="replace").strip()
        if len(data) > 1024:
            output += " [truncated]"
        return f"{label} ({status}) {output}"


def compare(snapshot):
    variants = snapshot["variants"]
    if len(variants) != 2:
        raise ValueError("two candidates required")
    policies = [snapshot["original"], *variants]
    with concurrent.futures.ThreadPoolExecutor(max_workers=3) as pool:
        results = [pool.submit(check, label, policy, snapshot["probe"], snapshot["workload"])
                   for label, policy in zip(("baseline", "A", "B"), policies, strict=True)]
        return "\n".join(job.result() for job in results)


if __name__ == "__main__":
    print(compare(json.loads(Path(sys.argv[1]).read_text())))
