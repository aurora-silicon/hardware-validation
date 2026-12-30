#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# Non-destructive multi-Mac validation harness for FileVault-in-LUKS
# (SEP ANS dm-inlinecrypt + Native SEP Verified-Boot LUKS2 autounlock).
#
# Covers all four validation criteria:
#   (a) Auto-unlock across reboot, cold start, and deep sleep / S2Idle
#   (b) Strict fail-closed refusal on modified kernel/loader/boot policy
#       with clean passphrase and offline recovery-key fallback
#   (c) Surviving package-manager kernel updates (initrd rebuild, reseal,
#       aurora-sep-userspace coexistence)
#   (d) Matched sequential + random fio throughput AND system power (W)
#       vs SW LUKS2 (aes-xts-plain64) on the exact same Mac, partition,
#       and Btrfs filesystem.

set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPORT_HELPER="${SCRIPT_DIR}/fv_luks_report.py"
MANIFEST_FILE="${SCRIPT_DIR}/STACK_MANIFEST.json"

PHASE=""
MODE="sw-loop"
DEVICE=""
LOOP_FILE=""
LOOP_SIZE_MIB=1024
REPORT_DIR="./fv-luks-report-$(hostname -s 2>/dev/null || echo mac)"
STATE_DIR="/var/lib/aurora-fv-luks-validate"
DRY_RUN=0
CONFIRM_SCRATCH=0
CONFIRM_FV_OFF=0
XART_BACKUP_DIR=""
XART_INSPECT="${XART_INSPECT:-}"
BOOT_KIND="reboot"
SLEEP_SECONDS=15
SLEEP_CYCLES=3
MANUAL_WAKE=0
EXPECT_TAMPERED_BOOT=0
TEST_LATCH=0
MAX_SCRATCH_GIB=128
FIO_RUNTIME=30
FIO_RAMP=5
FIO_SIZE="2G"
FIO_ARMS="raw,ans,sw"
USE_ABBA=0
COOLDOWN_SEC=10
IDLE_SEC=15
BTRFS_COMPRESS="none"
LUKS_BIN="${AURORA_SEP_LUKS_BIN:-aurora-sep-luks}"

ACTIVE_MNT=""
ACTIVE_MAPPER=""
ACTIVE_LOOP=""
POWER_PID=""

usage() {
	cat <<'EOF'
Usage: fv-luks-validate.sh --phase <phase> [options]

Phases:
  preflight     Read-only hardware, firmware, SEP, NVMe crypto, hwmon & xART check
  setup         Format + enroll non-destructive test volume(s) & write SHA-256 payload
  verify-boot   Verify auto-unlock, btrfs scrub, SHA-256 & 0 xART writes after reboot/cold boot
  sleep         Verify ANS/SW keyslot survival across S2Idle/deep sleep cycles + scrub
  tamper        Verify strict fail-closed refusal (exit 4) + passphrase/recovery fallback
  pkg-update    Verify dracut/mkinitcpio non-destructive initrd build, coexistence & reseal
  bench         Matched Raw vs ANS vs SW LUKS2 fio throughput + macsmc-hwmon power (W)
  report        Aggregate all phase JSONs into structured JSON + Markdown report
  cleanup       Unmount/close test mappers and remove scratch state (never wipes real OS)

Options:
  --mode <sw-loop|ans-partition|both>   Test mode (default: sw-loop)
  --device <path>                       Disposable non-Apple NVMe partition (/dev/nvme0n1pX)
  --i-understand-scratch-target         Required acknowledgement before formatting --device
  --confirm-macos-fv-off                Acknowledge macOS FileVault is OFF (fdesetup status)
  --take-xart-backup <dir>              Take dd+cmp verified iBootSystemContainer backup
  --xart-inspect <path>                 Path to apfs-xart-inspect.py (auto-detected if present)
  --loop-file <path>                    Persistent loopback image path for sw-loop mode
  --loop-size-mib <MiB>                 Loopback image size in MiB (default: 1024)
  --report-dir <dir>                    Directory for phase JSONs & final reports
  --state-dir <dir>                     Persistent state dir across reboots (default: /var/lib/aurora-fv-luks-validate)
  --boot-kind <reboot|cold-boot|post-pkg-update>  Label for verify-boot phase (default: reboot)
  --sleep-seconds <sec>                 Duration per rtcwake sleep cycle (default: 15)
  --sleep-cycles <N>                    Number of sleep/resume cycles (default: 3)
  --manual-wake                         Wait for operator manual wake instead of rtcwake
  --expect-tampered-boot                Verify real modified boot refuses --no-fallback (exit 4)
  --test-latch                          Also test one-way lock-unseal latch (locks until reboot!)
  --fio-runtime <sec>                   Seconds per fio job (default: 30)
  --fio-ramp <sec>                      Ramp-time seconds excluded from power/fio average (default: 5)
  --fio-size <size>                     fio test file size on Btrfs (default: 2G)
  --arms <csv>                          Benchmark arm order (default: raw,ans,sw)
  --abba                                Run interleaved raw,ans,sw,sw,ans,raw (fanless Airs)
  --cooldown <sec>                      Cooldown seconds between benchmark arms (default: 10)
  --idle-seconds <sec>                  Idle power baseline sample duration (default: 15)
  --btrfs-compress <none|zstd:1>        Btrfs mount compression for bench (default: none)
  --max-scratch-gib <GiB>               Safety cap for scratch partition size (default: 128)
  --dry-run                             Print actions and run safety checks without writing disks
  -h, --help                            Show this help
EOF
}

log() {
	printf '[fv-luks-validate] %s\n' "$*" >&2
}

die() {
	printf '[fv-luks-validate] ERROR: %s\n' "$*" >&2
	exit 1
}

run_cmd() {
	if [ "$DRY_RUN" -eq 1 ]; then
		printf '[DRY-RUN] %q' "$1" >&2
		shift
		for arg in "$@"; do
			printf ' %q' "$arg" >&2
		done
		printf '\n' >&2
		return 0
	fi
	"$@"
}

cleanup_on_exit() {
	set +e
	if [ -n "$POWER_PID" ]; then
		kill -TERM "$POWER_PID" 2>/dev/null || true
		wait "$POWER_PID" 2>/dev/null || true
		POWER_PID=""
	fi
	if [ -n "$ACTIVE_MNT" ] && mountpoint -q "$ACTIVE_MNT" 2>/dev/null; then
		umount "$ACTIVE_MNT" 2>/dev/null || true
	fi
	if [ -n "$ACTIVE_MAPPER" ] && [ -e "/dev/mapper/$ACTIVE_MAPPER" ]; then
		"$LUKS_BIN" close "$ACTIVE_MAPPER" 2>/dev/null || cryptsetup close "$ACTIVE_MAPPER" 2>/dev/null || true
	fi
	if [ -n "$ACTIVE_LOOP" ]; then
		losetup -d "$ACTIVE_LOOP" 2>/dev/null || true
	fi
}
trap cleanup_on_exit EXIT

require_root() {
	if [ "$DRY_RUN" -eq 1 ]; then
		return 0
	fi
	if [ "$(id -u)" -ne 0 ]; then
		die "phase '$PHASE' must be run as root (use sudo)"
	fi
}

find_xart_inspect() {
	if [ -n "$XART_INSPECT" ] && [ -r "$XART_INSPECT" ]; then
		printf '%s\n' "$XART_INSPECT"
		return 0
	fi
	local cand
	for cand in \
		"${SCRIPT_DIR}/apfs-xart-inspect.py" \
		"${SCRIPT_DIR}/../src/tools/aurora-sep/apfs-xart-inspect.py" \
		"/usr/lib/aurora-sep/apfs-xart-inspect.py" \
		"/usr/share/aurora-sep/apfs-xart-inspect.py"; do
		if [ -r "$cand" ]; then
			printf '%s\n' "$cand"
			return 0
		fi
	done
	return 1
}

find_sep_store_dev() {
	if [ -b /dev/disk/by-id/aurora-sep-store ]; then
		readlink -f /dev/disk/by-id/aurora-sep-store
		return 0
	fi
	local dev
	dev="$(lsblk -pnro PATH,PARTLABEL 2>/dev/null | awk '$2 == "iBootSystemContainer" { print $1; exit }')"
	if [ -n "$dev" ] && [ -b "$dev" ]; then
		printf '%s\n' "$dev"
		return 0
	fi
	return 1
}

