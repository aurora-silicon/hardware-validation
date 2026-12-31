#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-2.0-only
# Multi-Mac validation harness for FileVault-in-LUKS
# (SEP ANS dm-inlinecrypt + Native SEP Verified-Boot LUKS2 autounlock).
#
# Covers all four validation criteria:
#   (a) Auto-unlock across reboot, cold start, and deep sleep / S2Idle
#   (b) Strict fail-closed refusal on modified kernel/loader/boot policy
#       with clean passphrase and offline recovery-key fallback
#   (c) Surviving package-manager kernel updates (initrd rebuild, reseal,
#       aurora-sep-userspace coexistence)
#   (d) Matched sequential + random fio throughput AND system power (W)
#       vs SW LUKS2 (aes-xts-plain64) using Btrfs on the same Mac.

set -euo pipefail
umask 077
export PYTHONDONTWRITEBYTECODE=1

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
REPORT_HELPER="${SCRIPT_DIR}/fv_luks_report.py"
MANIFEST_FILE="${SCRIPT_DIR}/STACK_MANIFEST.json"

PHASE=""
MODE=""
DEVICE=""
LOOP_FILE=""
LOOP_SIZE_MIB=4096
REPORT_DIR="./fv-luks-report-$(hostname -s 2>/dev/null || echo mac)"
STATE_DIR="/var/lib/aurora-fv-luks-validate"
DRY_RUN=0
CONFIRM_SCRATCH=0
CONFIRM_FV_OFF=0
CONFIRM_CREATE_ANS=0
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
FIO_SIZE="1G"
FIO_ARMS=""
USE_ABBA=0
COOLDOWN_SEC=10
IDLE_SEC=15
BTRFS_COMPRESS="none"
LUKS_BIN="${AURORA_SEP_LUKS_BIN:-aurora-sep-luks}"

SYS_ROOT=/sys
SEP_DATA=/var/lib
PROC_ROOT=/proc
ACTIVE_WORK=""
ATTACHED_DEV=""
ACTIVE_MNT=""
ACTIVE_MAPPER=""
MAPPER_TOOL="$LUKS_BIN"
ACTIVE_LOOP=""
POWER_PID=""

