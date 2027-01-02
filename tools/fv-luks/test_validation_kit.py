#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-2.0-only
"""Host unit & dry-run tests for the FileVault-in-LUKS validation kit."""

import json
import os
import shutil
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
        compile(HELPER.read_text(), str(HELPER), "exec")
        r3 = self._run_harness(["--help"], want=0)
        self.assertIn("--i-understand-scratch-target", r3.stdout)
        self.assertIn("--confirm-create-ans-key", r3.stdout)
        self.assertIn("--abba", r3.stdout)
        self.assertIn("(default: 1G)", r3.stdout)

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
            "nvme_hw_wrapped_keys": "supported",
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

        (rdir / "xart-diff-bench.json").write_text(json.dumps({"zero_mutations": True}))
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

    def test_report_rejects_unverified_bench(self):
        (self.tmp / "bench").mkdir()
        (self.tmp / "bench/result-sw.json").write_text('{"arm":"sw","workload":"seq_read_1m"}')
        for diff in (None, '{"zero_mutations":false}'):
            if diff:
                (self.tmp / "xart-diff-bench.json").write_text(diff)
            report, _ = rep.build_report(self.tmp)
            self.assertEqual(report["checklist"]["d_throughput_and_power_bench"], "FAIL")

    def test_invalid_snapshots_fail_even_when_identical(self):
        snapshot = self.tmp / "snapshot"
        out = self.tmp / "diff.json"
        complete = ("sep_store=/dev/null\nraw_sha256=" + "a" * 64
                    + f"\n{rep.RECORDS}=[(0, 1, 32, 1, True)]\n")
        for invalid in (
            None, "", complete.replace("/dev/null", "not_found"),
            complete + "inspect_status=incomplete\n",
            complete + "inspect_status=tool_not_found\n",
            complete.replace("raw_sha256", "absent"),
            complete.replace("a" * 64, "abc"), complete.replace(rep.RECORDS, "missing"),
            complete.replace("True", "False"), complete.replace("(0, 1, 32, 1, True)", ""),
            complete.replace("(0,", "(999,"), complete.replace("True)", "True), (0, 1, 32, 1, True)"),
            complete + "sep_store=not_found\n", complete.replace("True)", "True"),
        ):
            with self.subTest(snapshot=invalid):
                if invalid is not None:
                    snapshot.write_text(invalid)
                run = subprocess.run([sys.executable, str(HELPER), "diff-xart",
                                      "--before", snapshot, "--after", snapshot, "--out", out],
                                     capture_output=True, text=True, timeout=30)
                self.assertEqual(run.returncode, 2, run.stderr)
                self.assertIs(json.loads(out.read_text())["zero_mutations"], False)
                self.assertFalse(rep.diff_xart_texts(complete, invalid or "")["zero_mutations"])
                self.assertFalse(rep.diff_xart_texts(invalid or "", complete)["zero_mutations"])


# Source the production functions. Only this process can replace hardware
# operations. There are no environment switches to bypass production gates.
LINUX_GUID = "0fc63daf-8483-4772-8e79-3d69d8477de4"
LUKS_GUID = "ca7d7ccb-63ed-4c53-861c-1742536059cc"
UUID = "01234567-89ab-cdef-0123-456789abcdef"
CONFIRM = "--confirm-macos-fv-off"
CREATE = "--confirm-create-ans-key"
SCRATCH = "--i-understand-scratch-target"