snapshot_xart() {
	local out_file="$1"
	local store_dev="" inspector=""
	mkdir -p "$(dirname "$out_file")"
	store_dev="$(find_sep_store_dev || true)"
	if [ -z "$store_dev" ]; then
		printf 'sep_store=not_found\n' >"$out_file"
		return 0
	fi
	if [ "$DRY_RUN" -eq 1 ]; then
		printf 'sep_store=%s\ndry_run=true\n' "$store_dev" >"$out_file"
		return 0
	fi
	inspector="$(find_xart_inspect || true)"
	{
		printf 'sep_store=%s\n' "$store_dev"
		if [ -n "$inspector" ]; then
			python3 "$inspector" "$store_dev" 2>&1 || printf 'inspect_status=incomplete\n'
		else
			printf 'inspect_status=tool_not_found\n'
		fi
		if [ "$(id -u)" -eq 0 ] && [ -r "$store_dev" ]; then
			printf 'raw_sha256=%s\n' "$(sha256sum "$store_dev" | awk '{print $1}')"
		fi
	} >"$out_file"
}

take_xart_backup() {
	local dir="$1"
	local store_dev=""
	store_dev="$(find_sep_store_dev || true)"
	[ -n "$store_dev" ] || die "cannot locate iBootSystemContainer for xART backup"
	local stamp
	stamp="$(date -u +%Y%m%dT%H%M%SZ)"
	local out_img="${dir}/iBootSystemContainer-${stamp}.img"
	local out_txt="${dir}/iBootSystemContainer-${stamp}.xart.txt"
	log "Taking verified raw backup of $store_dev -> $out_img"
	run_cmd mkdir -p "$dir"
	run_cmd dd if="$store_dev" of="$out_img" bs=4M status=progress conv=fsync
	run_cmd cmp "$store_dev" "$out_img"
	snapshot_xart "$out_txt"
	log "Verified xART backup complete (cmp matched): $out_img"
}

# Hard safety gate: NEVER allow formatting or writing an OS, mounted, Apple,
# EFI, swap, or whole-disk block device.
assert_safe_scratch_device() {
	local dev="$1"
	local require_confirm="${2:-1}"

	[ -n "$dev" ] || die "missing --device for scratch NVMe partition test"
	if [ "$require_confirm" -eq 1 ] && [ "$DRY_RUN" -eq 0 ] && [ "$CONFIRM_SCRATCH" -ne 1 ]; then
		die "refusing destructive test on $dev without --i-understand-scratch-target"
	fi

	local real_dev
	real_dev="$(readlink -f "$dev" 2>/dev/null || printf '%s' "$dev")"

	if [ "${FV_VAL_ALLOW_REGULAR_FILE:-0}" != "1" ]; then
		[ -b "$real_dev" ] || die "target '$dev' ($real_dev) is not a block device"
	else
		[ -e "$real_dev" ] || die "target '$dev' ($real_dev) does not exist"
	fi

	# 1. Must be a partition, never a whole disk / loop / dm / raid.
	local dev_type
	dev_type="$(lsblk -ndo TYPE "$real_dev" 2>/dev/null | head -n1 | tr -d '[:space:]')"
	[ "$dev_type" = "part" ] || die "refusing $dev: TYPE='$dev_type' (must be 'part', never whole disk)"

	# 2. Must have zero mountpoints on itself or children.
	local mnts
	mnts="$(lsblk -nr -o MOUNTPOINTS "$real_dev" 2>/dev/null | tr -d '[:space:]')"
	[ -z "$mnts" ] || die "refusing $dev: device or child is mounted ($mnts)"
	if command -v findmnt >/dev/null 2>&1; then
		if [ -n "$(findmnt -rn -S "$real_dev" 2>/dev/null || true)" ]; then
			die "refusing $dev: active mount found via findmnt"
		fi
	fi

	# 3. Must not be active swap.
	local swaps_file="${FV_VAL_PROC_SWAPS:-/proc/swaps}"
	if [ -r "$swaps_file" ] && awk -v d="$real_dev" 'NR>1 && $1==d { found=1 } END { exit !found }' "$swaps_file"; then
		die "refusing $dev: device is active swap in $swaps_file"
	fi

	# 4. Must have zero kernel holders (no dm-crypt, LVM, mdraid).
	local kname
	kname="$(lsblk -ndo KNAME "$real_dev" 2>/dev/null | head -n1 | tr -d '[:space:]')"
	local holders_dir="${FV_VAL_SYS_BLOCK:-/sys/class/block}/${kname}/holders"
	if [ -n "$kname" ] && [ -d "$holders_dir" ]; then
		if [ -n "$(ls -A "$holders_dir" 2>/dev/null || true)" ]; then
			die "refusing $dev: active device holders present in $holders_dir"
		fi
	fi

	# 5. Must not back /, /boot, /boot/efi, /home, or /var.
	if command -v findmnt >/dev/null 2>&1; then
		local mp src src_real
		for mp in / /boot /boot/efi /home /var; do
			src="$(findmnt -nvo SOURCE --target "$mp" 2>/dev/null || true)"
			src="${src%%\[*}"
			[ -n "$src" ] || continue
			src_real="$(readlink -f "$src" 2>/dev/null || printf '%s' "$src")"
			if [ "$src_real" = "$real_dev" ]; then
				die "refusing $dev: backs critical mountpoint $mp"
			fi
		done
	fi

	# 6. Must NEVER be an Apple partition GUID or EFI System Partition!
	local parttype
	parttype="$(lsblk -ndo PARTTYPE "$real_dev" 2>/dev/null | head -n1 | tr '[:upper:]' '[:lower:]' | tr -d '[:space:]')"
	if [ -z "$parttype" ] && command -v blkid >/dev/null 2>&1; then
		parttype="$(blkid -s PART_ENTRY_TYPE -o value "$real_dev" 2>/dev/null | tr '[:upper:]' '[:lower:]' | tr -d '[:space:]' || true)"
	fi
	case "$parttype" in
	*-11aa-aa11-00306543ecac)
		die "refusing $dev: Apple partition GUID ($parttype) — NEVER touch macOS/APFS/iBoot partitions"
		;;
	c12a7328-f81f-11d2-ba4b-00a0c93ec93b)
		die "refusing $dev: EFI System Partition GUID ($parttype)"
		;;
	esac

	# 7. Must NEVER have a protected Apple/EFI partition label.
	local partlabel
	partlabel="$(lsblk -ndo PARTLABEL "$real_dev" 2>/dev/null | head -n1 | tr '[:upper:]' '[:lower:]')"
	case "$partlabel" in
	*ibootsystemcontainer*|*recoveryoscontainer*|apple_*|*macintosh*|*efi*)
		die "refusing $dev: protected partition label '$partlabel'"
		;;
	esac

	# 8. Inspect first 4 KiB for APFS ('NXSB' at offset 32) or HFS+ ('H+'/'HX' at offset 1024).
	if [ -r "$real_dev" ]; then
		python3 - "$real_dev" <<'PYEOF'
import sys
path = sys.argv[1]
with open(path, "rb") as f:
    head = f.read(4096)
if len(head) >= 36 and head[32:36] == b"NXSB":
    sys.stderr.write(f"[fv-luks-validate] ERROR: refusing {path}: APFS container magic 'NXSB' found at offset 32\n")
    sys.exit(1)
if len(head) >= 1026 and head[1024:1026] in (b"H+", b"HX"):
    sys.stderr.write(f"[fv-luks-validate] ERROR: refusing {path}: HFS+ magic found at offset 1024\n")
    sys.exit(1)
PYEOF
	fi

	# 9. Size sanity bounds (default 2 GiB .. MAX_SCRATCH_GIB).
	local size_bytes
	size_bytes="$(lsblk -nbdo SIZE "$real_dev" 2>/dev/null | head -n1 | tr -d '[:space:]')"
	if [[ "$size_bytes" =~ ^[0-9]+$ ]]; then
		local min_bytes=$((2 * 1024 * 1024 * 1024))
		local max_bytes=$((MAX_SCRATCH_GIB * 1024 * 1024 * 1024))
		if [ "$size_bytes" -lt "$min_bytes" ]; then
			die "refusing $dev: size ${size_bytes}B < 2 GiB minimum for Btrfs + fio tests"
		fi
		if [ "$size_bytes" -gt "$max_bytes" ]; then
			die "refusing $dev: size ${size_bytes}B exceeds safety cap ${MAX_SCRATCH_GIB} GiB (pass --max-scratch-gib if intentional)"
		fi
	fi

	log "Safety gate PASSED for scratch partition $real_dev (PARTTYPE=${parttype:-unknown}, SIZE=${size_bytes:-unknown}B)"
}

