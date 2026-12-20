"""Scoring, history, and standalone dashboard regressions."""
import json
import re
import tempfile
import unittest
from datetime import date
from pathlib import Path
from unittest.mock import patch

import board_audit as audit
import board_dashboard as dashboard


class DashboardTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.history = Path(tmp.name) / "history.json"
        self.board = audit.Board("j713", "T8132", "m4", {}, {}, "MacBook Air M4", "M4")
        self.boards = {"j713": self.board}
        self.commits = {"linux": "a" * 40, "aura": "b" * 40}
        self.board.add("DT", ("arch/arm64/example.dtsi", 10), "DT issue")
        self.board.add("Kernel", ("drivers/apple.c", 12), "Board ID gate")
        self.board.add("Kernel", ("drivers/apple.c", 13), "Board ID gate")
        self.board.add("Verify", ("drivers/apple.c", 14), "Unscored")

    def snapshot(self, day=20):
        return dashboard.snapshot(self.boards, self.commits.copy(), date(2026, 12, day))

    def test_baseline_and_checked_in_history(self):
        history = json.loads((audit.ROOT / "wall_of_shame_history.json").read_text())
        first = history[0]
        self.assertEqual((first["date"], first["boards_audited"], first["boards_clean"],
                          first["total_targets"], first["non_dt_targets"], first["dt_targets"]),
                         ("2026-12-20", 66, 27, 156, 135, 21))
        for row in history:
            self.assertEqual(sum(row["by_subsystem"].values()), row["total_targets"])
            self.assertEqual(row["non_dt_targets"] + row["dt_targets"], row["total_targets"])
        report = (audit.ROOT / "WALL_OF_SHAME.md").read_text()
        latest = history[-1]
        self.assertEqual(report.count("- [ ] **"), latest["total_targets"])
        self.assertEqual(len(re.findall(r"^### \w+$", report, re.M)), latest["boards_audited"])
        for kind, count in latest["by_subsystem"].items():
            self.assertEqual(report.count(f"- [ ] **{kind}**"), count)

    def test_append_only_and_deltas(self):
        baseline = self.snapshot()
        history, changed = dashboard.history_with(self.history, baseline)
        self.assertTrue(changed)
        dashboard.save_history(self.history, history)
        self.commits["linux"] = "c" * 40
        self.assertEqual(dashboard.history_with(self.history, self.snapshot(21)), ([baseline], False))
        self.board.items.pop(("DT", "arch/arm64/example.dtsi", "DT issue"))
        history, changed = dashboard.history_with(self.history, self.snapshot(21))
        self.assertEqual(history[0], baseline)
        self.assertEqual(dashboard.delta(history, changed), "-1 vs baseline · -1 vs previous run")
        dashboard.save_history(self.history, history)
        self.assertEqual(dashboard.delta(*dashboard.history_with(self.history, self.snapshot(22))),
                         "-1 vs baseline · 0 vs previous run")
        with self.assertRaises(ValueError):
            dashboard.history_with(self.history, baseline)
        self.board.items.clear()
        history, changed = dashboard.history_with(self.history, self.snapshot(21))
        self.assertEqual(dashboard.delta(history, changed), "-2 vs baseline · -1 vs previous run")
        html = dashboard.render(self.boards, history[-1], history, changed, "c" * 40)
        self.assertIn("100% burned down", html)
        self.assertIn("Fixed So Far</span><b>2", html)
        self.assertEqual(dashboard.trend(history).count("<circle "), 9)

    def test_source_coverage_changes(self):
        baseline = self.snapshot()
        dashboard.save_history(self.history, [baseline])
        self.commits["mesa"] = "c" * 40
        self.assertFalse(dashboard.history_with(self.history, self.snapshot())[1])
        dashboard.save_history(self.history, [self.snapshot()])
        with self.assertRaisesRegex(ValueError, "previously audited"):
            dashboard.history_with(self.history, baseline)

    def test_same_total_different_scope(self):
        dashboard.save_history(self.history, [self.snapshot()])
        self.board.items.clear()
        self.board.add("DT", ("tree.dts", 1), "Policy")
        self.board.add("Disabled", ("tree.dts", 2), "Speaker")
        rows, changed = dashboard.history_with(self.history, self.snapshot())
        self.assertTrue(changed)
        self.assertEqual((rows[-1]["non_dt_targets"], rows[-1]["dt_targets"]), (0, 2))

    def test_regression_and_escape(self):
        first = self.snapshot()
        self.board.add("Aura", ("src/boot.c", 7), "Check `<script>`")
        now = self.snapshot()
        page = dashboard.render(self.boards, now, [first, now], True, "c" * 40)
        self.assertIn("+1 vs baseline · +1 vs previous run", page)
        self.assertIn("Fixed So Far</span><b>0", page)
        self.assertIn('data-n="3" data-outside="2"', page)
        self.assertIn('id="outside"', page)
        self.assertIn("<code>&lt;script&gt;</code>", page)
        self.assertIn('class="finding dt"', page)
        self.assertIn('class="finding outside"', page)
        self.assertEqual(page.count("#L"), 4)
        self.assertNotIn("#L14", page)

    def test_mesa_userspace(self):
        self.commits["mesa"] = "c" * 40
        repo = self.history.parent
        audit.git(repo, "init", "-q", "-b", "main")
        source = repo / "src/aurora/chip.cpp"
        source.parent.mkdir(parents=True)
        source.write_text('if (is_model("apple,j713")) return;')
        audit.git(repo, "add", "src")
        tree = audit.git(repo, "write-tree").decode().strip()
        audit.scan_code(repo, tree, "Mesa", self.boards)
        now = self.snapshot()
        self.assertEqual(now["by_subsystem"]["Mesa"], 1)
        self.assertEqual(now["non_dt_targets"], 2)
        for output in (audit.render(self.boards, **self.commits),
                       dashboard.render(self.boards, now, [now], True, "d" * 40)):
            self.assertIn("/mesa/blob/" + "c" * 40 + "/src/aurora/chip.cpp#L1", output)

    def test_cli_check_is_read_only(self):
        def fake_dts(repo, rev, boards):
            self.board.files.add("tree.dts")

        report = self.history.with_name("WALL_OF_SHAME.md")
        dashboard_file = self.history.with_name("index.html")
        args = ["board_audit.py", "--output", str(report), "--dashboard", str(dashboard_file),
                "--history", str(self.history), "--aura-ref", "HEAD"]
        with patch.object(audit, "git", return_value=b"a" * 40), patch.object(audit, "inventory", return_value=self.boards), \
             patch.object(audit, "inspect_dts", fake_dts), patch.object(audit, "scan_code"), \
             patch.object(audit, "compare"), patch("sys.argv", args):
            audit.main()
            self.assertIn("0% burned down", dashboard_file.read_text())
            before = self.history.read_bytes()
            args.append("--check")
            audit.main()
            self.history.unlink()
            with self.assertRaisesRegex(SystemExit, "needs regeneration"):
                audit.main()
            self.assertFalse(self.history.exists())
            self.assertEqual(len(json.loads(before)), 1)
