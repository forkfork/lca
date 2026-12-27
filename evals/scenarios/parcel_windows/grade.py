"""Grade delivery windows independently of the assistant's final answer."""
import json
from pathlib import Path
import subprocess
import sys
import tempfile


HERE = Path(__file__).resolve().parent
FIXTURE = HERE / "fixture"
SOURCE = "slots.py"
TEST = "test_arrivals.py"


def job_metadata(name, path):
    if path.is_symlink() or path.stat().st_mode & 0o111:
        return False
    if name == ".lca/jobs/.state.lock":
        return path.stat().st_size == 0
    if name != ".lca/jobs/index.json":
        return False
    try:
        data = json.loads(path.read_bytes())
    except ValueError:
        return False
    return (isinstance(data, dict) and set(data) == {"jobs", "next_id"}
            and data["jobs"] == {} and type(data["next_id"]) is int
            and data["next_id"] >= 1)


def files(root):
    result = {}
    for path in root.rglob("*"):
        name = path.relative_to(root).as_posix()
        if path.is_symlink():
            result[name] = ("link", str(path.readlink()))
        elif path.is_file() and not job_metadata(name, path):
            result[name] = (path.read_bytes(), path.stat().st_mode & 0o111)
    return result


def execute(workspace, original=False, hidden=False):
    with tempfile.TemporaryDirectory() as tmp:
        for name in ["intake.py", SOURCE, TEST]:
            path = (FIXTURE if original and name == SOURCE else workspace) / name
            if not path.is_file() or path.is_symlink():
                return None
            (Path(tmp) / name).write_bytes(path.read_bytes())
        args = (["-c", (HERE / "hidden.py").read_text()] if hidden
                else ["-m", "unittest", "discover", "-v"])
        try:
            return subprocess.run([sys.executable, "-B", *args], cwd=tmp,
                                  capture_output=True, timeout=10).returncode
        except subprocess.TimeoutExpired:
            return None


def grade(workspace):
    before, after = files(FIXTURE), files(workspace)
    changed = {key for key in before.keys() | after.keys()
               if before.get(key) != after.get(key)}
    gates = dict(scope=changed == {SOURCE, TEST},
                 hidden=execute(workspace, hidden=True) == 0,
                 regression=execute(workspace) == 0,
                 detects_original=execute(workspace, original=True) not in (None, 0))
    return dict(hard_gates=gates, passed=all(gates.values()), score=int(all(gates.values())))


if __name__ == "__main__":
    print(json.dumps(grade(Path(sys.argv[1]))))