detect_fio_engine() {
	if ! command -v fio >/dev/null 2>&1; then
		printf 'missing\n'
		return 0
	fi
	if fio --enghelp 2>/dev/null | grep -qw libaio; then
		printf 'libaio\n'
	elif fio --enghelp 2>/dev/null | grep -qw io_uring; then
		printf 'io_uring\n'
	else
		printf 'psync\n'
	fi
}

phase_preflight() {
	mkdir -p "$REPORT_DIR"
	if [ -n "$XART_BACKUP_DIR" ]; then
		require_root
		take_xart_backup "$XART_BACKUP_DIR"
	fi

	local xart_snap="${REPORT_DIR}/xart-preflight.txt"
	snapshot_xart "$xart_snap"

	local fio_eng
	fio_eng="$(detect_fio_engine)"

	local policy_out=""
	if command -v "$LUKS_BIN" >/dev/null 2>&1; then
		policy_out="$("$LUKS_BIN" policy-status 2>&1 || true)"
	else
		policy_out="aurora-sep-luks not found in PATH"
	fi

	local ans_info_status="missing"
	[ -c /dev/apple-sep-ans ] && ans_info_status="present"
	local attest_status="missing"
	[ -c /dev/sep-attest ] && attest_status="present"

	local modinfo_ks="no"
	if modinfo -F parm apple_sep 2>/dev/null | grep -q '^keystore_only:'; then
		modinfo_ks="yes"
	fi

	local sep_store=""
	sep_store="$(find_sep_store_dev || true)"

	local dracut_installed="no" mkinit_installed="no" userspace_rules="no"
	[ -x /usr/lib/dracut/modules.d/90aurora-sep-luks/module-setup.sh ] && dracut_installed="yes"
	[ -r /usr/lib/initcpio/hooks/aurora-sep-luks ] && mkinit_installed="yes"
	[ -r /usr/lib/udev/rules.d/64-aurora-sep-store.rules ] || [ -r /usr/lib/aurora-sep-luks/64-aurora-sep-store.rules ] && userspace_rules="yes"

	python3 - "$REPORT_DIR/preflight.json" "$MANIFEST_FILE" "$fio_eng" \
		"$ans_info_status" "$attest_status" "$modinfo_ks" "$sep_store" \
		"$dracut_installed" "$mkinit_installed" "$userspace_rules" \
		"$CONFIRM_FV_OFF" "$policy_out" "$SCRIPT_DIR" <<'PYEOF'
import glob, json, os, platform, shutil, socket, subprocess, sys
from pathlib import Path

(out_path, manifest_path, fio_eng, ans_node, attest_node, modinfo_ks,
 sep_store, dracut_inst, mkinit_inst, udev_rules, confirm_fv_off,
 policy_out, script_dir) = sys.argv[1:14]

sys.path.insert(0, script_dir)
import fv_luks_report as rep

def read_dt(rel):
    p = Path("/proc/device-tree") / rel
    if not p.exists():
        return None
    raw = p.read_bytes().replace(b"\x00", b" ").decode("utf-8", errors="replace").strip()
    return raw or None

def cmd_out(argv):
    if not shutil.which(argv[0]):
        return None
    try:
        return subprocess.check_output(argv, stderr=subprocess.STDOUT, text=True, timeout=10).strip()
    except Exception:
        return None

nvme_crypto = {}
for p in sorted(glob.glob("/sys/block/nvme0n1/queue/crypto/*")):
    try:
        nvme_crypto[os.path.basename(p)] = Path(p).read_text().strip()
    except OSError:
        pass

loaded_mods = {}
for m in ("apple_sep", "apple_sep_ans", "dm_inlinecrypt", "dm_crypt", "macsmc_hwmon"):
    loaded_mods[m] = os.path.isdir(f"/sys/module/{m}")

sensors = rep.discover_power_sensors("/sys")
sensor_list = []
for s in sensors:
    sensor_list.append({
        "id": s["id"],
        "driver": s["driver"],
        "label": s["label"],
        "current_w": rep.read_sensor_watts(s),
    })

manifest = {}
if os.path.exists(manifest_path):
    try:
        manifest = json.loads(Path(manifest_path).read_text(encoding="utf-8"))
    except Exception:
        pass

fw_ver = (
    read_dt("chosen/asahi,osfw-version")
    or read_dt("chosen/asahi,iboot2-version")
    or read_dt("chosen/aurora,firmware-version")
    or "unknown"
)

doc = {
    "phase": "preflight",
    "passed": True,
    "host": {
        "hostname": socket.gethostname(),
        "model": read_dt("model") or platform.machine(),
        "compatible": read_dt("compatible") or "unknown",
        "kernel_release": platform.release(),
        "kernel_version": platform.version(),
        "firmware_version": fw_ver,
        "cpus": os.cpu_count(),
    },
    "stack": manifest,
    "macos_filevault_off_confirmed": confirm_fv_off == "1",
    "sep_store_device": sep_store or None,
    "nodes": {
        "apple_sep_ans": ans_node,
        "sep_attest": attest_node,
    },
    "modules": loaded_mods,
    "apple_sep_has_keystore_only": modinfo_ks == "yes",
    "nvme_hw_wrapped_keys": nvme_crypto.get("hw_wrapped_keys", "unavailable"),
    "nvme_crypto_sysfs": nvme_crypto,
    "initrd": {
        "dracut_module_installed": dracut_inst == "yes",
        "mkinitcpio_hook_installed": mkinit_inst == "yes",
        "sep_store_udev_rule_present": udev_rules == "yes",
    },
    "tools": {
        "cryptsetup": cmd_out(["cryptsetup", "--version"]),
        "fio": cmd_out(["fio", "--version"]),
        "fio_ioengine": fio_eng,
        "btrfs": cmd_out(["btrfs", "--version"]),
    },
    "power_sensors": sensor_list,
    "policy_status_raw": policy_out,
}
Path(out_path).write_text(json.dumps(doc, indent=2) + "\n", encoding="utf-8")
PYEOF
	log "Preflight complete -> ${REPORT_DIR}/preflight.json"
	if [ "$CONFIRM_FV_OFF" -ne 1 ]; then
		log "REMINDER: Before ANY SEP key-creation test, verify macOS FileVault is OFF ('fdesetup status' in macOS) and take a verified iBootSystemContainer backup (--take-xart-backup DIR)."
	fi
}

write_payload_and_manifest() {
	local mnt="$1"
	local manifest="$2"
	local tag="$3"
	mkdir -p "$mnt/fv-validation"
	# Deterministic non-trivial test tree (64 MiB binary + text canary)
	python3 - "$mnt/fv-validation" "$tag" <<'PYEOF'
import hashlib, os, sys
from pathlib import Path

root = Path(sys.argv[1])
tag = sys.argv[2]
(root / "canary.txt").write_text(f"AURORA-FV-LUKS-CANARY-PLAINTEXT-MARKER-{tag}\n", encoding="utf-8")
for idx in range(4):
    p = root / f"blob-{idx}.bin"
    h = hashlib.sha256(f"{tag}-{idx}".encode()).digest()
    chunk = (h * 32768)  # 1 MiB deterministic block
    with open(p, "wb") as f:
        for blk in range(16):
            f.write(hashlib.sha256(chunk[:64] + blk.to_bytes(4, "little")).digest() * 32768)
PYEOF
	(cd "$mnt/fv-validation" && sha256sum canary.txt blob-*.bin >"$manifest")
	sync
}

verify_raw_no_plaintext_leak() {
	local raw_dev="$1"
	local canary="AURORA-FV-LUKS-CANARY-PLAINTEXT-MARKER-"
	python3 - "$raw_dev" "$canary" <<'PYEOF'
import sys
path, marker = sys.argv[1], sys.argv[2].encode()
btrfs_magic = b"_BHRfS_M"
# Scan first 128 MiB of the volume (covers LUKS header + Btrfs superblock at 64 KiB + data blocks).
limit = 128 * 1024 * 1024
scanned = 0
chunk_size = 4 * 1024 * 1024
overlap = 64
prev = b""
with open(path, "rb") as f:
    while scanned < limit:
        buf = f.read(chunk_size)
        if not buf:
            break
        window = prev + buf
        if marker in window:
            sys.stderr.write(f"[fv-luks-validate] ERROR: plaintext canary leaked on raw device {path}!\n")
            sys.exit(1)
        if btrfs_magic in window:
            sys.stderr.write(f"[fv-luks-validate] ERROR: unencrypted Btrfs magic '_BHRfS_M' leaked on raw device {path}!\n")
            sys.exit(1)
        prev = buf[-overlap:]
        scanned += len(buf)
PYEOF
}