usage() {
	cat <<'EOF'
Usage: fv-luks-validate.sh --phase <phase> [options]

Phases:
  preflight     Read-only hardware, firmware, SEP, NVMe crypto, hwmon & xART check
  setup         Format + enroll a new test volume & write SHA-256 payload
  verify-boot   Verify auto-unlock, btrfs scrub, SHA-256 & 0 xART writes after reboot/cold boot
  sleep         Verify ANS/SW keyslot survival across S2Idle/deep sleep cycles + scrub
  tamper        Verify strict fail-closed refusal (exit 4) + passphrase/recovery fallback
  pkg-update    Verify dracut/mkinitcpio non-destructive initrd build, coexistence & reseal
  bench         Matched Raw vs ANS vs SW LUKS2 fio throughput + macsmc-hwmon power (W)
  report        Aggregate all phase JSONs into structured JSON + Markdown report
  cleanup       Remove only files in a kit-owned state directory

Options:
  --mode <sw-loop|ans-partition|both>   Test mode (default: sw-loop)
  --device <path>                       Blank GPT partition labeled fv-luks-scratch (/dev/nvme0n1pX)
  --i-understand-scratch-target         Required acknowledgement before formatting --device
  --confirm-macos-fv-off                Acknowledge macOS FileVault is OFF (fdesetup status)
  --confirm-create-ans-key              Allow permanent SEP ANS key creation in Stage 2 setup only
  --take-xart-backup <dir>              Take dd+cmp verified iBootSystemContainer backup
  --xart-inspect <path>                 Path to apfs-xart-inspect.py (auto-detected if present)
  --loop-file <path>                    Persistent loopback image path for sw-loop mode
  --loop-size-mib <MiB>                 Loopback image size in MiB (default: 4096)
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
  --fio-size <size>                     fio test file size on Btrfs (default: 1G)
  --arms <csv>                          Benchmark arm order (default: raw,sw or raw,ans,sw)
  --abba                                Run forward and reverse (omit ans in Stage 1)
  --cooldown <sec>                      Cooldown seconds between benchmark arms (default: 10)
  --idle-seconds <sec>                  Idle power baseline sample duration (default: 15)
  --btrfs-compress <none|zstd:1>        Btrfs mount compression for bench (default: none)
  --max-scratch-gib <GiB>               Safety cap for scratch partition size (default: 128)
  --dry-run                             Preview phase without writing files or running workloads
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

set_mapper_tool() {
	if [[ $1 == ans ]]; then
		MAPPER_TOOL="$LUKS_BIN"
	else
		MAPPER_TOOL=cryptsetup
	fi
}

detach_loop() {
	if [[ -n $ACTIVE_LOOP ]]; then
		losetup -d "$ACTIVE_LOOP" || return 1
		ACTIVE_LOOP=""
	fi
}

cleanup_on_exit() {
	local rc=$?
	trap - EXIT
	set +e
	if [[ -n $POWER_PID ]]; then
		kill -TERM "$POWER_PID" 2>/dev/null
		wait "$POWER_PID" 2>/dev/null
	fi
	if [[ -n $ACTIVE_MNT ]]; then
		if mountpoint -q "$ACTIVE_MNT"; then
			umount "$ACTIVE_MNT" || rc=1
		fi
		rmdir -- "$ACTIVE_MNT" || rc=1
	fi
	if [[ -n $ACTIVE_MAPPER ]]; then
		"$MAPPER_TOOL" close "$ACTIVE_MAPPER" || rc=1
	fi
	detach_loop || rc=1
	# Mount points are always outside this tree, even on failed unmount.
	if [[ -n $ACTIVE_WORK ]]; then
		rm -rf --one-file-system -- "$ACTIVE_WORK" || rc=1
	fi
	exit "$rc"
}

require_root() {
	if [ "$(id -u)" -ne 0 ]; then
		die "phase '$PHASE' must be run as root (use sudo)"
	fi
}

find_xart_inspect() {
	if [ -n "$XART_INSPECT" ]; then
		[ -r "$XART_INSPECT" ] || return 1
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
		readlink -e /dev/disk/by-id/aurora-sep-store || return 1
		return 0
	fi
	local dev
	dev="$(lsblk -pnro PATH,PARTLABEL | awk '$2 == "iBootSystemContainer" { print $1 }')" || return 1
	if [ -n "$dev" ] && [ -b "$dev" ]; then
		printf '%s\n' "$dev"
		return 0
	fi
	return 1
}

snapshot_xart() {
	local out_file="$1" store_dev inspector digest
	(( ! DRY_RUN )) || return 0
	store_dev="$(find_sep_store_dev)" || die "cannot locate iBootSystemContainer"
	inspector="$(find_xart_inspect)" || die "cannot locate xART inspector"
	{
		printf 'sep_store=%s\n' "$store_dev"
		python3 "$inspector" "$store_dev" 2>&1 || printf 'inspect_status=incomplete\n'
		digest="$(sha256sum -- "$store_dev")" || die "cannot hash SEP store"
		printf 'raw_sha256=%s\n' "${digest%% *}"
	} >"$out_file"
}

take_xart_backup() {
	local dir="$1" store_dev stamp
	(( ! DRY_RUN )) || return 0
	store_dev="$(find_sep_store_dev)" || die "cannot locate iBootSystemContainer for xART backup"
	stamp="$(date -u +%Y%m%dT%H%M%SZ)"
	local out_img="${dir}/iBootSystemContainer-${stamp}.img"
	local out_txt="${dir}/iBootSystemContainer-${stamp}.xart.txt"
	log "Taking verified raw backup of $store_dev -> $out_img"
	mkdir -p -- "$dir"
	dd if="$store_dev" of="$out_img" bs=4M status=progress conv=excl,fsync
	cmp "$store_dev" "$out_img"
	snapshot_xart "$out_txt"
	python3 "$REPORT_HELPER" check-xart "$out_txt"
	log "Verified xART backup complete (cmp matched): $out_img"
}

require_fv_off() {
	(( CONFIRM_FV_OFF )) || die "refusing $PHASE without --confirm-macos-fv-off"
}

require_existing_keys() {
	local bag="$SEP_DATA/aurora-sep-keybag.bin" ref
	[[ -f $bag && -r $bag && -s $bag && ! -L $bag ]] || die "missing or empty SEP keybag"
	for ref in "$SEP_DATA"/aurora-sep-refkey{,-v2}.bin; do
		if [[ -f $ref && -r $ref && -s $ref && ! -L $ref ]]; then
			return 0
		fi
	done
	die "missing or empty SEP refkey"
}

check_guard() {
	# Read the effective level, not the module parameter's platform default (-1).
	local dirs=("$SYS_ROOT"/bus/platform/devices/*.sep/diag)
	[[ ${#dirs[@]} == 1 && -d ${dirs[0]} ]] || die "missing or ambiguous SEP diagnostics"
	local dir="${dirs[0]}" field value expected
	for field in xart_guard xart_guard_list xart_guard_refusals; do
		case "$field" in
		xart_guard) expected=1 ;;
		xart_guard_list) expected=loaded ;;
		xart_guard_refusals) expected=0 ;;
		esac
		value="$(cat "$dir/$field")" || die "cannot read $field"
		[[ $value == "$expected" ]] || die "require $field=$expected"
	done
}

begin_xart_check() {
	local snapshot="$1"
	require_fv_off
	check_guard
	snapshot_xart "$snapshot"
	python3 "$REPORT_HELPER" check-xart "$snapshot"
}

end_xart_check() {
	local before="$1" after="$2" diff="$3"
	snapshot_xart "$after"
	python3 "$REPORT_HELPER" diff-xart --before "$before" --after "$after" --out "$diff"
	check_guard
}

validate_max_scratch() {
	# Validate the spelling AND length before any shell arithmetic.
	if [[ ! $MAX_SCRATCH_GIB =~ ^[1-9][0-9]{0,3}$ ]] || (( MAX_SCRATCH_GIB > 4096 )); then
		die "--max-scratch-gib must be a positive decimal integer <= 4096"
	fi
}

is_block_device() {
	[[ -b $1 ]]
}

# A successful low-level probe of a blank GPT partition still returns its
# PART_ENTRY_* tags. Never interpret blkid's ambiguous exit 2 as "empty".
check_signature() {
	local dev="$1" expected_uuid="$2" parttype="$3"
	local probe key value scheme="" label="" guid="" type="" uuid="" version=""
	probe="$(blkid -p -o export "$dev")" || die "blkid probe failed for $dev"
	while IFS='=' read -r key value; do
		case "$key" in
		PART_ENTRY_SCHEME) scheme="$value" ;;
		PART_ENTRY_NAME) label="$value" ;;
		PART_ENTRY_TYPE) guid="${value,,}" ;;
		DEVNAME|PART_ENTRY_*) ;;
		*)
			[[ -n $expected_uuid ]] || die "refusing $dev: existing signature ($key)"
			case "$key" in
			TYPE) type="$value" ;;
			UUID) uuid="$value" ;;
			VERSION) version="$value" ;;
			USAGE) [[ $value == crypto ]] || die "unexpected signature usage" ;;
			LABEL|LABEL_RAW|SUBSYSTEM|BLOCK_SIZE) ;;
			*) die "unexpected signature field $key" ;;
			esac
			;;
		esac
	done <<< "$probe"
	[[ $scheme == gpt && $label == fv-luks-scratch && $guid == "$parttype" ]] ||
		die "missing or inconsistent GPT metadata for $dev"
	if [[ -n $expected_uuid ]]; then
		[[ $type == crypto_LUKS && $version == 2 && $uuid == "$expected_uuid" ]] ||
			die "refusing $dev: expected the recorded kit LUKS2 UUID"
	fi
}

# No expected UUID means initial setup. Only reuse accepts a LUKS signature,
# and only when it belongs to the kit state loaded by require_state.
assert_safe_scratch_device() {
	local dev="$1" expected_uuid="${2:-}"
	local real_dev dev_type mnts sources kname holders parttype partlabel size_bytes
	validate_max_scratch
	[[ -n $dev ]] || die "missing --device for scratch NVMe partition test"
	if [[ -z $expected_uuid || $PHASE == bench || $PHASE == sleep ]]; then
		(( DRY_RUN || CONFIRM_SCRATCH )) || die "refusing $dev without --i-understand-scratch-target"
	fi
	real_dev="$(realpath -e -- "$dev")" || die "cannot resolve $dev"
	is_block_device "$real_dev" || die "$dev is not a block device"

	dev_type="$(lsblk -ndo TYPE "$real_dev")" || die "cannot probe TYPE"
	[[ $dev_type == part ]] || die "refusing $dev: TYPE must be 'part'"
	mnts="$(lsblk -nr -o MOUNTPOINTS "$real_dev")" || die "cannot probe mountpoints"
	[[ -z $mnts ]] || die "refusing $dev: device or child is mounted"
	sources="$(findmnt -rn -o SOURCE)" || die "cannot enumerate mounts"
	[[ -n $sources ]] || die "empty mount table"
	local src
	while IFS= read -r src; do
		src="${src%%\[*}"
		[[ $src != "$real_dev" && ! $src -ef $real_dev ]] || die "$dev backs an active mount"
	done <<< "$sources"
	awk -v d="$real_dev" 'NR==1 && $1=="Filename" { header=1 }
		NR>1 && $1==d { active=1 } END { exit (!header || active) }' "$PROC_ROOT/swaps" ||
		die "active swap or unreadable swap table"
	kname="$(lsblk -ndo KNAME "$real_dev")" || die "cannot probe KNAME"
	[[ $kname =~ ^[[:alnum:]_-]+$ ]] || die "missing or invalid KNAME"
	holders="$(ls -A -- "$SYS_ROOT/class/block/$kname/holders")" || die "cannot read holders"
	[[ -z $holders ]] || die "refusing $dev: active device holders"

	parttype="$(lsblk -ndo PARTTYPE "$real_dev")" || die "cannot probe PARTTYPE"
	parttype="${parttype,,}"
	case "$parttype" in
	0fc63daf-8483-4772-8e79-3d69d8477de4) ;;
	ca7d7ccb-63ed-4c53-861c-1742536059cc)
		[[ -n $expected_uuid ]] || die "LUKS PARTTYPE requires a recorded kit UUID" ;;
	*) die "refusing $dev: missing or unsupported PARTTYPE '$parttype'" ;;
	esac
	partlabel="$(lsblk -ndo PARTLABEL "$real_dev")" || die "cannot probe PARTLABEL"
	[[ $partlabel == fv-luks-scratch ]] || die "require exact PARTLABEL=fv-luks-scratch"

	python3 - "$real_dev" <<'PYEOF'
import sys
with open(sys.argv[1], "rb") as f:
    head = f.read(4096)
if len(head) != 4096:
    sys.exit("short device read")
if head[32:36] == b"NXSB":
    sys.exit("refusing APFS container magic 'NXSB'")
if head[1024:1026] in (b"H+", b"HX"):
    sys.exit("refusing HFS+ magic")
PYEOF
	size_bytes="$(lsblk -nbdo SIZE "$real_dev")" || die "cannot probe SIZE"
	[[ $size_bytes =~ ^[1-9][0-9]{0,17}$ ]] || die "missing or invalid SIZE"
	(( size_bytes >= 2 * 1024**3 )) || die "size < 2 GiB minimum"
	(( size_bytes <= MAX_SCRATCH_GIB * 1024**3 )) || die "size exceeds safety cap"
	check_signature "$real_dev" "$expected_uuid" "$parttype"
	log "Safety gate PASSED for scratch partition $real_dev (PARTTYPE=$parttype, SIZE=${size_bytes}B)"
}

detect_fio_engine() {
	if ! command -v fio >/dev/null 2>&1; then
		printf 'missing\n'
		return 0
	fi
	local engines
	engines="$(fio --enghelp 2>/dev/null)"
	if grep -qw libaio <<< "$engines"; then
		printf 'libaio\n'
	elif grep -qw io_uring <<< "$engines"; then
		printf 'io_uring\n'
	else
		printf 'psync\n'
	fi
}

phase_preflight() {
	mkdir -p -- "$REPORT_DIR"
	if [ -n "$XART_BACKUP_DIR" ]; then
		require_root
		take_xart_backup "$XART_BACKUP_DIR"
	fi

	local xart_snap="${REPORT_DIR}/xart-preflight.txt"
	snapshot_xart "$xart_snap"
	python3 "$REPORT_HELPER" check-xart "$xart_snap"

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
	if grep -q '^keystore_only:' < <(modinfo -F parm apple_sep 2>/dev/null); then
		modinfo_ks="yes"
	fi

	local sep_store=""
	sep_store="$(find_sep_store_dev || true)"

	local dracut_installed="no" mkinit_installed="no" userspace_rules="no"
	[ -x /usr/lib/dracut/modules.d/90aurora-sep-luks/module-setup.sh ] && dracut_installed="yes"
	[ -r /usr/lib/initcpio/hooks/aurora-sep-luks ] && mkinit_installed="yes"
	if [[ -r /usr/lib/udev/rules.d/64-aurora-sep-store.rules || -r /usr/lib/aurora-sep-luks/64-aurora-sep-store.rules ]]; then
		userspace_rules="yes"
	fi

	python3 - "$REPORT_DIR/preflight.json" "$MANIFEST_FILE" "$fio_eng" \
		"$ans_info_status" "$attest_status" "$modinfo_ks" "$sep_store" \
		"$dracut_installed" "$mkinit_installed" "$userspace_rules" \
		"$CONFIRM_FV_OFF" "$policy_out" "$SCRIPT_DIR" "$PROC_ROOT" <<'PYEOF'
import glob, json, os, platform, shutil, socket, subprocess, sys
from pathlib import Path

(out_path, manifest_path, fio_eng, ans_node, attest_node, modinfo_ks,
 sep_store, dracut_inst, mkinit_inst, udev_rules, confirm_fv_off,
 policy_out, script_dir) = sys.argv[1:14]

sys.path.insert(0, script_dir)
import fv_luks_report as rep

def read_dt(rel):
    p = Path(sys.argv[14]) / "device-tree" / rel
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
    read_dt("chosen/asahi,os-fw-version")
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
        "system_firmware_version": read_dt("chosen/asahi,system-fw-version") or "unknown",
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

validate_state_path() {
	local canonical
	[[ $STATE_DIR == /* && $STATE_DIR != *$'\n'* ]] || die "require absolute --state-dir"
	canonical="$(realpath -m -- "$STATE_DIR")" || die "cannot resolve --state-dir"
	[[ $canonical == "$STATE_DIR" ]] || die "require canonical, non-symlink --state-dir"
	case "$canonical" in
	/*/*) ;;
	*) die "unsafe --state-dir: $canonical" ;;
	esac
	case "$canonical" in
	/var/lib|/var/tmp|/var/log|/var/cache|/var/spool|/var/run|/usr/*|/etc/*|/boot/*|/dev/*|/proc/*|/sys/*)
		die "unsafe --state-dir: $canonical" ;;
	esac
}

lock_state() {
	[[ -d $STATE_DIR && ! -L $STATE_DIR && -O $STATE_DIR ]] ||
		die "missing or unowned kit state directory"
	[[ $(stat -c %a -- "$STATE_DIR") == 700 ]] || die "state directory must be private (0700)"
	exec {state_fd}<"$STATE_DIR"
	flock -n "$state_fd" || die "kit state is busy"
}

require_state() {
	validate_state_path
	lock_state
	local marker="$STATE_DIR/.fv-luks-state-marker"
	[[ -f $marker && -O $marker && ! -L $marker && $(cat "$marker") == "$STATE_DIR" ]] ||
		die "missing or invalid .fv-luks-state-marker"
}

state_field() {
	python3 -c 'import json, sys
with open(sys.argv[1], encoding="utf-8") as f:
    value = json.load(f)[sys.argv[2]]
if not isinstance(value, str) or not value or "\n" in value:
    sys.exit("invalid kit state field")
print(value)' "$STATE_DIR/state.json" "$1"
}

luks_uuid() {
	local uuid
	uuid="$(blkid -p -s UUID -o value "$1")" || die "cannot probe LUKS UUID"
	[[ $uuid =~ ^[[:xdigit:]]{8}-([[:xdigit:]]{4}-){3}[[:xdigit:]]{12}$ ]] ||
		die "missing or invalid LUKS UUID"
	printf '%s\n' "$uuid"
}

create_loop_image() {
	local image="$1"
	# Exclusive creation prevents --loop-file from truncating an existing
	# file, a symlink target or a device. No partition table is involved.
	python3 - "$image" "$LOOP_SIZE_MIB" <<'PYEOF'
import sys
with open(sys.argv[1], "xb") as f:
    f.truncate(int(sys.argv[2]) * 1024**2)
PYEOF
	attach_state_target "$image" sw
}

phase_setup() {
	require_root
	require_fv_off
	validate_state_path
	[[ ! -e $STATE_DIR && ! -L $STATE_DIR ]] || die "setup requires a new state directory"
	local target_dev volume_kind
	if [[ $MODE == ans-partition || $MODE == both ]]; then
		(( CONFIRM_CREATE_ANS )) || die "permanent ANS key creation requires --confirm-create-ans-key"
		[[ -z $LOOP_FILE ]] || die "--loop-file is for sw-loop setup only"
		target_dev="$(realpath -e -- "$DEVICE")" || die "missing or invalid --device"
		assert_safe_scratch_device "$target_dev"
		volume_kind=ans
	else
		[[ -z $DEVICE ]] || die "sw-loop never takes --device"
		require_existing_keys
		LOOP_FILE="${LOOP_FILE:-$STATE_DIR/sw-luks-validation.img}"
		[[ $LOOP_FILE == /* && $(realpath -m -- "$LOOP_FILE") == "$LOOP_FILE" ]] ||
			die "--loop-file must be an absolute canonical path"
		[[ $LOOP_FILE != "$STATE_DIR"/* || $LOOP_FILE == "$STATE_DIR/sw-luks-validation.img" ]] ||
			die "custom --loop-file must be outside the kit state directory"
		[[ ! -e $LOOP_FILE && ! -L $LOOP_FILE ]] || die "--loop-file already exists"
		volume_kind=sw
	fi

	mkdir -p -- "$REPORT_DIR"
	local before="$REPORT_DIR/xart-before-setup.txt" after="$REPORT_DIR/xart-after-setup.txt"
	local created="$REPORT_DIR/xart-after-ans-create.txt"
	begin_xart_check "$before"
	# Never adopt an existing directory, even if it appears to be empty.
	mkdir -m 700 -- "$STATE_DIR"
	lock_state
	printf '%s\n' "$STATE_DIR" >"$STATE_DIR/.fv-luks-state-marker"

	local pass_file="${STATE_DIR}/passphrase.key"
	local rk_file="${STATE_DIR}/recovery.key"
	local manifest="${STATE_DIR}/payload.sha256"
	python3 -c 'import secrets; print(secrets.token_hex(32), end="")' >"$pass_file"
	chmod 600 "$pass_file"

	if [[ $volume_kind == sw ]]; then
		create_loop_image "$LOOP_FILE"
		target_dev="$ATTACHED_DEV"
		cryptsetup luksFormat --type luks2 --batch-mode --sector-size 4096 \
			--cipher aes-xts-plain64 --key-size 512 --key-file "$pass_file" "$target_dev"
		require_existing_keys
	else
		# Re-probe immediately before the only operation allowed to make an
		# ANS key. Leave the formatter's own existing-signature guard armed.
		assert_safe_scratch_device "$target_dev"
		check_guard
		"$LUKS_BIN" format --experimental --yes --key-file "$pass_file" "$target_dev"
		# Creation itself consumes xART records. Establish a fresh, checked
		# baseline before enrollment and all subsequent zero-write operations.
		begin_xart_check "$created"
	fi

	local enroll_out
	check_guard
	enroll_out="$("$LUKS_BIN" enroll --recovery-key --key-file "$pass_file" "$target_dev")"
	[[ -n $enroll_out ]] || die "enroll did not return a recovery key"
	printf '%s' "$enroll_out" >"$rk_file"
	chmod 600 "$rk_file"

	local mapper="fv_val_test"
	[[ ! -e /dev/mapper/$mapper ]] || die "mapper $mapper is already active"
	set_mapper_tool "$volume_kind"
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

	ACTIVE_MAPPER="$mapper"
	mkfs.btrfs -s 16384 -n 16384 --csum xxhash "/dev/mapper/$mapper" >/dev/null
	local mnt
	mnt="$(mktemp -d /tmp/fv-val-mnt.XXXXXX)"
	ACTIVE_MNT="$mnt"
	mount -o compress=zstd:1,noatime "/dev/mapper/$mapper" "$mnt"
	write_payload_and_manifest "$mnt" "$manifest" "setup"
	umount "$mnt"
	rmdir "$mnt"
	ACTIVE_MNT=""

	"$MAPPER_TOOL" close "$mapper"
	ACTIVE_MAPPER=""

	verify_raw_no_plaintext_leak "$target_dev"
	log "Zero plaintext / Btrfs superblock leaks verified on raw backing device"

	local uuid setup_rc=0 diff="$REPORT_DIR/xart-diff-setup.json"
	uuid="$(luks_uuid "$target_dev")"
	if [[ $volume_kind == sw ]]; then
		detach_loop
		target_dev="$LOOP_FILE"
		end_xart_check "$before" "$after" "$diff"
	else
		# A mutation during enrollment must prevent publishing usable state.
		# Also audit the *whole* phase, including intentional key creation.
		# Preserve the verified volume identity so nobody needs to reformat.
		end_xart_check "$created" "$after" "$REPORT_DIR/xart-diff-enrollment.json"
		python3 "$REPORT_HELPER" diff-xart --before "$before" --after "$after" --out "$diff" ||
			setup_rc=$?
	fi

	python3 - "$STATE_DIR/state.json" "$REPORT_DIR/setup.json" "$volume_kind" \
		"$target_dev" "$uuid" "$pass_file" "$rk_file" "$manifest" \
		"$autounlock_immediate" "$setup_rc" <<'PYEOF'
import datetime, json, sys
from pathlib import Path
(state_p, report_p, kind, dev, uuid, pf, rf, mf, auto_imm) = sys.argv[1:10]
doc = {
    "phase": "setup",
    "passed": sys.argv[10] == "0",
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
	if (( setup_rc )); then
		log "ANS setup xART audit failed. Stop and inspect $diff. Do not repeat format."
		return "$setup_rc"
	fi
	log "Setup complete! State saved in $STATE_DIR/state.json"
}

attach_state_target() {
	local target="$1" kind="$2"
	[[ -z $ACTIVE_LOOP ]] || die "already attached to a loop device"
	if [[ $kind == ans ]] && is_block_device "$target"; then
		ATTACHED_DEV="$target"
	elif [[ $kind == sw && -f $target && ! -L $target ]]; then
		local attached
		attached="$(losetup -j "$target")" || die "cannot check loop attachments"
		[[ -z $attached ]] || die "loop image is already attached"
		ACTIVE_LOOP="$(losetup --find --show --sector-size 4096 --direct-io=on -- "$target")"
		[[ $ACTIVE_LOOP =~ ^/dev/loop[0-9]+$ ]] || die "invalid loop device"
		ATTACHED_DEV="$ACTIVE_LOOP"
	else
		die "missing or wrong type of $kind state target '$target'"
	fi
}

# Attach a temporary /tmp scratch image for policy/reseal tests. Omit
# --direct-io=on because /tmp is often tmpfs, which rejects O_DIRECT.
attach_scratch_loop() {
	local image="$1"
	[[ -z $ACTIVE_LOOP ]] || die "already attached to a loop device"
	[[ -f $image && ! -L $image ]] || die "missing scratch image '$image'"
	ACTIVE_LOOP="$(losetup --find --show --sector-size 4096 -- "$image")"
	[[ $ACTIVE_LOOP =~ ^/dev/loop[0-9]+$ ]] || die "invalid loop device"
	ATTACHED_DEV="$ACTIVE_LOOP"
}

# Load only a kit-owned target. Re-check identity after every reattachment.
load_state() {
	require_state
	STATE_KIND="$(state_field volume_kind)"
	STATE_TARGET="$(state_field target)"
	STATE_UUID="$(state_field uuid)"
	case "$STATE_KIND" in
	sw)
		[[ -z $MODE || $MODE == sw-loop ]] || die "mode differs from sw-loop setup"
		[[ -z $DEVICE && -f $STATE_TARGET && ! -L $STATE_TARGET ]] ||
			die "expected a file-backed sw-loop state without --device"
		require_existing_keys ;;
	ans)
		[[ $MODE != sw-loop ]] || die "mode differs from ANS setup"
		[[ -z $DEVICE || $(realpath -e -- "$DEVICE") == "$STATE_TARGET" ]] ||
			die "--device differs from setup"
		assert_safe_scratch_device "$STATE_TARGET" "$STATE_UUID" ;;
	*) die "invalid volume kind" ;;
	esac
}

attach_verified_target() {
	attach_state_target "$STATE_TARGET" "$STATE_KIND"
	local live_uuid
	live_uuid="$(luks_uuid "$ATTACHED_DEV")"
	[[ $live_uuid == "$STATE_UUID" ]] || die "kit LUKS UUID mismatch"
}

phase_verify_boot() {
	require_root
	load_state
	mkdir -p -- "$REPORT_DIR"
	local volume_kind="$STATE_KIND" manifest="$STATE_DIR/payload.sha256"
	local xart_before="${REPORT_DIR}/xart-before-${BOOT_KIND}.txt"
	local xart_after="${REPORT_DIR}/xart-after-${BOOT_KIND}.txt"
	local xart_diff="${REPORT_DIR}/xart-diff-${BOOT_KIND}.json"
	begin_xart_check "$xart_before"
	attach_verified_target
	local dev="$ATTACHED_DEV"
	local policy_status
	policy_status="$("$LUKS_BIN" policy-status "$dev" 2>&1 || true)"

	local mapper="fv_val_boot"
	set_mapper_tool "$volume_kind"
	local passed="true"
	local note="auto-unlock + btrfs scrub + sha256 + 0 xART writes OK"

	if ! "$LUKS_BIN" open --no-fallback "$dev" "$mapper" 2>"${REPORT_DIR}/boot-${BOOT_KIND}.err"; then
		passed="false"
		note="auto-unlock --no-fallback failed: $(tr '\n' ' ' <"${REPORT_DIR}/boot-${BOOT_KIND}.err")"
	else
		ACTIVE_MAPPER="$mapper"
		local mnt
		mnt="$(mktemp -d /tmp/fv-val-boot.XXXXXX)"
		ACTIVE_MNT="$mnt"
		mount -o ro,noatime "/dev/mapper/$mapper" "$mnt"
		echo 3 >"$PROC_ROOT/sys/vm/drop_caches"
		if ! btrfs scrub start -B -R -r "$mnt" >"${REPORT_DIR}/scrub-${BOOT_KIND}.log" 2>&1; then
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
		"$MAPPER_TOOL" close "$mapper"
		ACTIVE_MAPPER=""
	fi

	detach_loop
	check_guard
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

apple_pmu_rtc() {
	local name rtc
	for name in "$SYS_ROOT"/class/rtc/rtc*/name; do
		[[ -r $name ]] || continue
		if grep -qi 'apple-pmu' "$name"; then
			rtc="${name%/name}"
			printf '/dev/%s\n' "${rtc##*/}"
			return 0
		fi
	done
	die "no apple-pmu RTC for rtcwake (use --manual-wake with an operator)"
}

