#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-2.0-only
"""Host unit & dry-run tests for the FileVault-in-LUKS validation kit."""

import json
import os
import shutil
import stat
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

KIT_DIR = Path(__file__).resolve().parent
SCRIPT = KIT_DIR / "fv-luks-validate.sh"
HELPER = KIT_DIR / "fv_luks_report.py"

sys.path.insert(0, str(KIT_DIR))
import fv_luks_report as rep  # noqa: E402


class ValidationKitTest(unittest.TestCase):
    def setUp(self):
        self.tmp = Path(tempfile.mkdtemp(prefix="fv-kit-test-"))
        self.addCleanup(shutil.rmtree, self.tmp)

    def _make_mock_bin(self, overrides: dict) -> Path:
        bindir = self.tmp / "bin"
        bindir.mkdir(exist_ok=True)
        for name, body in overrides.items():
            p = bindir / name
            p.write_text("#!/usr/bin/env bash\n" + body + "\n", encoding="utf-8")
            p.chmod(0o755)
        return bindir

    def _run_harness(self, args, extra_env=None, want=0):
        env = dict(os.environ)
        if extra_env:
            env.update(extra_env)
        run = subprocess.run(
            ["bash", str(SCRIPT), *args],
            capture_output=True,
            text=True,
            timeout=30,
            env=env,
        )
        self.assertEqual(run.returncode, want, (args, run.stdout, run.stderr))
        return run

    def test_syntax_and_help(self):
        r1 = subprocess.run(["bash", "-n", str(SCRIPT)], capture_output=True, text=True, timeout=15)
        self.assertEqual(r1.returncode, 0, r1.stderr)
        r2 = subprocess.run([sys.executable, "-m", "py_compile", str(HELPER)],
                            capture_output=True, text=True, timeout=15)
        self.assertEqual(r2.returncode, 0, r2.stderr)
        r3 = self._run_harness(["--help"], want=0)
        self.assertIn("--i-understand-scratch-target", r3.stdout)
        self.assertIn("--abba", r3.stdout)

    def test_safety_gate_refusals_and_pass(self):
        """Exercise every non-destructive safety guard in assert_safe_scratch_device()."""
        fake_dev = self.tmp / "fake-part"
        fake_dev.write_bytes(b"\x00" * 8192)
        swaps = self.tmp / "swaps"
        swaps.write_text("Filename\tType\tSize\tUsed\tPriority\n", encoding="utf-8")
        sys_block = self.tmp / "sys-block"
        holders = sys_block / "nvme0n1p9" / "holders"
        holders.mkdir(parents=True)

        def run_gate(lsblk_vals, dev_bytes=b"\x00" * 8192, swap_text=None,
                     add_holder=False, findmnt_src="", extra_args=None, want=1):
            fake_dev.write_bytes(dev_bytes)
            swaps.write_text(
                swap_text if swap_text is not None else "Filename\tType\tSize\tUsed\tPriority\n",
                encoding="utf-8",
            )
            for child in holders.iterdir():
                child.unlink()
            if add_holder:
                (holders / "dm-0").write_text("", encoding="utf-8")

            lsblk_script = f"""
case "$*" in
*"-ndo TYPE"*) echo "{lsblk_vals.get('TYPE', 'part')}" ;;
*"-o MOUNTPOINTS"*) echo "{lsblk_vals.get('MOUNTPOINTS', '')}" ;;
*"-ndo KNAME"*) echo "{lsblk_vals.get('KNAME', 'nvme0n1p9')}" ;;
*"-ndo PARTTYPE"*) echo "{lsblk_vals.get('PARTTYPE', '0fc63daf-8483-4772-8e79-3d69d8477de4')}" ;;
*"-ndo PARTLABEL"*) echo "{lsblk_vals.get('PARTLABEL', 'fv-scratch')}" ;;
*"-nbdo SIZE"*) echo "{lsblk_vals.get('SIZE', str(16 * 1024**3))}" ;;
*) echo "" ;;
esac
"""
            findmnt_script = f"""
if [[ "$*" == *"-S"* ]]; then
    echo "{findmnt_src}"
else
    echo "/dev/nvme0n1p5"
fi
"""
            fio_script = """
if [[ "$*" == *"--enghelp"* ]]; then
    printf 'Available IO engines:\\n\\tposixaio\\n\\tlibaio\\n\\tpsync\\n'
fi
"""
            bindir = self._make_mock_bin({
                "lsblk": lsblk_script,
                "findmnt": findmnt_script,
                "fio": fio_script,
            })
            args = [
                "--phase", "bench",
                "--device", str(fake_dev),
                "--dry-run",
                *(extra_args or []),
            ]
            return self._run_harness(
                args,
                extra_env={
                    "PATH": f"{bindir}:{os.environ['PATH']}",
                    "FV_VAL_ALLOW_REGULAR_FILE": "1",
                    "FV_VAL_PROC_SWAPS": str(swaps),
                    "FV_VAL_SYS_BLOCK": str(sys_block),
                },
                want=want,
            )

        # 1. Clean Linux scratch partition passes!
        ok = run_gate({}, want=0)
        self.assertIn("Safety gate PASSED", ok.stderr)
        self.assertIn("fio engine=libaio", ok.stderr)

        # 2. Whole disk refused.
        r = run_gate({"TYPE": "disk"}, want=1)
        self.assertIn("must be 'part'", r.stderr)

        # 3. Mounted partition refused.
        r = run_gate({"MOUNTPOINTS": "/mnt/data"}, want=1)
        self.assertIn("is mounted", r.stderr)

        # 4. Active swap refused.
        r = run_gate({}, swap_text=f"Filename Type\n{fake_dev} partition 1 0 -2\n", want=1)
        self.assertIn("active swap", r.stderr)

        # 5. Active dm-crypt / LVM holder refused.
        r = run_gate({}, add_holder=True, want=1)
        self.assertIn("active device holders", r.stderr)

        # 6. Apple APFS partition GUID refused.
        r = run_gate({"PARTTYPE": "7C3457EF-0000-11AA-AA11-00306543ECAC"}, want=1)
        self.assertIn("Apple partition GUID", r.stderr)

        # 7. EFI System Partition GUID refused.
        r = run_gate({"PARTTYPE": "c12a7328-f81f-11d2-ba4b-00a0c93ec93b"}, want=1)
        self.assertIn("EFI System Partition", r.stderr)

        # 8. Protected iBootSystemContainer label refused.
        r = run_gate({"PARTLABEL": "iBootSystemContainer"}, want=1)
        self.assertIn("protected partition label", r.stderr)

        # 9. APFS NXSB magic at offset 32 refused even on Linux GUID!
        apfs = bytearray(8192)
        apfs[32:36] = b"NXSB"
        r = run_gate({}, dev_bytes=bytes(apfs), want=1)
        self.assertIn("APFS container magic 'NXSB'", r.stderr)

        # 10. HFS+ magic at offset 1024 refused!
        hfs = bytearray(8192)
        hfs[1024:1026] = b"H+"
        r = run_gate({}, dev_bytes=bytes(hfs), want=1)
        self.assertIn("HFS+ magic", r.stderr)

        # 11. Too small (< 2 GiB) and too large (> 128 GiB) refused!
        r = run_gate({"SIZE": str(512 * 1024**2)}, want=1)
        self.assertIn("< 2 GiB minimum", r.stderr)
        r = run_gate({"SIZE": str(512 * 1024**3)}, want=1)
        self.assertIn("exceeds safety cap", r.stderr)

    def test_power_discovery_selection_and_sampling(self):
        # Laptop/Mini layout: System Total (PSTR) active.
        sys1 = self.tmp / "sys-laptop"
        hw = sys1 / "class" / "hwmon" / "hwmon2"
        hw.mkdir(parents=True)
        (hw / "name").write_text("macsmc_hwmon\n", encoding="utf-8")
        (hw / "power1_label").write_text("System Total\n", encoding="utf-8")
        (hw / "power1_input").write_text("12500000\n", encoding="utf-8")  # 12.5 W
        (hw / "power2_label").write_text("SoC\n", encoding="utf-8")
        (hw / "power2_input").write_text("4200000\n", encoding="utf-8")   # 4.2 W

        proc_stat = self.tmp / "proc-stat"
        proc_stat.write_text("cpu  100 0 50 850 0 0 0 0\n", encoding="utf-8")

        out1 = self.tmp / "pow1.json"
        subprocess.run(
            [
                sys.executable, str(HELPER), "sample-power",
                "--duration", "0.2", "--interval", "0.05",
                "--sys-root", str(sys1), "--proc-stat", str(proc_stat),
                "--out", str(out1),
            ],
            check=True, timeout=15,
        )
        doc1 = json.loads(out1.read_text(encoding="utf-8"))
        self.assertEqual(doc1["primary_channel"]["label"], "System Total")
        self.assertAlmostEqual(doc1["primary_channel"]["mean_w"], 12.5, places=2)

        # Studio layout: PSTR=0, DC In (PD0R) = 36.5 W -> must automatically pick DC In!
        sys2 = self.tmp / "sys-studio"
        hw2 = sys2 / "class" / "hwmon" / "hwmon1"
        hw2.mkdir(parents=True)
        (hw2 / "name").write_text("macsmc_hwmon\n", encoding="utf-8")
        (hw2 / "power1_label").write_text("System Total\n", encoding="utf-8")
        (hw2 / "power1_input").write_text("0\n", encoding="utf-8")
        (hw2 / "power2_label").write_text("DC In\n", encoding="utf-8")
        (hw2 / "power2_input").write_text("36500000\n", encoding="utf-8")

        out2 = self.tmp / "pow2.json"
        subprocess.run(
            [
                sys.executable, str(HELPER), "sample-power",
                "--duration", "0.15", "--interval", "0.05",
                "--sys-root", str(sys2), "--proc-stat", str(proc_stat),
                "--out", str(out2),
            ],
            check=True, timeout=15,
        )
        doc2 = json.loads(out2.read_text(encoding="utf-8"))
        self.assertEqual(doc2["primary_channel"]["label"], "DC In")
        self.assertAlmostEqual(doc2["primary_channel"]["mean_w"], 36.5, places=2)

    def test_xart_diff_detects_clean_and_mutated(self):
        before = self.tmp / "x-before.txt"
        after_same = self.tmp / "x-after-same.txt"
        after_mut = self.tmp / "x-after-mut.txt"
        base = (
            "sep_store=/dev/nvme0n1p1\n"
            "gigalocker_records_slot_kind_length_revision_crc_valid=[(0, 1, 64, 12, True)]\n"
            "raw_root_signature_slots=[0]\n"
            "raw_sha256=aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa\n"
        )
        before.write_text(base, encoding="utf-8")
        after_same.write_text(base, encoding="utf-8")
        after_mut.write_text(base.replace("12, True", "13, True"), encoding="utf-8")

        out_ok = self.tmp / "diff-ok.json"
        r_ok = subprocess.run(
            [sys.executable, str(HELPER), "diff-xart",
             "--before", str(before), "--after", str(after_same), "--out", str(out_ok)],
            capture_output=True, text=True, timeout=15,
        )
        self.assertEqual(r_ok.returncode, 0, r_ok.stderr)
        self.assertTrue(json.loads(out_ok.read_text())["zero_mutations"])

        out_bad = self.tmp / "diff-bad.json"
        r_bad = subprocess.run(
            [sys.executable, str(HELPER), "diff-xart",
             "--before", str(before), "--after", str(after_mut), "--out", str(out_bad)],
            capture_output=True, text=True, timeout=15,
        )
        self.assertEqual(r_bad.returncode, 2)
        self.assertFalse(json.loads(out_bad.read_text())["zero_mutations"])

    def test_fio_parse_and_full_report_generation(self):
        rdir = self.tmp / "rep"
        bdir = rdir / "bench"
        bdir.mkdir(parents=True)

        # Preflight + all checklist phase JSONs
        (rdir / "preflight.json").write_text(json.dumps({
            "phase": "preflight", "passed": True,
            "host": {
                "hostname": "m4-pro-lab",
                "model": "Apple MacBook Pro (M4 Pro)",
                "compatible": "apple,j614s",
                "kernel_release": "6.19.0-aurora",
                "firmware_version": "27.2",
            },
            "nvme_hw_wrapped_keys": "1",
        }), encoding="utf-8")
        (rdir / "verify-boot-reboot.json").write_text(json.dumps({
            "boot_kind": "reboot", "passed": True, "note": "reboot OK",
        }), encoding="utf-8")
        (rdir / "verify-boot-cold-boot.json").write_text(json.dumps({
            "boot_kind": "cold-boot", "passed": True, "note": "cold boot OK",
        }), encoding="utf-8")
        (rdir / "sleep.json").write_text(json.dumps({
            "passed": True, "note": "3/3 cycles OK",
        }), encoding="utf-8")
        (rdir / "tamper.json").write_text(json.dumps({
            "passed": True, "note": "exit 4 + recovery OK",
        }), encoding="utf-8")
        (rdir / "pkg-update.json").write_text(json.dumps({
            "passed": True, "note": "dracut + reseal OK",
        }), encoding="utf-8")

        idle_p = bdir / "idle.json"
        idle_p.write_text(json.dumps({
            "primary_channel": {"label": "System Total", "mean_w": 6.0, "median_w": 6.0, "p95_w": 6.2}
        }), encoding="utf-8")

        # Synthesize Raw, ANS, and SW fio + power pairs for seq_read_1m
        for arm, bw_mib, wat, cpu in (
            ("raw", 5200.0, 14.0, 11.0),
            ("ans", 5120.0, 14.4, 12.5),
            ("sw", 2400.0, 22.0, 48.0),
        ):
            fio_p = bdir / f"fio-{arm}.json"
            pow_p = bdir / f"pow-{arm}.json"
            res_p = bdir / f"result-{arm}-p1-seq_read_1m.json"
            fio_p.write_text(json.dumps({
                "global options": {"ioengine": "libaio"},
                "jobs": [{
                    "read": {
                        "io_bytes": int(bw_mib * 1024 * 1024 * 10),
                        "bw_bytes": int(bw_mib * 1024 * 1024),
                        "iops": bw_mib,
                        "clat_ns": {"percentile": {"50.000000": 450000, "99.000000": 950000}},
                    },
                    "write": {"io_bytes": 0, "bw_bytes": 0, "iops": 0},
                }],
            }), encoding="utf-8")
            pow_p.write_text(json.dumps({
                "primary_channel": {"label": "System Total", "mean_w": wat, "median_w": wat, "p95_w": wat + 0.5},
                "cpu": {"cpu_busy_pct": cpu, "cpu_user_pct": 1.0, "cpu_sys_pct": cpu - 1.0, "cpu_iowait_pct": 2.0},
            }), encoding="utf-8")
            subprocess.run(
                [
                    sys.executable, str(HELPER), "parse-fio",
                    "--fio-json", str(fio_p), "--power-json", str(pow_p),
                    "--idle-json", str(idle_p), "--workload", "seq_read_1m",
                    "--arm", arm, "--pass-index", "1", "--out", str(res_p),
                ],
                check=True, timeout=15,
            )

        out_json = rdir / "summary.json"
        out_md = rdir / "summary.md"
        subprocess.run(
            [
                sys.executable, str(HELPER), "summarize",
                "--report-dir", str(rdir),
                "--out-json", str(out_json),
                "--out-md", str(out_md),
            ],
            check=True, timeout=15,
        )
        rep_doc = json.loads(out_json.read_text(encoding="utf-8"))
        for key in (
            "a_reboot_autounlock", "a_cold_boot_autounlock", "a_sleep_s2idle_survival",
            "b_tamper_refusal_and_fallback", "c_pkg_update_initrd_reseal",
            "d_throughput_and_power_bench",
        ):
            self.assertEqual(rep_doc["checklist"][key], "PASS", key)
        comp = rep_doc["bench"]["comparisons"]["seq_read_1m"]
        self.assertGreater(comp["ans_vs_sw_bw_pct"], 100.0)
        self.assertAlmostEqual(comp["ans_vs_sw_power_delta_w"], -7.6, places=2)
        self.assertAlmostEqual(comp["ans_vs_sw_cpu_delta_pct"], -35.5, places=2)
        md = out_md.read_text(encoding="utf-8")
        self.assertIn("ANS vs SW LUKS2", md)
        self.assertIn("Apple MacBook Pro (M4 Pro)", md)

    def test_preflight_and_report_dry_run_end_to_end(self):
        rdir = self.tmp / "e2e-rep"
        self._run_harness(["--phase", "preflight", "--dry-run", "--report-dir", str(rdir)], want=0)
        self.assertTrue((rdir / "preflight.json").exists())
        self._run_harness(["--phase", "report", "--report-dir", str(rdir)], want=0)
        self.assertTrue(any(rdir.glob("report-*.json")))
        self.assertTrue(any(rdir.glob("report-*.md")))


if __name__ == "__main__":
    unittest.main()