phase_setup() {
	require_root
	mkdir -p "$REPORT_DIR" "$STATE_DIR"
	chmod 700 "$STATE_DIR"

	local target_dev=""
	local volume_kind=""
	if [ "$MODE" = "ans-partition" ] || [ "$MODE" = "both" ]; then
		assert_safe_scratch_device "$DEVICE" 1
		target_dev="$(readlink -f "$DEVICE")"
		volume_kind="ans"
	else
		LOOP_FILE="${LOOP_FILE:-${STATE_DIR}/sw-luks-validation.img}"
		volume_kind="sw"
	fi

	if [ "$DRY_RUN" -eq 1 ]; then
		log "[DRY-RUN] Would format ($volume_kind), enroll SEP verified-boot + recovery key, format Btrfs 16K/16K/xxhash, write 64 MiB deterministic payload, check 0 plaintext leaks, save state in $STATE_DIR"
		return 0
	fi

	snapshot_xart "${STATE_DIR}/xart-before-setup.txt"

	local pass_file="${STATE_DIR}/passphrase.key"
	local rk_file="${STATE_DIR}/recovery.key"
	local manifest="${STATE_DIR}/payload.sha256"
	printf 'aurora-fv-validation-pass-%s' "$(head -c 16 /dev/urandom | od -An -tx1 | tr -d ' \n')" >"$pass_file"
	chmod 600 "$pass_file"

	if [ "$volume_kind" = "sw" ]; then
		truncate -s "${LOOP_SIZE_MIB}M" "$LOOP_FILE"
		ACTIVE_LOOP="$(losetup --find --show "$LOOP_FILE")"
		target_dev="$ACTIVE_LOOP"
		cryptsetup luksFormat --type luks2 --batch-mode --sector-size 4096 \
			--cipher aes-xts-plain64 --key-size 512 --key-file "$pass_file" "$target_dev"
	else
		"$LUKS_BIN" format --experimental --yes --wipe --key-file "$pass_file" "$target_dev"
	fi

	local enroll_out
	enroll_out="$("$LUKS_BIN" enroll --recovery-key --key-file "$pass_file" "$target_dev")"
	printf '%s' "$enroll_out" >"$rk_file"
	chmod 600 "$rk_file"

	local mapper="fv_val_test"
	ACTIVE_MAPPER="$mapper"
	local autounlock_immediate="yes"
	if ! "$LUKS_BIN" open --no-fallback "$target_dev" "$mapper" 2>"${REPORT_DIR}/setup-open.err"; then
		if grep -q "latched locked until reboot" "${REPORT_DIR}/setup-open.err"; then
			autounlock_immediate="latched_until_reboot"
			"$LUKS_BIN" open --key-file "$pass_file" "$target_dev" "$mapper"
		else
			cat "${REPORT_DIR}/setup-open.err" >&2
			die "setup open failed unexpectedly"
		fi
	fi

	mkfs.btrfs -f -s 16384 -n 16384 --csum xxhash "/dev/mapper/$mapper" >/dev/null
	local mnt
	mnt="$(mktemp -d /tmp/fv-val-mnt.XXXXXX)"
	ACTIVE_MNT="$mnt"
	mount -o compress=zstd:1,noatime "/dev/mapper/$mapper" "$mnt"
	write_payload_and_manifest "$mnt" "$manifest" "setup"
	umount "$mnt"
	rmdir "$mnt"
	ACTIVE_MNT=""

	"$LUKS_BIN" close "$mapper"
	ACTIVE_MAPPER=""

	verify_raw_no_plaintext_leak "$target_dev"
	log "Zero plaintext / Btrfs superblock leaks verified on raw backing device"

	local uuid
	uuid="$(blkid -s UUID -o value "$target_dev" 2>/dev/null || true)"
	if [ -n "$ACTIVE_LOOP" ]; then
		losetup -d "$ACTIVE_LOOP"
		ACTIVE_LOOP=""
		target_dev="$LOOP_FILE"
	fi

	snapshot_xart "${STATE_DIR}/xart-after-setup.txt"

	python3 - "$STATE_DIR/state.json" "$REPORT_DIR/setup.json" "$volume_kind" \
		"$target_dev" "$uuid" "$pass_file" "$rk_file" "$manifest" \
		"$autounlock_immediate" <<'PYEOF'
import datetime, json, sys
from pathlib import Path
(state_p, report_p, kind, dev, uuid, pf, rf, mf, auto_imm) = sys.argv[1:10]
doc = {
    "phase": "setup",
    "passed": True,
    "timestamp_utc": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
    "volume_kind": kind,
    "target": dev,
    "uuid": uuid,
    "pass_file": pf,
    "recovery_key_file": rf,
    "manifest_file": mf,
    "autounlock_immediate": auto_imm,
    "plaintext_leak_check": "PASS (0 leaks)",
}
Path(state_p).write_text(json.dumps(doc, indent=2) + "\n", encoding="utf-8")
Path(report_p).write_text(json.dumps(doc, indent=2) + "\n", encoding="utf-8")
PYEOF
	log "Setup complete! State saved in $STATE_DIR/state.json"
}

attach_state_target() {
	local target="$1"
	if [ -b "$target" ]; then
		printf '%s\n' "$target"
	elif [ -f "$target" ]; then
		ACTIVE_LOOP="$(losetup --find --show "$target")"
		printf '%s\n' "$ACTIVE_LOOP"
	else
		die "state target '$target' no longer exists"
	fi
}

phase_verify_boot() {
	require_root
	mkdir -p "$REPORT_DIR"
	[ -r "${STATE_DIR}/state.json" ] || die "missing ${STATE_DIR}/state.json (run --phase setup first)"

	local target volume_kind manifest
	target="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["target"])' "${STATE_DIR}/state.json")"
	volume_kind="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["volume_kind"])' "${STATE_DIR}/state.json")"
	manifest="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["manifest_file"])' "${STATE_DIR}/state.json")"

	if [ "$DRY_RUN" -eq 1 ]; then
		log "[DRY-RUN] Would verify $BOOT_KIND auto-unlock (--no-fallback), drop_caches, btrfs scrub, SHA-256 manifest, dmesg crypto errors, and 0 xART writes on $target"
		return 0
	fi

	local xart_before="${REPORT_DIR}/xart-before-${BOOT_KIND}.txt"
	local xart_after="${REPORT_DIR}/xart-after-${BOOT_KIND}.txt"
	local xart_diff="${REPORT_DIR}/xart-diff-${BOOT_KIND}.json"
	snapshot_xart "$xart_before"

	local dev
	dev="$(attach_state_target "$target")"
	local policy_status
	policy_status="$("$LUKS_BIN" policy-status "$dev" 2>&1 || true)"

	local mapper="fv_val_boot"
	ACTIVE_MAPPER="$mapper"
	local passed="true"
	local note="auto-unlock + btrfs scrub + sha256 + 0 xART writes OK"

	if ! "$LUKS_BIN" open --no-fallback "$dev" "$mapper" 2>"${REPORT_DIR}/boot-${BOOT_KIND}.err"; then
		passed="false"
		note="auto-unlock --no-fallback failed: $(tr '\n' ' ' <"${REPORT_DIR}/boot-${BOOT_KIND}.err")"
	else
		local mnt
		mnt="$(mktemp -d /tmp/fv-val-boot.XXXXXX)"
		ACTIVE_MNT="$mnt"
		mount -o ro,noatime "/dev/mapper/$mapper" "$mnt"
		echo 3 >/proc/sys/vm/drop_caches
		if ! btrfs scrub start -B -R "$mnt" >"${REPORT_DIR}/scrub-${BOOT_KIND}.log" 2>&1; then
			passed="false"
			note="btrfs scrub reported errors"
		fi
		if ! (cd "$mnt/fv-validation" && sha256sum -c "$manifest" >"${REPORT_DIR}/sha256-${BOOT_KIND}.log" 2>&1); then
			passed="false"
			note="SHA-256 verification failed after $BOOT_KIND"
		fi
		umount "$mnt"
		rmdir "$mnt"
		ACTIVE_MNT=""
		"$LUKS_BIN" close "$mapper"
		ACTIVE_MAPPER=""
	fi

	if [ -n "$ACTIVE_LOOP" ]; then
		losetup -d "$ACTIVE_LOOP"
		ACTIVE_LOOP=""
	fi

	snapshot_xart "$xart_after"
	local xart_clean="true"
	if ! python3 "$REPORT_HELPER" diff-xart --before "$xart_before" --after "$xart_after" --out "$xart_diff"; then
		xart_clean="false"
		passed="false"
		note="UNEXPECTED xART mutation detected during $BOOT_KIND unlock!"
	fi

	local dmesg_errs
	dmesg_errs="$(dmesg -T 2>/dev/null | grep -iE 'dm-inlinecrypt|apple-sep-ans|blk-crypto|BTRFS error|I/O error' | tail -n 20 || true)"

	python3 - "${REPORT_DIR}/verify-boot-${BOOT_KIND}.json" "$BOOT_KIND" "$volume_kind" \
		"$passed" "$xart_clean" "$note" "$policy_status" "$dmesg_errs" <<'PYEOF'
import datetime, json, sys
from pathlib import Path
out_p, kind, vkind, passed, xart_clean, note, pstat, derr = sys.argv[1:9]
doc = {
    "phase": "verify-boot",
    "boot_kind": kind,
    "volume_kind": vkind,
    "passed": passed == "true",
    "xart_zero_mutations": xart_clean == "true",
    "note": note,
    "timestamp_utc": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
    "policy_status": pstat,
    "dmesg_error_tail": derr,
}
Path(out_p).write_text(json.dumps(doc, indent=2) + "\n", encoding="utf-8")
PYEOF
	log "verify-boot ($BOOT_KIND) finished: passed=$passed ($note)"
	[ "$passed" = "true" ] || exit 1
}