phase_sleep() {
	require_root
	local pmu_rtc=""
	if (( ! MANUAL_WAKE )); then
		pmu_rtc="$(apple_pmu_rtc)"
	fi
	load_state
	mkdir -p -- "$REPORT_DIR"
	local volume_kind="$STATE_KIND" manifest="$STATE_DIR/payload.sha256" pass_file="$STATE_DIR/passphrase.key"
	local xart_before="${REPORT_DIR}/xart-before-sleep.txt"
	local xart_after="${REPORT_DIR}/xart-after-sleep.txt"
	local xart_diff="${REPORT_DIR}/xart-diff-sleep.json"
	begin_xart_check "$xart_before"
	attach_verified_target
	local dev="$ATTACHED_DEV"
	local mapper="fv_val_sleep"
	set_mapper_tool "$volume_kind"
	if ! "$LUKS_BIN" open --no-fallback "$dev" "$mapper" 2>/dev/null; then
		"$LUKS_BIN" open --key-file "$pass_file" "$dev" "$mapper"
	fi

	ACTIVE_MAPPER="$mapper"
	local mnt
	mnt="$(mktemp -d /tmp/fv-val-sleep.XXXXXX)"
	ACTIVE_MNT="$mnt"
	mount -o compress=zstd:1,noatime "/dev/mapper/$mapper" "$mnt"

	local mem_sleep
	mem_sleep="$(cat "$SYS_ROOT/power/mem_sleep" 2>/dev/null || echo unknown)"
	local passed="true"
	local completed=0
	local note="all $SLEEP_CYCLES sleep cycles survived with intact crypto keyslot + scrub + sha256"

	local c
	for c in $(seq 1 "$SLEEP_CYCLES"); do
		log "Sleep cycle $c/$SLEEP_CYCLES (mem_sleep=$mem_sleep)..."
		sync
		if [ "$MANUAL_WAKE" -eq 1 ]; then
			log "Suspending now; press power button / keyboard to wake..."
			echo mem >"$SYS_ROOT/power/state"
		else
			rtcwake -d "$pmu_rtc" -m mem -s "$SLEEP_SECONDS"
		fi
		sleep 2
		echo 3 >"$PROC_ROOT/sys/vm/drop_caches"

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
		echo 3 >"$PROC_ROOT/sys/vm/drop_caches"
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
	"$MAPPER_TOOL" close "$mapper"
	ACTIVE_MAPPER=""
	detach_loop
	check_guard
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
	if (( EXPECT_TAMPERED_BOOT )); then
		load_state
	else
		require_existing_keys
	fi
	mkdir -p -- "$REPORT_DIR"
	begin_xart_check "$REPORT_DIR/xart-before-tamper.txt"
	ACTIVE_WORK="$(mktemp -d /tmp/fv-val-tamper.XXXXXX)"
	local checks_dir="$ACTIVE_WORK"
	local results_json="${REPORT_DIR}/tamper.json"
	local passed="true"
	local note=""

	if [ "$EXPECT_TAMPERED_BOOT" -eq 1 ]; then
		attach_verified_target
		local dev="$ATTACHED_DEV" pass_file="$STATE_DIR/passphrase.key"
		local rk_file="$STATE_DIR/recovery.key" manifest="$STATE_DIR/payload.sha256"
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
			set_mapper_tool "$STATE_KIND"
			"$LUKS_BIN" open --key-file "$rk_file" "$dev" "$mapper"
			ACTIVE_MAPPER="$mapper"
			local mnt
			mnt="$(mktemp -d /tmp/fv-val-rec.XXXXXX)"
			ACTIVE_MNT="$mnt"
			mount -o ro "/dev/mapper/$mapper" "$mnt"
			(cd "$mnt/fv-validation" && sha256sum -c "$manifest" >/dev/null)
			umount "$mnt"
			rmdir "$mnt"
			ACTIVE_MNT=""
			"$MAPPER_TOOL" close "$mapper"
			ACTIVE_MAPPER=""
			note="real tampered boot refused with exit 4; passphrase + recovery key unlocked and verified SHA-256"
		fi
		detach_loop
		end_xart_check "$REPORT_DIR/xart-before-tamper.txt" "$REPORT_DIR/xart-after-tamper.txt" \
			"$REPORT_DIR/xart-diff-tamper.json"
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
		log "Real tampered-boot check finished: passed=$passed ($note)"
		[ "$passed" = "true" ] || exit 1
		return 0
	fi

	# Non-destructive scratch negative-policy tests on a temporary 64 MiB LUKS2 loop device.
	local img="${checks_dir}/scratch.img"
	local pf="${checks_dir}/pass"
	local pin_ok="${checks_dir}/pin_ok"
	local pin_bad="${checks_dir}/pin_bad"
	printf 'tamper-test-passphrase-1234' >"$pf"
	printf '246810' >"$pin_ok"
	printf '000000' >"$pin_bad"
	chmod 600 "$pf" "$pin_ok" "$pin_bad"
	truncate -s 64M "$img"
	attach_scratch_loop "$img"
	local dev="$ATTACHED_DEV"
	cryptsetup luksFormat --type luks2 --batch-mode --sector-size 4096 \
		--cipher aes-xts-plain64 --key-size 512 --pbkdf pbkdf2 \
		--pbkdf-force-iterations 1000 --key-file "$pf" "$dev"

	local rk
	rk="$("$LUKS_BIN" recovery-key --pbkdf2-iterations 1000 --key-file "$pf" "$dev")"
	local rkf="${checks_dir}/rk"
	printf '%s' "$rk" >"$rkf"
	chmod 600 "$rkf"

	# Check whether boot latch is already locked.
	local latched=0
	if grep -q "latched locked until reboot" < <("$LUKS_BIN" policy-status 2>/dev/null); then
		latched=1
	fi

	# Test 1: Unenrolled volume refuses --no-fallback with exit 4, accepts passphrase + recovery key.
	local rc_unenrolled=0
	"$LUKS_BIN" open --no-fallback --no-prompt --test "$dev" 2>/dev/null || rc_unenrolled=$?
	"$LUKS_BIN" open --test --key-file "$pf" "$dev"
	"$LUKS_BIN" open --test --key-file "$rkf" "$dev"

	# Test 2: PIN-gated token: missing PIN -> exit 4, wrong PIN -> exit 4, right PIN -> exit 0 (if unlatched).
	"$LUKS_BIN" enroll --pin-file "$pin_ok" --key-file "$pf" "$dev" >/dev/null 2>&1
	local rc_nopin=0 rc_badpin=0 rc_goodpin=0
	"$LUKS_BIN" open --no-fallback --no-prompt --test "$dev" 2>"${checks_dir}/nopin.err" || rc_nopin=$?
	"$LUKS_BIN" open --no-fallback --no-prompt --pin-file "$pin_bad" --test "$dev" 2>"${checks_dir}/badpin.err" || rc_badpin=$?
	if [ "$latched" -eq 0 ]; then
		"$LUKS_BIN" open --no-fallback --no-prompt --pin-file "$pin_ok" --test "$dev" || rc_goodpin=$?
	else
		rc_goodpin=4
	fi

	# Test 3: Tampered policy token (only when direct kernel/initramfs/cmdline/uki prediction is supported).
	local rc_tamper_pred="skipped_uboot_or_latched"
	if [ "$latched" -eq 0 ]; then
		local pstat
		pstat="$("$LUKS_BIN" policy-status 2>&1 || true)"
		local pred_flag=""
		if grep -qE 'esp-kernel|vmlinuz|linux' <<< "$pstat"; then
			pred_flag="--predict-kernel"
		elif grep -q 'cmdline' <<< "$pstat"; then
			pred_flag="--predict-cmdline"
		fi
		if [ -n "$pred_flag" ]; then
			detach_loop
			local img2="${checks_dir}/tamper-pred.img"
			install -m 600 -- "$img" "$img2"
			attach_scratch_loop "$img2"
			local dev2="$ATTACHED_DEV"
			"$LUKS_BIN" unenroll --all "$dev2" >/dev/null 2>&1
			local bad_val
			bad_val="sha384:$(python3 -c 'print("de"*48)')"
			[ "$pred_flag" = "--predict-cmdline" ] && bad_val="tampered-cmdline-must-not-match"
			if "$LUKS_BIN" enroll "$pred_flag" "$bad_val" --key-file "$pf" "$dev2" >/dev/null 2>&1; then
				local rc_tp=0
				"$LUKS_BIN" open --no-fallback --no-prompt --test "$dev2" 2>"${checks_dir}/pred.err" || rc_tp=$?
				rc_tamper_pred="$rc_tp"
				"$LUKS_BIN" open --test --key-file "$pf" "$dev2"
				"$LUKS_BIN" open --test --key-file "$rkf" "$dev2"
			fi
			detach_loop
		fi
	fi

	# Optional Test 4: one-way lock-unseal latch (ONLY if user explicitly passed --test-latch).
	local rc_latch="skipped"
	if [ "$TEST_LATCH" -eq 1 ]; then
		if [[ -z $ACTIVE_LOOP ]]; then
			attach_scratch_loop "$img"
			dev="$ATTACHED_DEV"
		fi
		"$LUKS_BIN" lock-unseal
		local rc_l=0
		"$LUKS_BIN" open --no-fallback --no-prompt --pin-file "$pin_ok" --test "$dev" 2>/dev/null || rc_l=$?
		rc_latch="$rc_l"
		"$LUKS_BIN" open --test --key-file "$pf" "$dev"
		"$LUKS_BIN" open --test --key-file "$rkf" "$dev"
	fi
	detach_loop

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

	end_xart_check "$REPORT_DIR/xart-before-tamper.txt" "$REPORT_DIR/xart-after-tamper.txt" \
		"$REPORT_DIR/xart-diff-tamper.json"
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
	log "Tamper & fallback verification finished: passed=$passed ($note)"
	[ "$passed" = "true" ] || exit 1
}

