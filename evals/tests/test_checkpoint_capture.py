"""Exercise the real eval driver and compaction with a local fake provider."""
import json
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "evals"))
import analyze_output
import run


DRIVER = r'''
package.path = "./lua/?.lua;./lua/?/init.lua;" .. package.path
require("luarocks.loader")
local fixture = dofile("tests/native_fixture.lua")
local codex = require("agent.providers.codex")
local out, missing = arg[1], arg[2] == "missing"
require("agent.providers").load = function()
    return {complete = function(request)
        local summary = request.system_prompt:find("context summarization assistant", 1, true)
        if request.on_request_body then request.on_request_body(codex._request_body(request)) end
        local usage = {prompt_tokens = 100, cached_tokens = 10, output_tokens = 3}
        if summary then
            usage = {prompt_tokens = 700, cached_tokens = 200, output_tokens = 20}
            if missing then usage = nil end
        end
        return fixture.response({text = summary and "Shortened history" or "Done", _usage = usage})
    end}
end
arg = {"--root", ".", "--prompt-file", out.."/task", "--credentials", out.."/unused",
       "--output", out.."/trajectory.json", "--transcript", out.."/transcript.log",
       "--model", "gpt-6.3-astra", "--context-mode", "normal",
       "--seed-context-file", "evals/scenarios/context_boundary_edit/seed-context.json",
       "--context-compaction-threshold", "1", "--compaction-keep-recent-tokens", "1"}
dofile("evals/driver.lua")
'''


class CheckpointCaptureTests(unittest.TestCase):
    def capture(self, missing=False):
        temporary = tempfile.TemporaryDirectory()
        self.addCleanup(temporary.cleanup)
        cell = Path(temporary.name)
        (cell / "task").write_text("Finish the task.")
        process = subprocess.run(["lua5.5", "-", str(cell), "missing" if missing else "known"],
                                 cwd=ROOT, text=True, input=DRIVER, capture_output=True, timeout=20)
        self.assertEqual(process.returncode, 0, process.stderr)
        return cell

    def test_summary_counted_once_outside_task_responses(self):
        cell = self.capture()
        path = cell / "trajectory.json"
        trajectory = json.loads(path.read_text())
        self.assertEqual(trajectory["context_compaction_count"], 1)
        self.assertEqual(trajectory["context_pilot"]["responses"], 1)
        self.assertEqual(len(trajectory["checkpoint_usage"]), 1)
        request = json.loads((cell / "checkpoint-0001-provider-request.json").read_text())
        self.assertIn("context summarization assistant", request["instructions"])
        response = json.loads((cell / "checkpoint-0001-response.json").read_text())
        self.assertEqual(response["_usage"], trajectory["checkpoint_usage"][0])
        metrics = run.trajectory_metrics(path)
        self.assertEqual(metrics["llm_calls"], 2)
        self.assertEqual(metrics["prompt_tokens"], 800)
        self.assertEqual(metrics["cached_tokens"], 210)
        self.assertEqual(metrics["output_tokens"], 23)
        report = analyze_output.analyze(cell)
        self.assertEqual(report["output_tokens"], 23)
        self.assertEqual(report["by_purpose"]["checkpoint"], 20)
        self.assertEqual(len(report["calls"]), 1)

    def test_missing_summary_usage_is_explicit(self):
        cell = self.capture(missing=True)
        trajectory = json.loads((cell / "trajectory.json").read_text())
        self.assertEqual(trajectory["checkpoint_usage"], [{"usage_unavailable": True}])
        metrics = run.trajectory_metrics(cell / "trajectory.json", model="gpt-6-astra")
        self.assertEqual(metrics["llm_calls"], 2)
        self.assertEqual(metrics["missing_checkpoint_usage"], 1)
        self.assertNotIn("estimated_total_api_cost_usd", metrics)
        with self.assertRaises(ValueError):
            analyze_output.analyze(cell)