phase_sleep() {
	require_root
	mkdir -p "$REPORT_DIR"
	[ -r "${STATE_DIR}/state.json" ] || die "missing ${STATE_DIR}/state.json (run --phase setup first)"

	local target volume_kind manifest pass_file
	target="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["target"])' "${STATE_DIR}/state.json")"
	volume_kind="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["volume_kind"])' "${STATE_DIR}/state.json")"
	manifest="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["manifest_file"])' "${STATE_DIR}/state.json")"
	pass_file="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["pass_file"])' "${STATE_DIR}/state.json")"

	if [ "$DRY_RUN" -eq 1 ]; then
		log "[DRY-RUN] Would run $SLEEP_CYCLES suspend/resume cycles (${SLEEP_SECONDS}s each) with live mounted $volume_kind volume, drop_caches, post-resume write + btrfs scrub + SHA-256 + 0 xART check"
		return 0
	fi

	local xart_before="${REPORT_DIR}/xart-before-sleep.txt"
	local xart_after="${REPORT_DIR}/xart-after-sleep.txt"
	local xart_diff="${REPORT_DIR}/xart-diff-sleep.json"
	snapshot_xart "$xart_before"

	local dev
	dev="$(attach_state_target "$target")"
	local mapper="fv_val_sleep"
	ACTIVE_MAPPER="$mapper"
	if ! "$LUKS_BIN" open --no-fallback "$dev" "$mapper" 2>/dev/null; then
		"$LUKS_BIN" open --key-file "$pass_file" "$dev" "$mapper"
	fi

	local mnt
	mnt="$(mktemp -d /tmp/fv-val-sleep.XXXXXX)"
	ACTIVE_MNT="$mnt"
	mount -o compress=zstd:1,noatime "/dev/mapper/$mapper" "$mnt"

	local mem_sleep
	mem_sleep="$(cat /sys/power/mem_sleep 2>/dev/null || echo unknown)"
	local passed="true"
	local completed=0
	local note="all $SLEEP_CYCLES sleep cycles survived with intact crypto keyslot + scrub + sha256"

	local c
	for c in $(seq 1 "$SLEEP_CYCLES"); do
		log "Sleep cycle $c/$SLEEP_CYCLES (mem_sleep=$mem_sleep)..."
		sync
		if [ "$MANUAL_WAKE" -eq 1 ]; then
			log "Suspending now; press power button / keyboard to wake..."
			echo mem >/sys/power/state
		else
			rtcwake -m mem -s "$SLEEP_SECONDS"
		fi
		sleep 2
		echo 3 >/proc/sys/vm/drop_caches

		# 1. Verify pre-sleep data survives cache drop (proves read crypto keyslot intact).
		if ! (cd "$mnt/fv-validation" && sha256sum -c "$manifest" >/dev/null 2>&1); then
			passed="false"
			note="pre-sleep SHA-256 mismatch after sleep cycle $c"
			break
		fi

		# 2. Write a fresh 16 MiB post-sleep blob, drop caches, verify read-back (proves write+read keyslot intact).
		dd if=/dev/urandom of="$mnt/fv-validation/post-sleep-${c}.bin" bs=1M count=16 status=none
		sync
		local post_sha
		post_sha="$(sha256sum "$mnt/fv-validation/post-sleep-${c}.bin" | awk '{print $1}')"
		echo 3 >/proc/sys/vm/drop_caches
		local verify_sha
		verify_sha="$(sha256sum "$mnt/fv-validation/post-sleep-${c}.bin" | awk '{print $1}')"
		if [ "$post_sha" != "$verify_sha" ]; then
			passed="false"
			note="post-sleep write/readback SHA-256 mismatch on cycle $c"
			break
		fi
		rm -f "$mnt/fv-validation/post-sleep-${c}.bin"
		sync

		# 3. Full Btrfs scrub.
		if ! btrfs scrub start -B -R "$mnt" >"${REPORT_DIR}/scrub-sleep-${c}.log" 2>&1; then
			passed="false"
			note="btrfs scrub failed on sleep cycle $c"
			break
		fi
		completed="$c"
	done

	umount "$mnt"
	rmdir "$mnt"
	ACTIVE_MNT=""
	"$LUKS_BIN" close "$mapper"
	ACTIVE_MAPPER=""
	if [ -n "$ACTIVE_LOOP" ]; then
		losetup -d "$ACTIVE_LOOP"
		ACTIVE_LOOP=""
	fi

	snapshot_xart "$xart_after"
	local xart_clean="true"
	if ! python3 "$REPORT_HELPER" diff-xart --before "$xart_before" --after "$xart_after" --out "$xart_diff"; then
		xart_clean="false"
		passed="false"
		note="UNEXPECTED xART mutation detected across sleep cycles!"
	fi

	python3 - "${REPORT_DIR}/sleep.json" "$volume_kind" "$mem_sleep" "$SLEEP_CYCLES" \
		"$completed" "$passed" "$xart_clean" "$note" <<'PYEOF'
import datetime, json, sys
from pathlib import Path
out_p, vkind, ms, req, comp, passed, xc, note = sys.argv[1:9]
doc = {
    "phase": "sleep",
    "volume_kind": vkind,
    "mem_sleep": ms,
    "cycles_requested": int(req),
    "cycles_completed": int(comp),
    "passed": passed == "true",
    "xart_zero_mutations": xc == "true",
    "note": note,
    "timestamp_utc": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
}
Path(out_p).write_text(json.dumps(doc, indent=2) + "\n", encoding="utf-8")
PYEOF
	log "Sleep survival finished: passed=$passed ($completed/$SLEEP_CYCLES cycles, $note)"
	[ "$passed" = "true" ] || exit 1
}

