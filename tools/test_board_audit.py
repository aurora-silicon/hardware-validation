"""Regression tests for the board audit. No external source checkout required."""
import re
import unittest
from pathlib import Path

import board_audit as audit


class BoardAuditTest(unittest.TestCase):
    def setUp(self):
        self.boards = {key: audit.Board(key, "T8132", "m4", {}, {})
                       for key in ("j713", "j715", "j873g", "k114c", "k116s")}
        self.air = self.boards["j713"]

    def test_literals_tables_and_line_numbers(self):
        audit.source_sites("Kernel", "drivers/usb/driver.c", '''
/* of_machine_is_compatible("apple,j715")
 * "apple,j715" */
if (of_machine_is_compatible("apple,j713"))
    return of_machine_is_compatible(
        "apple,j713");
const char *ids[] = {"apple,k114c", "apple,k116s"};
.name = "J715",
.compatible = "apple,j715-macaudio",
''', self.boards)
        self.assertEqual(self.air.score(), 1)
        self.assertEqual(list(self.air.items.values()), [{4, 6}])
        self.assertEqual(self.boards["j715"].score(), 0)
        for key in ("k114c", "k116s"):
            self.assertEqual(self.boards[key].score("Kernel"), 1)

    def test_adt_and_numeric_gates(self):
        audit.source_sites("Aura", "src/display.c", '''
if (adt_is_compatible(adt, 0, "J713AP")) return 1;
if (chip_id == T8152 && board_id == 0x24) return 0;
''', self.boards)
        self.assertEqual(self.air.score("Aura"), 1)
        self.assertEqual(self.boards["j873g"].score("Aura"), 1)

    def test_rust_test_module_does_not_hide_production(self):
        audit.source_sites("Kernel", "drivers/soc/apple/profile.rs", '''
mod tests {
    fn probe() { has(b"apple,j715") }
}
machine_has(b"apple,j713")
''', self.boards)
        self.assertEqual(self.air.score(), 1)
        self.assertEqual(self.boards["j715"].score(), 0)

    def test_hardware_and_placeholders(self):
        tree = '''
/ { /* t8132-j713.dts:10 */
    isp: isp@1 { /* t8132.dtsi:1 */
        status = "disabled"; /* t8132-j713.dts:12 */
    };
    framebuffer0: framebuffer@0 { /* t8132.dtsi:2 */
        compatible = "simple-framebuffer"; /* t8132.dtsi:3 */
        reg = <0x00 0x00 0x00 0x00>; /* t8132.dtsi:4 */
    };
    dcp: dcp@2 { /* t8132.dtsi:5 */
        apple,retention-workaround = <0x01>; /* t8132.dtsi:6 */
        apple,tool-resolution = <0x64>; /* t8132-j713.dts:33 */
    };
};
'''
        audit.inspect_tree(self.air, audit.annotated(tree))
        self.assertFalse(self.air.items)
        self.air.facts["camera"] = "12MP"
        self.air.states["camera"] = "➖"
        audit.inspect_tree(self.air, audit.annotated(tree))
        self.assertFalse(self.air.items)
        self.air.states["camera"] = "✅"
        audit.inspect_tree(self.air, audit.annotated(tree.replace("0x00", "0x10")))
        self.assertEqual(self.air.score("DT"), 1)
        self.assertEqual(self.air.score("Disabled"), 0)
        self.assertTrue(any(k == "Verify" for k, _, _ in self.air.items))

    def test_reference_and_copy(self):
        for b in (self.air, self.boards["j715"]):
            path = f"{audit.DT}/t8132-{b.id}.dts"
            b.files.add(path)
            b.nodes["gpu"] = audit.Node("gpu", (path, 7), {"reg": "<0x10>"})
        self.air.nodes["smc"] = audit.Node("smc", ("t8132.dtsi", 1))
        audit.compare(self.boards)
        self.assertEqual(self.boards["j715"].reference, "j713")
        self.assertEqual(self.boards["j715"].score(), 1)
        self.assertEqual(self.air.score(), 1)
        report = audit.render(self.boards, "a" * 40, "b" * 40)
        self.assertIn("No matching `smc` label", report)
        self.assertIn("linux:arch/arm64/boot/dts/apple/t8132-j715.dts:7", report)

    def test_checked_in_scoreboard_matches_checklists(self):
        report = (Path(audit.ROOT) / "WALL_OF_SHAME.md").read_text()
        sections = re.split(r"^### (\w+)$", report, flags=re.M)
        checklists = dict(zip(sections[1::2], sections[2::2]))
        kinds = audit.KINDS if " | Mesa |" in sections[0] else audit.KINDS[:-1]
        columns = r" (\d+) \|" * (1 + len(kinds))
        rows = re.findall(r"^\| \[(\w+)\].*?\|" + columns + "$", sections[0], re.M)
        self.assertTrue(rows)
        self.assertEqual([row[0] for row in rows], list(checklists))
        self.assertEqual(rows, sorted(rows, key=lambda row: (-int(row[1]), row[0])))
        for key, total, *counts in rows:
            with self.subTest(board=key):
                self.assertEqual(sum(map(int, counts)), int(total))
                for kind, expected in zip(audit.KINDS, counts):
                    self.assertEqual(checklists[key].count(f"- [ ] **{kind}**"), int(expected))