check_initrd_list() {
	local list="$1" req missing=""
	for req in aurora-sep-luks 64-aurora-sep-store.rules aurora-sep-luks.conf; do
		grep -qF "$req" "$list" || missing="${missing} ${req}"
	done
	grep -qE 'apple[-_]sep\.ko' "$list" || missing="${missing} apple-sep.ko"
	printf '%s' "$missing"
}

phase_pkg_update() {
	require_root
	require_existing_keys
	mkdir -p -- "$REPORT_DIR"
	begin_xart_check "$REPORT_DIR/xart-before-pkg-update.txt"
	ACTIVE_WORK="$(mktemp -d /tmp/fv-val-pkg.XXXXXX)"
	local work="$ACTIVE_WORK"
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
			if lsinitrd "$tmp_img" >"$list" 2>&1; then
				initrd_missing="$(check_initrd_list "$list")"
			else
				initrd_missing=" unreadable-image"
			fi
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
			if lsinitcpio "$tmp_img" >"$list" 2>&1; then
				initrd_missing="$(check_initrd_list "$list")"
			else
				initrd_missing=" unreadable-image"
			fi
			if [ -z "$initrd_missing" ]; then
				initrd_check="PASS"
			else
				initrd_check="FAIL (missing:${initrd_missing})"
			fi
		else
			initrd_check="FAIL (mkinitcpio exited non-zero)"
		fi
	fi

	# Test reseal + monotonic generation + --prune-stale on an isolated scratch LUKS2 loop device.
	local scratch="${work}/reseal.img"
	local pf="${work}/pass"
	printf 'reseal-test-passphrase' >"$pf"
	chmod 600 "$pf"
	truncate -s 64M "$scratch"
	attach_scratch_loop "$scratch"
	local scratch_dev="$ATTACHED_DEV"
	cryptsetup luksFormat --type luks2 --batch-mode --sector-size 4096 \
		--cipher aes-xts-plain64 --key-size 512 --pbkdf pbkdf2 \
		--pbkdf-force-iterations 1000 --key-file "$pf" "$scratch_dev"

	local reseal_check="PASS"
	"$LUKS_BIN" enroll --key-file "$pf" "$scratch_dev" >/dev/null 2>&1 || reseal_check="FAIL (enroll)"
	if [ "$reseal_check" = "PASS" ]; then
		"$LUKS_BIN" reseal --key-file "$pf" "$scratch_dev" >/dev/null 2>&1 || reseal_check="FAIL (reseal)"
	fi
	if [ "$reseal_check" = "PASS" ]; then
		"$LUKS_BIN" reseal --prune-stale --key-file "$pf" "$scratch_dev" >/dev/null 2>&1 || reseal_check="FAIL (prune-stale)"
	fi
	detach_loop

	local passed="true"
	end_xart_check "$REPORT_DIR/xart-before-pkg-update.txt" "$REPORT_DIR/xart-after-pkg-update.txt" \
		"$REPORT_DIR/xart-diff-pkg-update.json"
	if [[ $initrd_check != PASS || $reseal_check != PASS ]]; then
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
		echo 3 >"$PROC_ROOT/sys/vm/drop_caches"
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
	wait "$POWER_PID"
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

# Reopen setup's volume without reformatting it or overwriting the canary.
# Raw and SW comparison images for ANS are disposable, never the partition.
prepare_bench_arm() {
	local arm="$1" pass_num="$2" mapper="fv_bench_$1" blk_target
	local pass_file="$STATE_DIR/passphrase.key"
	MAPPER_TOOL=cryptsetup
	if [[ $arm == "$STATE_KIND" ]]; then
		attach_verified_target
		if [[ $arm == ans ]]; then
			MAPPER_TOOL="$LUKS_BIN"
		fi
		"$MAPPER_TOOL" open --key-file "$pass_file" "$ATTACHED_DEV" "$mapper"
		ACTIVE_MAPPER="$mapper"
		blk_target="/dev/mapper/$mapper"
	else
		[[ $arm == raw || $arm == sw ]] || die "no setup volume for $arm"
		create_loop_image "$ACTIVE_WORK/pass-$pass_num.img"
		blk_target="$ATTACHED_DEV"
		if [[ $arm == sw ]]; then
			cryptsetup luksFormat --type luks2 --batch-mode --sector-size 4096 \
				--cipher aes-xts-plain64 --key-size 512 --key-file "$pass_file" "$blk_target"
			cryptsetup open --key-file "$pass_file" "$blk_target" "$mapper"
			ACTIVE_MAPPER="$mapper"
			blk_target="/dev/mapper/$mapper"
		fi
		mkfs.btrfs -s 16384 -n 16384 --csum xxhash "$blk_target" >/dev/null
	fi
	ACTIVE_MNT="$(mktemp -d /tmp/fv-bench-mnt.XXXXXX)"
	mount -t btrfs -o "noatime,compress=$BTRFS_COMPRESS" "$blk_target" "$ACTIVE_MNT"
}

phase_bench() {
	require_root
	require_fv_off
	load_state
	local arms_csv="$FIO_ARMS"
	if [[ $STATE_KIND == ans ]]; then
		[[ -n $DEVICE ]] || die "ANS bench requires the setup --device"
		arms_csv="${arms_csv:-raw,ans,sw}"
		if (( USE_ABBA )); then arms_csv=raw,ans,sw,sw,ans,raw; fi
	else
		arms_csv="${arms_csv:-raw,sw}"
		if (( USE_ABBA )); then arms_csv=raw,sw,sw,raw; fi
	fi
	local -a arms
	local arm
	[[ $arms_csv =~ ^(raw|ans|sw)(,(raw|ans|sw))*$ ]] || die "invalid --arms"
	IFS=',' read -r -a arms <<< "$arms_csv"
	for arm in "${arms[@]}"; do
		[[ $arm != ans || $STATE_KIND == ans ]] || die "ANS bench requires ANS setup"
	done
	local ioengine
	ioengine="$(detect_fio_engine)"
	[[ $ioengine != missing ]] || die "fio is required for --phase bench"

	local bench_dir="$REPORT_DIR/bench" xart_before="$REPORT_DIR/xart-before-bench.txt"
	mkdir -p -- "$bench_dir"
	begin_xart_check "$xart_before"
	rm -f -- "$REPORT_DIR/xart-diff-bench.json"
	ACTIVE_WORK="$(mktemp -d "$STATE_DIR/bench.XXXXXX")"
	log "Sampling ${IDLE_SEC}s idle system power baseline..."
	sync
	python3 "$REPORT_HELPER" sample-power --duration "$IDLE_SEC" --interval 0.25 --out "$bench_dir/idle.json"

	local pass_num=0 mnt
	for arm in "${arms[@]}"; do
		pass_num=$((pass_num + 1))
		log "=== Benchmark pass $pass_num: arm=$arm ==="
		check_guard
		prepare_bench_arm "$arm" "$pass_num"
		mnt="$(mktemp -d "$ACTIVE_MNT/fv-fio.XXXXXX")"

		# Sequential 1M Write -> Sequential 1M Read -> Random 4K Write -> Random 4K Read
		run_one_fio_workload "$mnt" "$arm" "$pass_num" "seq_write_1m" "write" "1M" 32 1 "$ioengine"
		run_one_fio_workload "$mnt" "$arm" "$pass_num" "seq_read_1m" "read" "1M" 32 1 "$ioengine"
		run_one_fio_workload "$mnt" "$arm" "$pass_num" "rand_write_4k" "randwrite" "4k" 32 4 "$ioengine"
		run_one_fio_workload "$mnt" "$arm" "$pass_num" "rand_read_4k" "randread" "4k" 32 4 "$ioengine"

		rm -f -- "$mnt/fio-bench.dat"
		rmdir -- "$mnt"
		sync
		umount "$ACTIVE_MNT"
		rmdir -- "$ACTIVE_MNT"
		ACTIVE_MNT=""
		if [[ -n $ACTIVE_MAPPER ]]; then
			"$MAPPER_TOOL" close "$ACTIVE_MAPPER"
			ACTIVE_MAPPER=""
		fi
		detach_loop
		rm -f -- "$ACTIVE_WORK/pass-$pass_num.img"

		if [ "$COOLDOWN_SEC" -gt 0 ]; then
			log "Cooling down ${COOLDOWN_SEC}s before next arm..."
			sleep "$COOLDOWN_SEC"
		fi
	done

	end_xart_check "$xart_before" "$REPORT_DIR/xart-after-bench.txt" "$REPORT_DIR/xart-diff-bench.json"
	log "Benchmark suite complete -> $bench_dir"
}

phase_report() {
	mkdir -p -- "$REPORT_DIR"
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
	require_state
	local image="$STATE_DIR/sw-luks-validation.img" attached
	if [[ -f $image ]]; then
		attached="$(losetup -j "$image")" || die "cannot check loop attachments"
		[[ -z $attached ]] || die "kit loop image is still attached"
	fi
	# Never recursively delete a caller-selected tree or close unrelated
	# mappers by name. Leave external images and unknown files alone.
	local entry
	shopt -s nullglob dotglob
	for entry in "$STATE_DIR"/*; do
		[[ -f $entry && ! -L $entry ]] || die "unexpected state entry: $entry"
		case "${entry##*/}" in
		.fv-luks-state-marker|state.json|passphrase.key|recovery.key|payload.sha256|sw-luks-validation.img) ;;
		*) die "unexpected state file: $entry" ;;
		esac
	done
	rm -f -- "$STATE_DIR"/{state.json,passphrase.key,recovery.key,payload.sha256,sw-luks-validation.img}
	rm -- "$STATE_DIR/.fv-luks-state-marker"
	rmdir -- "$STATE_DIR"
	log "Cleanup complete."
}