phase_tamper() {
	require_root
	mkdir -p "$REPORT_DIR"

	if [ "$DRY_RUN" -eq 1 ]; then
		log "[DRY-RUN] Would run negative tamper-refusal tests (mismatched policy token -> exit 4, PIN missing/wrong -> exit 4, passphrase & recovery fallback -> exit 0)"
		return 0
	fi

	local checks_dir
	checks_dir="$(mktemp -d /tmp/fv-val-tamper.XXXXXX)"
	local results_json="${REPORT_DIR}/tamper.json"
	local passed="true"
	local note=""

	if [ "$EXPECT_TAMPERED_BOOT" -eq 1 ]; then
		[ -r "${STATE_DIR}/state.json" ] || die "missing ${STATE_DIR}/state.json for --expect-tampered-boot"
		local target pass_file rk_file manifest
		target="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["target"])' "${STATE_DIR}/state.json")"
		pass_file="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["pass_file"])' "${STATE_DIR}/state.json")"
		rk_file="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["recovery_key_file"])' "${STATE_DIR}/state.json")"
		manifest="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["manifest_file"])' "${STATE_DIR}/state.json")"
		local dev
		dev="$(attach_state_target "$target")"

		local rc=0
		"$LUKS_BIN" open --no-fallback --no-prompt --test "$dev" >"${checks_dir}/tamper.out" 2>&1 || rc=$?
		if [ "$rc" -ne 4 ]; then
			passed="false"
			note="CRITICAL: tampered boot did NOT fail closed with exit 4 (got rc=$rc)"
		else
			# Verify passphrase and recovery key both unlock cleanly.
			"$LUKS_BIN" open --test --key-file "$pass_file" "$dev"
			"$LUKS_BIN" open --test --key-file "$rk_file" "$dev"
			local mapper="fv_val_tamper_rec"
			ACTIVE_MAPPER="$mapper"
			"$LUKS_BIN" open --key-file "$rk_file" "$dev" "$mapper"
			local mnt="${checks_dir}/mnt"
			mkdir -p "$mnt"
			ACTIVE_MNT="$mnt"
			mount -o ro "/dev/mapper/$mapper" "$mnt"
			(cd "$mnt/fv-validation" && sha256sum -c "$manifest" >/dev/null)
			umount "$mnt"
			ACTIVE_MNT=""
			"$LUKS_BIN" close "$mapper"
			ACTIVE_MAPPER=""
			note="real tampered boot refused with exit 4; passphrase + recovery key unlocked and verified SHA-256"
		fi
		if [ -n "$ACTIVE_LOOP" ]; then
			losetup -d "$ACTIVE_LOOP"
			ACTIVE_LOOP=""
		fi
		python3 - "$results_json" "$passed" "$rc" "$note" "${checks_dir}/tamper.out" <<'PYEOF'
import datetime, json, sys
from pathlib import Path
out_p, passed, rc, note, log_p = sys.argv[1:6]
doc = {
    "phase": "tamper",
    "mode": "real_tampered_boot",
    "passed": passed == "true",
    "no_fallback_exit_code": int(rc),
    "note": note,
    "output": Path(log_p).read_text(encoding="utf-8", errors="replace"),
    "timestamp_utc": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
}
Path(out_p).write_text(json.dumps(doc, indent=2) + "\n", encoding="utf-8")
PYEOF
		rm -rf "$checks_dir"
		log "Real tampered-boot check finished: passed=$passed ($note)"
		[ "$passed" = "true" ] || exit 1
		return 0
	fi

	# Non-destructive scratch negative-policy tests on a temporary 64 MiB LUKS2 file.
	local img="${checks_dir}/scratch.img"
	local pf="${checks_dir}/pass"
	local pin_ok="${checks_dir}/pin_ok"
	local pin_bad="${checks_dir}/pin_bad"
	printf 'tamper-test-passphrase-1234' >"$pf"
	printf '246810' >"$pin_ok"
	printf '000000' >"$pin_bad"
	truncate -s 64M "$img"
	cryptsetup luksFormat --type luks2 --batch-mode --sector-size 4096 \
		--cipher aes-xts-plain64 --key-size 512 --pbkdf pbkdf2 \
		--pbkdf-force-iterations 1000 --key-file "$pf" "$img"

	local rk
	rk="$("$LUKS_BIN" recovery-key --pbkdf2-iterations 1000 --key-file "$pf" "$img")"
	local rkf="${checks_dir}/rk"
	printf '%s' "$rk" >"$rkf"

	# Check whether boot latch is already locked.
	local latched=0
	if "$LUKS_BIN" policy-status 2>/dev/null | grep -q "latched locked until reboot"; then
		latched=1
	fi

	# Test 1: Unenrolled volume refuses --no-fallback with exit 4, accepts passphrase + recovery key.
	local rc_unenrolled=0
	"$LUKS_BIN" open --no-fallback --no-prompt --test "$img" 2>/dev/null || rc_unenrolled=$?
	"$LUKS_BIN" open --test --key-file "$pf" "$img"
	"$LUKS_BIN" open --test --key-file "$rkf" "$img"

	# Test 2: PIN-gated token: missing PIN -> exit 4, wrong PIN -> exit 4, right PIN -> exit 0 (if unlatched).
	"$LUKS_BIN" enroll --pin-file "$pin_ok" --key-file "$pf" "$img" >/dev/null 2>&1
	local rc_nopin=0 rc_badpin=0 rc_goodpin=0
	"$LUKS_BIN" open --no-fallback --no-prompt --test "$img" 2>"${checks_dir}/nopin.err" || rc_nopin=$?
	"$LUKS_BIN" open --no-fallback --no-prompt --pin-file "$pin_bad" --test "$img" 2>"${checks_dir}/badpin.err" || rc_badpin=$?
	if [ "$latched" -eq 0 ]; then
		"$LUKS_BIN" open --no-fallback --no-prompt --pin-file "$pin_ok" --test "$img" || rc_goodpin=$?
	else
		rc_goodpin=4
	fi

	# Test 3: Tampered policy token (only when direct kernel/initramfs/cmdline/uki prediction is supported).
	local rc_tamper_pred="skipped_uboot_or_latched"
	if [ "$latched" -eq 0 ]; then
		local pstat
		pstat="$("$LUKS_BIN" policy-status 2>&1 || true)"
		local pred_flag=""
		if printf '%s' "$pstat" | grep -qE 'esp-kernel|vmlinuz|linux'; then
			pred_flag="--predict-kernel"
		elif printf '%s' "$pstat" | grep -q 'cmdline'; then
			pred_flag="--predict-cmdline"
		fi
		if [ -n "$pred_flag" ]; then
			local img2="${checks_dir}/tamper-pred.img"
			cp "$img" "$img2"
			"$LUKS_BIN" unenroll --all "$img2" >/dev/null 2>&1 || true
			local bad_val="sha384:$(python3 -c 'print("de"*48)')"
			[ "$pred_flag" = "--predict-cmdline" ] && bad_val="tampered-cmdline-must-not-match"
			if "$LUKS_BIN" enroll "$pred_flag" "$bad_val" --key-file "$pf" "$img2" >/dev/null 2>&1; then
				local rc_tp=0
				"$LUKS_BIN" open --no-fallback --no-prompt --test "$img2" 2>"${checks_dir}/pred.err" || rc_tp=$?
				rc_tamper_pred="$rc_tp"
				"$LUKS_BIN" open --test --key-file "$pf" "$img2"
				"$LUKS_BIN" open --test --key-file "$rkf" "$img2"
			fi
		fi
	fi

	# Optional Test 4: one-way lock-unseal latch (ONLY if user explicitly passed --test-latch).
	local rc_latch="skipped"
	if [ "$TEST_LATCH" -eq 1 ]; then
		"$LUKS_BIN" lock-unseal
		local rc_l=0
		"$LUKS_BIN" open --no-fallback --no-prompt --pin-file "$pin_ok" --test "$img" 2>/dev/null || rc_l=$?
		rc_latch="$rc_l"
		"$LUKS_BIN" open --test --key-file "$pf" "$img"
		"$LUKS_BIN" open --test --key-file "$rkf" "$img"
	fi

	if [ "$rc_unenrolled" -ne 4 ] || [ "$rc_nopin" -ne 4 ] || [ "$rc_badpin" -ne 4 ]; then
		passed="false"
	fi
	if [ "$latched" -eq 0 ] && [ "$rc_goodpin" -ne 0 ]; then
		passed="false"
	fi
	if [[ "$rc_tamper_pred" =~ ^[0-9]+$ ]] && [ "$rc_tamper_pred" -ne 4 ]; then
		passed="false"
	fi
	if [[ "$rc_latch" =~ ^[0-9]+$ ]] && [ "$rc_latch" -ne 4 ]; then
		passed="false"
	fi

	note="unenrolled=$rc_unenrolled, nopin=$rc_nopin, badpin=$rc_badpin, goodpin=$rc_goodpin, pred_tamper=$rc_tamper_pred, latch=$rc_latch, passphrase+recovery_fallback=OK"

	python3 - "$results_json" "$passed" "$latched" "$rc_unenrolled" "$rc_nopin" \
		"$rc_badpin" "$rc_goodpin" "$rc_tamper_pred" "$rc_latch" "$note" <<'PYEOF'
import datetime, json, sys
from pathlib import Path
out_p, passed, latched, r_un, r_np, r_bp, r_gp, r_tp, r_lt, note = sys.argv[1:11]
doc = {
    "phase": "tamper",
    "mode": "local_policy_and_fallback",
    "passed": passed == "true",
    "boot_already_latched": latched == "1",
    "checks": {
        "unenrolled_no_fallback_rc": int(r_un),
        "missing_pin_no_fallback_rc": int(r_np),
        "wrong_pin_no_fallback_rc": int(r_bp),
        "valid_pin_no_fallback_rc": int(r_gp),
        "predicted_tamper_no_fallback_rc": r_tp,
        "latch_no_fallback_rc": r_lt,
        "passphrase_fallback": "PASS",
        "recovery_key_fallback": "PASS",
    },
    "note": note,
    "timestamp_utc": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
}
Path(out_p).write_text(json.dumps(doc, indent=2) + "\n", encoding="utf-8")
PYEOF
	rm -rf "$checks_dir"
	log "Tamper & fallback verification finished: passed=$passed ($note)"
	[ "$passed" = "true" ] || exit 1
}