FAKE_HOST = r"""
source "$1"
shift
SYS_ROOT="$ROOT/sys"
PROC_ROOT="$ROOT/proc"
SEP_DATA="$ROOT/keys"
require_root() { :; }
is_block_device() { [[ $1 == "$ROOT/part" ]]; }
find_sep_store_dev() { echo /dev/null; }
lsblk() {
    [[ $* != *"$FAIL_PROBE"* ]] || return 1
    case "$*" in
    *" TYPE "*) echo "$TYPE" ;;
    *" MOUNTPOINTS "*) echo "$MOUNTS" ;;
    *" KNAME "*) echo "$KNAME" ;;
    *" PARTTYPE "*) echo "$GUID" ;;
    *" PARTLABEL "*) echo "$LABEL" ;;
    *" SIZE "*) echo "$SIZE" ;;
    *) return 1 ;;
    esac
}
findmnt() { echo "$SOURCE"; }
blkid() {
    if [[ $* == *"-s UUID"* ]]; then echo "$LIVE_UUID"; return; fi
    [[ $FAIL_PROBE != blkid ]] || return 2
    printf 'DEVNAME=%s\nPART_ENTRY_SCHEME=gpt\nPART_ENTRY_NAME=%s\nPART_ENTRY_TYPE=%s\n' \
           "$ROOT/part" "$LABEL" "$GUID"
    if [[ -e $ROOT/formatted ]]; then
        printf 'TYPE=crypto_LUKS\nVERSION=2\nUSAGE=crypto\nUUID=%s\n' "$LIVE_UUID"
    elif [[ -n $SIGNATURE ]]; then
        printf 'TYPE=%s\n' "$SIGNATURE"
    fi
}
record() { echo "$*" >>"$ROOT/calls"; }
losetup() {
    record losetup "$@"
    case $1 in
    --find) echo /dev/loop123 ;;
    -d|-j) : ;;
    *) return 1 ;;
    esac
}
cryptsetup() {
    record cryptsetup "$@"
    if [[ $1 == luksFormat && $* == *fv-val-* ]]; then
        stat -c '%a %n' "$ACTIVE_WORK"/pass "$ACTIVE_WORK"/pin* >>"$ROOT/calls" 2>/dev/null || :
    fi
    [[ $ABORT != cryptsetup ]]
}
blkdiscard() { record blkdiscard "$@"; return 1; }
wipefs() { record wipefs "$@"; return 1; }
mkfs.btrfs() { record mkfs "$@"; }
mount() {
    record mount "$@"
    [[ $ABORT != mount ]] || return 1
    if [[ $PHASE == verify-boot || $PHASE == sleep ]]; then mkdir "${!#}/fv-validation"; fi
    : > "$ROOT/mounted"
}
mountpoint() { [[ -e $ROOT/mounted ]]; }
umount() {
    record umount "$@"
    if [[ -d $1/fv-validation ]]; then rmdir "$1/fv-validation"; fi
    rm -f "$ROOT/mounted"
}
mktemp() {
    local path="$2"
    if [[ $path == /tmp/fv-* ]]; then path="$ROOT/tmp/${path##*/}"; fi
    command mktemp -d "$path"
}
write_payload_and_manifest() { [[ $ABORT != payload ]] || return 1; : > "$2"; }
verify_raw_no_plaintext_leak() { :; }
sha256sum() {
    if [[ $1 == -c ]]; then return 0; fi
    command sha256sum "$@"
}
btrfs() { record btrfs "$@"; }
rtcwake() { record rtcwake "$@"; }
dd() {
    local arg
    for arg in "$@"; do
        if [[ $arg == of="$ROOT/"* ]]; then echo payload > "${arg#of=}"; return; fi
    done
    return 1
}
sync() { :; }
sleep() { :; }
dmesg() { :; }
fio() { echo libaio; }
run_one_fio_workload() { record workload "$2" "$3" "$4"; }
command() {
    if [[ $1 == -v && ( $2 == dracut || $2 == mkinitcpio ) ]]; then return 1; fi
    builtin command "$@"
}
# Even on a root test runner, never let a cleanup regression delete host paths.
rm() {
    local arg
    for arg in "$@"; do
        [[ $arg == -* || $arg == "$ROOT/"* ]] || exit 99
    done
    command rm "$@"
}
rmdir() { [[ ${!#} == "$ROOT/"* ]] || exit 99; command rmdir "$@"; }
main "$@"
"""


class HarnessSafetyTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory(prefix="fv-harness-")
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name).resolve()
        self.state = self.root / "state"
        self.report = self.root / "report"
        self.part = self.root / "part"
        self.part.write_bytes(bytes(8192))
        self.diag = self.root / "sys/bus/platform/devices/test.sep/diag"
        self.holders = self.root / "sys/class/block/nvme0n1p9/holders"
        self.keys = self.root / "keys"
        self.temp = self.root / "tmp"
        for path in (self.diag, self.holders, self.keys, self.temp, self.root / "proc/sys/vm"):
            path.mkdir(parents=True)
        self.guard = {"xart_guard": "1", "xart_guard_list": "loaded", "xart_guard_refusals": "0"}
        for name, value in self.guard.items():
            (self.diag / name).write_text(value + "\n")
        (self.root / "proc/swaps").write_text("Filename Type Size Used Priority\n")
        self.bag = self.keys / "aurora-sep-keybag.bin"
        self.ref = self.keys / "aurora-sep-refkey.bin"
        self.bag.write_text("bag")
        self.ref.write_text("ref")
        self.calls = self.root / "calls"
        self.calls.touch()
        self.ans = ["--mode", "ans-partition", "--device", str(self.part), SCRATCH]
        self.inspector = self.root / "inspector.py"
        self.inspector.write_text(r"""
import os, sys
from pathlib import Path
seen = Path(os.environ["ROOT"]) / "snapshot-seen"
after = seen.exists()
seen.touch()
if after and os.environ["AFTER"] == "incomplete":
    sys.exit(1)
revision = 2 if after and os.environ["AFTER"] == "mutation" else 1
rows = [(i, 1 + i % 4, 64, revision, True) for i in range(int(os.environ["SLOTS_USED"]))]
print("gigalocker_records_slot_kind_length_revision_crc_valid=" + repr(rows))
""")
        luks = self.root / "aurora-sep-luks"
        luks.write_text(r"""#!/usr/bin/env bash
echo "sep $*" >> "$ROOT/calls"
case "$1" in
format) touch "$ROOT/formatted" ;;
enroll|recovery-key) echo recovery ;;
open)
    if [[ $* == *--test* ]]; then
        for arg in "$@"; do
            if [[ $arg == */rk ]]; then stat -c '%a %n' "$arg" >> "$ROOT/calls"; fi
        done
        if [[ $* == *--no-fallback* && $* != *pin_ok* ]]; then exit 4; fi
    fi
    ;;
esac
""")
        luks.chmod(0o700)
        self.env = dict(PATH=os.environ["PATH"], ROOT=str(self.root), AURORA_SEP_LUKS_BIN=str(luks),
                        GUID=LINUX_GUID, TYPE="part", LABEL="fv-luks-scratch", SIZE=str(16 * 1024**3),
                        KNAME="nvme0n1p9", MOUNTS="", SOURCE="/dev/system", FAIL_PROBE="none",
                        SIGNATURE="", LIVE_UUID=UUID, SLOTS_USED="154", AFTER="", ABORT="")

    def phase(self, phase, *args, want=0, **env):
        (self.root / "snapshot-seen").unlink(missing_ok=True)
        cmd = ["bash", "-c", FAKE_HOST, "test", SCRIPT, "--phase", phase,
               "--report-dir", self.report, "--state-dir", self.state,
               "--xart-inspect", self.inspector, *args]
        run = subprocess.run(cmd, text=True, cwd=self.root, capture_output=True,
                             env={**self.env, **env}, timeout=90)
        self.assertEqual(run.returncode, want, (phase, args, run.stdout, run.stderr))
        return run.stderr

    def run_gate(self, **env):
        return self.phase("setup", *self.ans, "--dry-run", **env)

    def test_partition_gate_and_probe_errors(self):
        self.assertIn("Safety gate PASSED", self.run_gate(want=0))
        for field, values in {
            "TYPE": ("disk", "", "loop"), "MOUNTS": ("/mnt/data",), "KNAME": ("", "noholders"),
            "SOURCE": (str(self.part) + "[/root]",),
            "GUID": ("", "unknown", "7c3457ef-0000-11aa-aa11-00306543ecac",
                     "c12a7328-f81f-11d2-ba4b-00a0c93ec93b", LUKS_GUID),
            "LABEL": ("", "fv-scratch", "FV-LUKS-SCRATCH", "iBootSystemContainer", "fv-luks-scratch "),
            "SIZE": ("", "abc", "1+1", "0", str(1024**3), str(129 * 1024**3), "9" * 40),
            "FAIL_PROBE": (" TYPE ", "MOUNTPOINTS", "KNAME", "PARTTYPE", "PARTLABEL", "SIZE", "blkid"),
        }.items():
            for value in values:
                with self.subTest(field=field, value=value):
                    self.run_gate(want=1, **{field: value})
        (self.holders / "dm-0").touch()
        self.assertIn("holders", self.run_gate(want=1))
        (self.root / "proc/swaps").write_text(f"Filename Type\n{self.part} partition\n")
        self.assertIn("active swap", self.run_gate(want=1))

    def test_unmounted_filesystems_and_closed_luks_refused(self):
        for signature in ("ext4", "btrfs", "xfs", "crypto_LUKS", "apfs", "vfat", "swap",
                          "LVM2_member", "linux_raid_member"):
            with self.subTest(signature=signature):
                error = self.phase("setup", CONFIRM, CREATE, *self.ans, SIGNATURE=signature, want=1)
                self.assertIn("existing signature", error)
        self.assertEqual(self.calls.read_text(), "")

    def test_protected_magic_and_short_reads(self):
        for offset, magic, message in ((32, b"NXSB", "APFS"), (1024, b"H+", "HFS+"),
                                       (1024, b"HX", "HFS+"), (0, b"", "short device read")):
            self.part.write_bytes(bytes(offset) + magic + (bytes(4096) if magic else b""))
            self.assertIn(message, self.run_gate(want=1))

    def test_bad_size_cap(self):
        for value in ("", "0", "-1", "1+1", "abc", "08", "4097", "9" * 100, "x[$(touch bad)]"):
            with self.subTest(value=value):
                err = self.phase("setup", "--max-scratch-gib", value, "--dry-run", want=1)
                self.assertIn("--max-scratch-gib", err)
        self.assertFalse((self.root / "bad").exists())

    def test_dry_run_all_phases_leave_no_trace(self):
        untouched = self.root / "nonexistent"
        for phase in ("preflight", "setup", "verify-boot", "sleep", "tamper", "pkg-update",
                      "bench", "report", "cleanup"):
            with self.subTest(phase=phase):
                run = subprocess.run(
                    ["bash", SCRIPT, "--phase", phase, "--dry-run",
                     "--report-dir", untouched / "report", "--state-dir", untouched / "state",
                     "--loop-file", untouched / "image", "--take-xart-backup", untouched / "backup"],
                    cwd=self.root, env={**self.env, "TMPDIR": str(untouched)},
                    text=True, capture_output=True, timeout=30)
                self.assertEqual(run.returncode, 0, run.stderr)
                self.assertIn("DRY-RUN", run.stderr)
                self.assertFalse(untouched.exists())
        self.assertEqual(self.calls.read_text(), "")

    def test_filevault_confirmation_is_mandatory(self):
        for phase in ("setup", "bench", "verify-boot", "sleep", "tamper", "pkg-update"):
            with self.subTest(phase=phase):
                self.assertIn(CONFIRM, self.phase(phase, want=1))
        self.assertIn(CONFIRM, self.phase("setup", *self.ans, CREATE, want=1))
        self.assertEqual(self.calls.read_text(), "")

    def test_ans_requires_both_explicit_permissions(self):
        for mode in ("ans-partition", "both"):
            args = ["--mode", mode, "--device", self.part, CONFIRM]
            self.assertIn(CREATE, self.phase("setup", *args, SCRATCH, want=1))
            self.assertIn(SCRATCH, self.phase("setup", *args, CREATE, want=1))
        self.assertEqual(self.calls.read_text(), "")

    def test_sw_loop_requires_existing_key_material(self):
        for key in (self.bag, self.ref):
            for missing in (False, True):
                with self.subTest(key=key.name, missing=missing):
                    if missing:
                        key.unlink()
                    else:
                        key.write_bytes(b"")
                    error = self.phase("setup", "--mode", "sw-loop", CONFIRM, want=1)
                    self.assertIn("missing or empty SEP", error)
                    key.write_text("key")
        self.assertEqual(self.calls.read_text(), "")
        self.assertFalse(self.state.exists())

    def test_setup_and_bench_enforce_guard_and_capacity(self):
        # 154 records leaves exactly 16 free in the inspector's 170 slots.
        for phase in ("setup", "bench"):
            if phase == "bench":
                self.phase("setup", CONFIRM)
                self.calls.write_text("")
            for name, bad in (("xart_guard", "0"), ("xart_guard", "2"),
                              ("xart_guard_list", "unavailable"), ("xart_guard_refusals", "1")):
                for value in (bad, "", None):
                    with self.subTest(phase=phase, field=name, value=value):
                        path = self.diag / name
                        if value is None:
                            path.unlink()
                        else:
                            path.write_text(value)
                        self.assertIn(name, self.phase(phase, CONFIRM, want=1))
                        path.write_text(self.guard[name])
            for count in ("155", "170", "0"):
                with self.subTest(phase=phase, count=count):
                    self.assertIn("xART preflight refused", self.phase(
                        phase, CONFIRM, SLOTS_USED=count, want=2))
            self.assertEqual(self.calls.read_text(), "")

    def test_ans_guard_runs_before_format(self):
        self.phase("setup", *self.ans, CONFIRM, CREATE, SLOTS_USED="155", want=2)
        (self.diag / "xart_guard_list").write_text("none")
        self.phase("setup", *self.ans, CONFIRM, CREATE, want=1)
        self.assertEqual(self.calls.read_text(), "")

    def test_sw_loop_lifecycle_and_abba(self):
        self.ref.rename(self.keys / "aurora-sep-refkey-v2.bin")
        self.phase("setup", "--mode", "sw-loop", CONFIRM)
        state = json.loads((self.state / "state.json").read_text())
        self.assertEqual(state["volume_kind"], "sw")
        self.assertEqual(state["uuid"], UUID)
        self.assertTrue(Path(state["target"]).is_file())
        self.assertTrue((self.state / ".fv-luks-state-marker").is_file())
        self.assertTrue(json.loads((self.report / "xart-diff-setup.json").read_text())["zero_mutations"])
        self.phase("bench", "--mode", "sw-loop", "--abba", CONFIRM, "--idle-seconds", "0.01")
        calls = self.calls.read_text()
        self.assertNotIn(str(self.part), calls)
        self.assertNotIn("sep format", calls)
        self.assertEqual(calls.count("losetup --find --show --sector-size 4096 --direct-io=on -- "), 5)
        self.assertEqual(calls.count("losetup -d /dev/loop123"), 5)
        self.assertIn("cryptsetup close fv_val_test", calls)
        self.assertNotIn("sep close ", calls)
        self.assertEqual(calls.count("workload "), 16)
        self.phase("cleanup")
        self.assertFalse(self.state.exists())

    def test_sw_loop_refuses_existing_image_or_device(self):
        self.part.write_text("preserve")
        self.phase("setup", "--loop-file", self.part, CONFIRM, want=1)
        self.phase("setup", "--device", self.part, CONFIRM, want=1)
        self.assertEqual(self.part.read_text(), "preserve")
        self.assertEqual(self.calls.read_text(), "")

    def test_loop_image_identity_is_verified_before_open(self):
        self.phase("setup", CONFIRM)
        self.calls.write_text("")
        self.phase("verify-boot", CONFIRM, LIVE_UUID="not-a-uuid", want=1)
        self.assertNotIn("sep open", self.calls.read_text())
        self.assertIn("losetup -d /dev/loop123", self.calls.read_text())

    def test_sw_setup_rejects_xart_changes(self):
        self.phase("setup", CONFIRM, AFTER="mutation", want=2)
        self.assertFalse((self.state / "state.json").exists())
        self.assertFalse(json.loads((self.report / "xart-diff-setup.json").read_text())["zero_mutations"])
        self.assertIn("losetup -d /dev/loop123", self.calls.read_text())

    def test_ans_creation_is_included_in_full_setup_audit(self):
        self.phase("setup", *self.ans, CONFIRM, CREATE, AFTER="mutation", want=2)
        self.assertIs(json.loads((self.report / "setup.json").read_text())["passed"], False)
        self.assertFalse(json.loads((self.report / "xart-diff-setup.json").read_text())["zero_mutations"])
        self.assertTrue(json.loads((self.report / "xart-diff-enrollment.json").read_text())["zero_mutations"])
        self.assertEqual(self.calls.read_text().count("sep format "), 1)

    def test_ans_abba_reopens_single_recorded_volume(self):
        self.phase("setup", *self.ans, CONFIRM, CREATE)
        initial = self.calls.read_text()
        self.assertEqual(initial.count("sep format "), 1)
        self.assertNotIn("--wipe", initial)
        state = (self.state / "state.json").read_bytes()
        self.calls.write_text("")
        self.phase("bench", *self.ans, "--abba", CONFIRM, "--idle-seconds", "0.01", GUID=LUKS_GUID)
        calls = self.calls.read_text()
        self.assertNotIn("sep format", calls)
        self.assertNotIn("sep enroll", calls)
        self.assertNotIn("blkdiscard", calls)
        self.assertNotIn("wipefs", calls)
        for line in calls.splitlines():
            if str(self.part) in line:
                self.assertTrue(line.startswith("sep open "), line)
        self.assertNotIn("mkfs -s 16384 -n 16384 --csum xxhash /dev/mapper/fv_bench_ans", calls)
        self.assertEqual(calls.count(f"{self.part} fv_bench_ans"), 2)
        self.assertEqual(calls.count("losetup -d /dev/loop123"), 4)
        self.assertEqual([line.split()[1] for line in calls.splitlines() if line.endswith("seq_write_1m")],
                         ["raw", "ans", "sw", "sw", "ans", "raw"])
        self.assertEqual((self.state / "state.json").read_bytes(), state)
        self.assertFalse(any(self.state.glob("bench.*")))

    def test_bench_verifies_recorded_target_and_arms(self):
        self.phase("setup", *self.ans, CREATE, CONFIRM)
        self.calls.write_text("")
        for guid in (LINUX_GUID, LUKS_GUID):
            self.assertIn("UUID", self.phase("bench", *self.ans, CONFIRM, GUID=guid,
                                             LIVE_UUID="mismatched", want=1))
        self.assertIn("differs from setup", self.phase("bench", "--device", self.bag, CONFIRM, SCRATCH, want=1))
        for bad in ("", "*", "sw,,ans", "ans,", "sw\nans"):
            self.assertIn("invalid --arms", self.phase("bench", *self.ans, CONFIRM, "--arms", bad, want=1))
        self.assertEqual(self.calls.read_text(), "")

    def test_abba_fails_on_changed_or_incomplete_xart(self):
        self.phase("setup", *self.ans, CONFIRM, CREATE)
        self.calls.write_text("")
        for after in ("mutation", "incomplete"):
            with self.subTest(after=after):
                self.phase("bench", *self.ans, CONFIRM, "--abba", "--idle-seconds", "0.01",
                           AFTER=after, want=2)
                doc = json.loads((self.report / "xart-diff-bench.json").read_text())
                self.assertFalse(doc["zero_mutations"])
                self.assertNotIn("sep format", self.calls.read_text())

    def test_cleanup_rejects_system_paths_and_unmarked_state(self):
        for path in ("", "relative", "/", "/var", "/var/lib", "/home", "/tmp", "/usr", "/boot",
                     "/etc", "/root", "/var/tmp", "/tmp/../var", str(self.root / "..")):
            with self.subTest(path=path):
                self.assertIn("--state-dir", self.phase("cleanup", "--state-dir", path, want=1))
        self.state.mkdir(mode=0o700)
        keep = self.state / "passphrase.key"
        keep.write_text("keep")
        self.assertIn(".fv-luks-state-marker", self.phase("cleanup", want=1))
        self.phase("setup", CONFIRM, want=1)
        marker = self.state / ".fv-luks-state-marker"
        self.assertFalse(marker.exists())
        marker.symlink_to(keep)
        self.phase("cleanup", want=1)
        alias = self.root / "alias"
        alias.symlink_to(self.state)
        self.phase("cleanup", "--state-dir", alias, want=1)
        self.assertEqual(keep.read_text(), "keep")

    def test_sw_mode_cannot_reopen_ans_state(self):
        self.phase("setup", *self.ans, CONFIRM, CREATE)
        self.calls.write_text("")
        for phase in ("verify-boot", "bench"):
            self.assertIn("mode differs", self.phase(phase, CONFIRM, "--mode", "sw-loop", want=1))
        self.assertEqual(self.calls.read_text(), "")

    def test_mounted_setup_cleaned_on_abort(self):
        self.phase("setup", CONFIRM, ABORT="payload", want=1)
        calls = self.calls.read_text()
        self.assertIn("umount ", calls)
        self.assertIn("cryptsetup close fv_val_test", calls)
        self.assertNotIn("sep close ", calls)
        self.assertIn("losetup -d /dev/loop123", calls)
        self.assertFalse((self.root / "mounted").exists())
        self.assertEqual(list(self.temp.iterdir()), [])

    def test_ans_mounted_setup_cleaned_on_abort(self):
        self.phase("setup", *self.ans, CONFIRM, CREATE, ABORT="payload", want=1)
        calls = self.calls.read_text()
        self.assertIn("umount ", calls)
        self.assertIn("sep close fv_val_test", calls)
        self.assertNotIn("cryptsetup close ", calls)
        self.assertFalse((self.root / "mounted").exists())
        self.assertEqual(list(self.temp.iterdir()), [])

    def test_loop_and_mount_cleaned_on_abort(self):
        self.phase("setup", CONFIRM)
        self.calls.write_text("")
        self.phase("verify-boot", CONFIRM, ABORT="mount", want=1)
        calls = self.calls.read_text()
        self.assertIn("losetup --find --show --sector-size 4096 --direct-io=on -- ", calls)
        self.assertIn("cryptsetup close fv_val_boot", calls)
        self.assertNotIn("sep close ", calls)
        self.assertIn("losetup -d /dev/loop123", calls)
        self.assertEqual(list(self.temp.iterdir()), [])

    def test_read_only_scrub_and_pmu_rtc(self):
        self.phase("setup", CONFIRM)
        self.phase("verify-boot", CONFIRM)
        self.assertIn("mount -o ro,noatime", self.calls.read_text())
        self.assertIn("btrfs scrub start -B -R -r ", self.calls.read_text())
        rtc = self.root / "sys/class/rtc"
        (rtc / "rtc0").mkdir(parents=True)
        (rtc / "rtc0/name").write_text("macsmc-rtc")
        self.assertIn("no apple-pmu RTC", self.phase("sleep", CONFIRM, want=1))
        self.assertNotIn("rtcwake", self.calls.read_text())
        (rtc / "rtc3").mkdir()
        (rtc / "rtc3/name").write_text("Apple-PMU-rtc")
        self.phase("sleep", CONFIRM, "--sleep-cycles", "1")
        self.assertIn("rtcwake -d /dev/rtc3 -m mem -s 15", self.calls.read_text())
        self.assertEqual(list(self.temp.iterdir()), [])

    def test_tamper_permissions_and_workdir_cleanup(self):
        self.phase("tamper", CONFIRM)
        calls = self.calls.read_text()
        for name in ("pass", "pin_ok", "pin_bad", "rk"):
            self.assertRegex(calls, rf"600 [^\n]+/{name}\n")
        # Scratch images must be loop-attached (without --direct-io=on) so
        # aurora-sep-luks always receives a block device, never a plain .img.
        self.assertIn("losetup --find --show --sector-size 4096 -- ", calls)
        self.assertNotIn("--direct-io=on", calls)
        self.assertEqual(calls.count("losetup --find"), calls.count("losetup -d /dev/loop123"))
        for line in calls.splitlines():
            if line.startswith("sep "):
                self.assertNotIn(".img", line)
        self.assertIn("sep recovery-key ", calls)
        self.assertIn("/dev/loop123", calls)
        for phase in ("tamper", "pkg-update"):
            self.calls.write_text("")
            self.phase(phase, CONFIRM, ABORT="cryptsetup", want=1)
            abort_calls = self.calls.read_text()
            self.assertEqual(abort_calls.count("losetup --find"), 1)
            self.assertEqual(abort_calls.count("losetup -d /dev/loop123"), 1)
            self.assertEqual(list(self.temp.iterdir()), [])

    def test_no_initrd_generator_is_not_pass(self):
        self.phase("pkg-update", CONFIRM, want=1)
        doc = json.loads((self.report / "pkg-update.json").read_text())
        self.assertEqual(doc["initrd_generator"], "none")
        self.assertEqual(doc["initrd_rebuild_check"], "SKIPPED")
        self.assertEqual(doc["reseal_workflow_check"], "PASS")
        self.assertIs(doc["passed"], False)
        calls = self.calls.read_text()
        self.assertEqual(calls.count("losetup --find --show --sector-size 4096 -- "), 1)
        self.assertEqual(calls.count("losetup -d /dev/loop123"), 1)
        for line in calls.splitlines():
            if line.startswith("sep "):
                self.assertNotIn(".img", line)
                self.assertIn("/dev/loop123", line)
        self.assertEqual(list(self.temp.iterdir()), [])

    def test_check_initrd_list_matches_hyphenated_apple_sep_ko(self):
        base = (
            "usr/bin/aurora-sep-luks\n"
            "usr/lib/udev/rules.d/64-aurora-sep-store.rules\n"
            "etc/modprobe.d/aurora-sep-luks.conf\n"
        )
        for mod, want_missing in (
            ("usr/lib/modules/7.4/kernel/drivers/soc/apple/apple-sep.ko.zst\n", ""),
            ("usr/lib/modules/7.4/kernel/drivers/soc/apple/apple_sep.ko\n", ""),
            ("usr/lib/modules/7.4/kernel/drivers/nvme/host/nvme-apple.ko.zst\n", " apple-sep.ko"),
        ):
            with self.subTest(mod=mod.strip()):
                lst = self.root / "initrd.list"
                lst.write_text(base + mod, encoding="utf-8")
                run = subprocess.run(
                    ["bash", "-c", 'source "$1"; check_initrd_list "$2"', "test", str(SCRIPT), str(lst)],
                    capture_output=True, text=True, timeout=15, check=True,
                )
                self.assertEqual(run.stdout, want_missing)

    def test_preflight_reads_both_firmware_properties(self):
        chosen = self.root / "proc/device-tree/chosen"
        chosen.mkdir(parents=True)
        (chosen / "asahi,os-fw-version").write_bytes(b"os-version\x00")
        (chosen / "asahi,system-fw-version").write_bytes(b"system-version\x00")
        self.phase("preflight")
        host = json.loads((self.report / "preflight.json").read_text())["host"]
        self.assertEqual(host["firmware_version"], "os-version")
        self.assertEqual(host["system_firmware_version"], "system-version")


if __name__ == "__main__":
    unittest.main()