parse_args() {
	while [ "$#" -gt 0 ]; do
		case "$1" in
		--phase) PHASE="$2"; shift 2 ;;
		--mode) MODE="$2"; shift 2 ;;
		--device) DEVICE="$2"; shift 2 ;;
		--i-understand-scratch-target) CONFIRM_SCRATCH=1; shift ;;
		--confirm-macos-fv-off) CONFIRM_FV_OFF=1; shift ;;
		--confirm-create-ans-key) CONFIRM_CREATE_ANS=1; shift ;;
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
		--arms) [[ -n $2 ]] || die "invalid --arms"; FIO_ARMS="$2"; shift 2 ;;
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
}

main() {
	parse_args "$@"
	[[ -n $PHASE ]] || { usage >&2; exit 2; }
	case "$PHASE" in
	preflight|setup|verify-boot|sleep|tamper|pkg-update|bench|report|cleanup) ;;
	*) die "unknown phase '$PHASE' (see --help)" ;;
	esac
	case "$MODE" in
	""|sw-loop|ans-partition|both) ;;
	*) die "unknown mode '$MODE'" ;;
	esac
	validate_max_scratch
	[[ $LOOP_SIZE_MIB =~ ^[1-9][0-9]{0,6}$ ]] || die "invalid --loop-size-mib"
	[[ $IDLE_SEC =~ ^([1-9][0-9]*([.][0-9]+)?|0[.][0-9]*[1-9][0-9]*)$ ]] ||
		die "--idle-seconds must be positive"
	[[ $BTRFS_COMPRESS == none || $BTRFS_COMPRESS == zstd:1 ]] || die "invalid --btrfs-compress"
	[[ $BOOT_KIND == reboot || $BOOT_KIND == cold-boot || $BOOT_KIND == post-pkg-update ]] ||
		die "invalid --boot-kind"
	[[ $SLEEP_CYCLES =~ ^[1-9][0-9]*$ && $SLEEP_SECONDS =~ ^[1-9][0-9]*$ ]] ||
		die "sleep duration and cycles must be positive integers"
	# A single boundary covers every phase, including preflight backups
	# and report generation. No traps, temp files, snapshots or mkdir.
	if (( DRY_RUN )); then
		if [[ $PHASE == setup ]]; then
			if [[ $MODE == ans-partition || $MODE == both ]]; then
				assert_safe_scratch_device "$DEVICE"
			elif [[ -n $DEVICE ]]; then
				die "sw-loop never takes --device"
			fi
		elif [[ $PHASE == bench && -n $DEVICE ]]; then
			load_state
		fi
		log "[DRY-RUN] Would run $PHASE (mode=${MODE:-sw-loop}, report=$REPORT_DIR, state=$STATE_DIR)"
		return 0
	fi

	trap cleanup_on_exit EXIT
	case "$PHASE" in
	setup|verify-boot|sleep|tamper|pkg-update|bench) require_fv_off ;;
	esac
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
	esac
}

if [[ ${BASH_SOURCE[0]} == "$0" ]]; then
	main "$@"
fi