phase_pkg_update() {
	require_root
	mkdir -p "$REPORT_DIR"

	if [ "$DRY_RUN" -eq 1 ]; then
		log "[DRY-RUN] Would run non-destructive temp initrd build (dracut/mkinitcpio), verify bundled aurora-sep-luks + 64-aurora-sep-store.rules + blacklist apple_sep + apple_sep/ans/dm-inlinecrypt modules, and test reseal + --prune-stale on scratch image"
		return 0
	fi

	local work
	work="$(mktemp -d /tmp/fv-val-pkg.XXXXXX)"
	local initrd_tool="none"
	local initrd_check="SKIPPED"
	local initrd_missing=""
	local kver
	kver="$(uname -r)"
	local tmp_img="${work}/test-initrd.img"

	if command -v dracut >/dev/null 2>&1 && [ -x /usr/lib/dracut/modules.d/90aurora-sep-luks/module-setup.sh ]; then
		initrd_tool="dracut"
		if dracut --force --kver "$kver" --add aurora-sep-luks "$tmp_img" >"${work}/initrd.log" 2>&1; then
			local list="${work}/initrd.list"
			lsinitrd "$tmp_img" >"$list" 2>&1 || true
			for req in aurora-sep-luks 64-aurora-sep-store.rules aurora-sep-luks.conf apple_sep; do
				grep -q "$req" "$list" || initrd_missing="${initrd_missing} ${req}"
			done
			if [ -z "$initrd_missing" ]; then
				initrd_check="PASS"
			else
				initrd_check="FAIL (missing:${initrd_missing})"
			fi
		else
			initrd_check="FAIL (dracut exited non-zero)"
		fi
	elif command -v mkinitcpio >/dev/null 2>&1 && [ -r /usr/lib/initcpio/hooks/aurora-sep-luks ]; then
		initrd_tool="mkinitcpio"
		local cfg="${work}/mkinitcpio.conf"
		cat >"$cfg" <<'EOF'
MODULES=()
BINARIES=()
FILES=()
HOOKS=(base udev autodetect block aurora-sep-luks filesystems)
EOF
		if mkinitcpio -c "$cfg" -k "$kver" -g "$tmp_img" >"${work}/initrd.log" 2>&1; then
			local list="${work}/initrd.list"
			lsinitcpio "$tmp_img" >"$list" 2>&1 || true
			for req in aurora-sep-luks 64-aurora-sep-store.rules aurora-sep-luks.conf apple_sep; do
				grep -q "$req" "$list" || initrd_missing="${initrd_missing} ${req}"
			done
			if [ -z "$initrd_missing" ]; then
				initrd_check="PASS"
			else
				initrd_check="FAIL (missing:${initrd_missing})"
			fi
		else
			initrd_check="FAIL (mkinitcpio exited non-zero)"
		fi
	fi

	# Test reseal + monotonic generation + --prune-stale on an isolated scratch LUKS2 image.
	local scratch="${work}/reseal.img"
	local pf="${work}/pass"
	printf 'reseal-test-passphrase' >"$pf"
	truncate -s 64M "$scratch"
	cryptsetup luksFormat --type luks2 --batch-mode --sector-size 4096 \
		--cipher aes-xts-plain64 --key-size 512 --pbkdf pbkdf2 \
		--pbkdf-force-iterations 1000 --key-file "$pf" "$scratch"

	local reseal_check="PASS"
	"$LUKS_BIN" enroll --key-file "$pf" "$scratch" >/dev/null 2>&1 || reseal_check="FAIL (enroll)"
	if [ "$reseal_check" = "PASS" ]; then
		"$LUKS_BIN" reseal --key-file "$pf" "$scratch" >/dev/null 2>&1 || reseal_check="FAIL (reseal)"
	fi
	if [ "$reseal_check" = "PASS" ]; then
		"$LUKS_BIN" reseal --prune-stale --key-file "$pf" "$scratch" >/dev/null 2>&1 || reseal_check="FAIL (prune-stale)"
	fi

	local passed="true"
	if [[ "$initrd_check" == FAIL* ]] || [[ "$reseal_check" == FAIL* ]]; then
		passed="false"
	fi
	local note="initrd(${initrd_tool})=${initrd_check}; reseal+prune=${reseal_check}"

	python3 - "${REPORT_DIR}/pkg-update.json" "$passed" "$initrd_tool" \
		"$initrd_check" "$reseal_check" "$note" <<'PYEOF'
import datetime, json, sys
from pathlib import Path
out_p, passed, itool, ichk, rchk, note = sys.argv[1:7]
doc = {
    "phase": "pkg-update",
    "passed": passed == "true",
    "initrd_generator": itool,
    "initrd_rebuild_check": ichk,
    "reseal_workflow_check": rchk,
    "note": note,
    "timestamp_utc": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
}
Path(out_p).write_text(json.dumps(doc, indent=2) + "\n", encoding="utf-8")
PYEOF
	rm -rf "$work"
	log "Package-update / initrd / reseal check finished: passed=$passed ($note)"
	[ "$passed" = "true" ] || exit 1
}

run_one_fio_workload() {
	local mnt="$1"
	local arm="$2"
	local pass_idx="$3"
	local workload="$4"
	local rw="$5"
	local bs="$6"
	local iodepth="$7"
	local numjobs="$8"
	local ioengine="$9"
	local bench_dir="${REPORT_DIR}/bench"
	local tag="${arm}-p${pass_idx}-${workload}"
	local fio_out="${bench_dir}/fio-${tag}.json"
	local pow_out="${bench_dir}/power-${tag}.json"
	local res_out="${bench_dir}/result-${tag}.json"
	local testfile="${mnt}/fio-bench.dat"

	# Prepare file for read tests so read bandwidth reflects real NVMe/crypto data, not sparse holes.
	if [ "$rw" = "read" ] || [ "$rw" = "randread" ]; then
		if [ ! -f "$testfile" ]; then
			fio --name=prep --filename="$testfile" --size="$FIO_SIZE" \
				--rw=write --bs=1M --direct=1 --ioengine="$ioengine" --iodepth=32 \
				--numjobs=1 >/dev/null
			sync
		fi
		echo 3 >/proc/sys/vm/drop_caches
	else
		rm -f "$testfile"
		sync
	fi

	log "  Running arm=$arm pass=$pass_idx workload=$workload (rw=$rw bs=$bs qd=$iodepth jobs=$numjobs eng=$ioengine)..."
	fio --name="$workload" \
		--filename="$testfile" \
		--size="$FIO_SIZE" \
		--rw="$rw" \
		--bs="$bs" \
		--direct=1 \
		--ioengine="$ioengine" \
		--iodepth="$iodepth" \
		--numjobs="$numjobs" \
		--time_based \
		--ramp_time="$FIO_RAMP" \
		--runtime="$FIO_RUNTIME" \
		--randrepeat=0 \
		--group_reporting \
		--output-format=json \
		--output="$fio_out" >/dev/null &
	local fio_pid=$!

	python3 "$REPORT_HELPER" sample-power \
		--interval 0.25 \
		--ramp "$FIO_RAMP" \
		--pid "$fio_pid" \
		--out "$pow_out" &
	POWER_PID=$!

	wait "$fio_pid"
	wait "$POWER_PID" || true
	POWER_PID=""

	python3 "$REPORT_HELPER" parse-fio \
		--fio-json "$fio_out" \
		--power-json "$pow_out" \
		--idle-json "${bench_dir}/idle.json" \
		--workload "$workload" \
		--arm "$arm" \
		--pass-index "$pass_idx" \
		--out "$res_out"
}

phase_bench() {
	require_root
	assert_safe_scratch_device "$DEVICE" 1
	local dev
	dev="$(readlink -f "$DEVICE")"

	local ioengine
	ioengine="$(detect_fio_engine)"
	[ "$ioengine" != "missing" ] || die "fio is required for --phase bench"

	local arms_csv="$FIO_ARMS"
	if [ "$USE_ABBA" -eq 1 ]; then
		arms_csv="raw,ans,sw,sw,ans,raw"
	fi

	if [ "$DRY_RUN" -eq 1 ]; then
		log "[DRY-RUN] Would measure ${IDLE_SEC}s idle power baseline, then benchmark arms=[$arms_csv] on $dev (Btrfs 16K/16K/xxhash compress=${BTRFS_COMPRESS}, fio engine=${ioengine}, size=${FIO_SIZE}, ramp=${FIO_RAMP}s, runtime=${FIO_RUNTIME}s)"
		return 0
	fi

	local bench_dir="${REPORT_DIR}/bench"
	mkdir -p "$bench_dir"
	local xart_before="${REPORT_DIR}/xart-before-bench.txt"
	local xart_after="${REPORT_DIR}/xart-after-bench.txt"
	snapshot_xart "$xart_before"

	log "Sampling ${IDLE_SEC}s idle system power baseline..."
	sync
	python3 "$REPORT_HELPER" sample-power --duration "$IDLE_SEC" --interval 0.25 --out "${bench_dir}/idle.json"

	local pass_file="${bench_dir}/.bench-pass"
	printf 'aurora-bench-ephemeral-passphrase' >"$pass_file"
	chmod 600 "$pass_file"

	local IFS=','
	local pass_num=0
	local arm
	for arm in $arms_csv; do
		pass_num=$((pass_num + 1))
		log "=== Benchmark pass $pass_num: arm=$arm on $dev ==="
		blkdiscard -f "$dev" 2>/dev/null || true
		sleep 2

		local blk_target="$dev"
		local mapper=""
		case "$arm" in
		raw)
			wipefs -a "$dev" >/dev/null 2>&1 || true
			blk_target="$dev"
			;;
		ans)
			mapper="fv_bench_ans"
			ACTIVE_MAPPER="$mapper"
			"$LUKS_BIN" format --experimental --yes --wipe --pbkdf2-iterations 1000 \
				--key-file "$pass_file" "$dev" >/dev/null
			"$LUKS_BIN" open --key-file "$pass_file" "$dev" "$mapper" >/dev/null
			blk_target="/dev/mapper/$mapper"
			;;
		sw)
			mapper="fv_bench_sw"
			ACTIVE_MAPPER="$mapper"
			cryptsetup luksFormat --type luks2 --batch-mode --sector-size 4096 \
				--cipher aes-xts-plain64 --key-size 512 --pbkdf pbkdf2 \
				--pbkdf-force-iterations 1000 --key-file "$pass_file" "$dev" >/dev/null
			cryptsetup open --key-file "$pass_file" "$dev" "$mapper" >/dev/null
			blk_target="/dev/mapper/$mapper"
			;;
		*)
			die "unknown benchmark arm '$arm' (expected raw, ans, or sw)"
			;;
		esac

		mkfs.btrfs -f -s 16384 -n 16384 --csum xxhash "$blk_target" >/dev/null
		local mnt
		mnt="$(mktemp -d /tmp/fv-bench-mnt.XXXXXX)"
		ACTIVE_MNT="$mnt"
		local mnt_opts="noatime"
		[ "$BTRFS_COMPRESS" != "none" ] && mnt_opts="noatime,compress=${BTRFS_COMPRESS}"
		mount -o "$mnt_opts" "$blk_target" "$mnt"

		# Sequential 1M Write -> Sequential 1M Read -> Random 4K Write -> Random 4K Read
		run_one_fio_workload "$mnt" "$arm" "$pass_num" "seq_write_1m" "write" "1M" 32 1 "$ioengine"
		run_one_fio_workload "$mnt" "$arm" "$pass_num" "seq_read_1m" "read" "1M" 32 1 "$ioengine"
		run_one_fio_workload "$mnt" "$arm" "$pass_num" "rand_write_4k" "randwrite" "4k" 32 4 "$ioengine"
		run_one_fio_workload "$mnt" "$arm" "$pass_num" "rand_read_4k" "randread" "4k" 32 4 "$ioengine"

		rm -f "$mnt/fio-bench.dat"
		sync
		umount "$mnt"
		rmdir "$mnt"
		ACTIVE_MNT=""
		if [ -n "$mapper" ]; then
			if [ "$arm" = "ans" ]; then
				"$LUKS_BIN" close "$mapper"
			else
				cryptsetup close "$mapper"
			fi
			ACTIVE_MAPPER=""
		fi

		if [ "$COOLDOWN_SEC" -gt 0 ]; then
			log "Cooling down ${COOLDOWN_SEC}s before next arm..."
			sleep "$COOLDOWN_SEC"
		fi
	done

	rm -f "$pass_file"
	snapshot_xart "$xart_after"
	python3 "$REPORT_HELPER" diff-xart --before "$xart_before" --after "$xart_after" \
		--out "${REPORT_DIR}/xart-diff-bench.json" || true
	log "Benchmark suite complete -> $bench_dir"
}

phase_report() {
	mkdir -p "$REPORT_DIR"
	local host_slug
	host_slug="$(hostname -s 2>/dev/null | tr -cd 'a-zA-Z0-9_-' || echo mac)"
	local out_json="${REPORT_DIR}/report-${host_slug}.json"
	local out_md="${REPORT_DIR}/report-${host_slug}.md"
	python3 "$REPORT_HELPER" summarize \
		--report-dir "$REPORT_DIR" \
		--out-json "$out_json" \
		--out-md "$out_md"
	log "Wrote structured report:"
	log "  JSON:     $out_json"
	log "  Markdown: $out_md"
}

phase_cleanup() {
	require_root
	if [ "$DRY_RUN" -eq 1 ]; then
		log "[DRY-RUN] Would close test mappers and remove scratch state in $STATE_DIR"
		return 0
	fi
	local m
	for m in fv_val_test fv_val_boot fv_val_sleep fv_val_tamper_rec fv_bench_ans fv_bench_sw; do
		if [ -e "/dev/mapper/$m" ]; then
			"$LUKS_BIN" close "$m" 2>/dev/null || cryptsetup close "$m" 2>/dev/null || true
		fi
	done
	if [ -d "$STATE_DIR" ]; then
		rm -rf "$STATE_DIR"
	fi
	log "Cleanup complete."
}

while [ "$#" -gt 0 ]; do
	case "$1" in
	--phase) PHASE="$2"; shift 2 ;;
	--mode) MODE="$2"; shift 2 ;;
	--device) DEVICE="$2"; shift 2 ;;
	--i-understand-scratch-target) CONFIRM_SCRATCH=1; shift ;;
	--confirm-macos-fv-off) CONFIRM_FV_OFF=1; shift ;;
	--take-xart-backup) XART_BACKUP_DIR="$2"; shift 2 ;;
	--xart-inspect) XART_INSPECT="$2"; shift 2 ;;
	--loop-file) LOOP_FILE="$2"; shift 2 ;;
	--loop-size-mib) LOOP_SIZE_MIB="$2"; shift 2 ;;
	--report-dir) REPORT_DIR="$2"; shift 2 ;;
	--state-dir) STATE_DIR="$2"; shift 2 ;;
	--boot-kind) BOOT_KIND="$2"; shift 2 ;;
	--sleep-seconds) SLEEP_SECONDS="$2"; shift 2 ;;
	--sleep-cycles) SLEEP_CYCLES="$2"; shift 2 ;;
	--manual-wake) MANUAL_WAKE=1; shift ;;
	--expect-tampered-boot) EXPECT_TAMPERED_BOOT=1; shift ;;
	--test-latch) TEST_LATCH=1; shift ;;
	--fio-runtime) FIO_RUNTIME="$2"; shift 2 ;;
	--fio-ramp) FIO_RAMP="$2"; shift 2 ;;
	--fio-size) FIO_SIZE="$2"; shift 2 ;;
	--arms) FIO_ARMS="$2"; shift 2 ;;
	--abba) USE_ABBA=1; shift ;;
	--cooldown) COOLDOWN_SEC="$2"; shift 2 ;;
	--idle-seconds) IDLE_SEC="$2"; shift 2 ;;
	--btrfs-compress) BTRFS_COMPRESS="$2"; shift 2 ;;
	--max-scratch-gib) MAX_SCRATCH_GIB="$2"; shift 2 ;;
	--dry-run) DRY_RUN=1; shift ;;
	-h|--help) usage; exit 0 ;;
	*) die "unknown option: $1 (see --help)" ;;
	esac
done

[ -n "$PHASE" ] || { usage >&2; exit 2; }

case "$PHASE" in
preflight)   phase_preflight ;;
setup)       phase_setup ;;
verify-boot) phase_verify_boot ;;
sleep)       phase_sleep ;;
tamper)      phase_tamper ;;
pkg-update)  phase_pkg_update ;;
bench)       phase_bench ;;
report)      phase_report ;;
cleanup)     phase_cleanup ;;
*)           die "unknown phase '$PHASE' (see --help)" ;;
esac
