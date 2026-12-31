#!/usr/bin/env bash
# Functional proof runner for the 7 hardware media, ANE, and SME fields:
#   video, av1, jpeg, prores, scaler, ane, sme
# Companion to runs/j775d-aurora29/run.sh (request: chat-j775d-board-fill-aurora29-20261231).
# Safe: strictly NO audio playback, NO deep sleep, NO NVRAM/efivars/Stage-1 writes.
# Every codec/ANE proof runs real hardware jobs and checks bit-exact SHA-256 or PSNR;
# never falls back silently to software and never reports PASS on a device node alone.
set -uo pipefail

REQUEST_ID="chat-j775d-board-fill-aurora29-20261231"
TARGET_KERNEL_REL="7.4.0-aurora29"
TARGET_KERNEL_SHA="9a13b0f009c1"
RUNNING_KERNEL="$(uname -r)"
OUT_DIR="./out-j775d-media-ane-sme"
DRY_RUN=0
RESUME=0
ONLY_LIST=""
ALLOW_OTHER_KERNEL=0

usage() {
  cat <<'EOF'
Usage: bash prove-media-ane-sme.sh [OPTIONS]

Options:
  --dry-run             Print all steps, timeouts, and sudo commands; run nothing.
  --out-dir DIR         Output directory (default: ./out-j775d-media-ane-sme).
  --resume              Skip steps already completed as PASS or SKIP on the SAME kernel.
  --only LIST           Comma-separated subset of steps (video,av1,jpeg,prores,scaler,ane,sme).
  --allow-other-kernel  Allow running when uname -r is not 7.4.0-aurora29.
  -h, --help            Show this help.
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --dry-run) DRY_RUN=1; shift ;;
    --out-dir) OUT_DIR="${2:?--out-dir requires a path}"; shift 2 ;;
    --resume) RESUME=1; shift ;;
    --only) ONLY_LIST="${2:?--only requires a comma-separated list}"; shift 2 ;;
    --allow-other-kernel) ALLOW_OTHER_KERNEL=1; shift ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
done

# Step registry: name|timeout_sec|needs_sudo|sudo_cmds|description
STEPS=(
  "video|90|1|sudo -n timeout --foreground --kill-after=5 15 dmesg; sudo -n timeout --foreground --kill-after=5 15/30 gst-inspect-1.0/gst-launch-1.0 (if /dev/video* unreadable)|Forced-hw AVD H.264 + HEVC decode (v4l2slh264dec/v4l2slh265dec) with bit-exact NV12 SHA-256 check"
  "av1|90|1|sudo -n timeout --foreground --kill-after=5 15 dmesg; sudo -n timeout --foreground --kill-after=5 15/30 v4l2-ctl/gst-inspect-1.0/gst-launch-1.0 (if /dev/video* unreadable)|Forced-hw AVD AV1 decode (v4l2slav1dec) on embedded synthetic 640x384 clip with bit-exact NV12 SHA-256 check"
  "jpeg|90|1|sudo -n timeout --foreground --kill-after=5 15 dmesg; sudo -n timeout --foreground --kill-after=5 15/30 gst-inspect-1.0/gst-launch-1.0 (if /dev/video* unreadable)|Hardware Apple JPEG encode (v4l2jpegenc, PSNR>=30 dB) AND decode (v4l2jpegdec, PSNR>=40 dB)"
  "prores|90|1|sudo -n timeout --foreground --kill-after=5 15 dmesg; sudo -n timeout --foreground --kill-after=5 15/30 ffmpeg/gst-inspect-1.0/gst-launch-1.0 (if /dev/video* unreadable)|Hardware Apple ProRes nv16 encode (prores_v4l2m2m, PSNR>=32 dB) + hw decode (v4l2proresdec, PSNR>=40 dB)"
  "scaler|60|1|sudo -n timeout --foreground --kill-after=5 15 dmesg; sudo -n timeout --foreground --kill-after=5 15/30 gst-inspect-1.0/gst-launch-1.0 (if /dev/video* unreadable)|Hardware Apple scaler (v4l2convert 640x384->384x256 NV12) with PSNR>=30 dB vs bilinear reference"
  "ane|60|1|sudo -n timeout --foreground --kill-after=5 15 dmesg; sudo -n timeout --foreground --kill-after=5 30 python3 (if /dev/accel/accel0 unreadable)|Real H16/H17 ANE 16384-lane FP16 add execution via /dev/accel/accel0 (5/5 bit-exact 0 ULP after 0xFF poison)"
  "sme|30|1|sudo -n timeout --foreground --kill-after=5 15 dmesg|Inspect AT_HWCAP2 SME/SME2 bits, prctl(PR_SME_GET_VL), fork retention, and /proc/cpuinfo"
)

step_selected() {
  local name="$1"
  if [ -n "$ONLY_LIST" ]; then
    echo ",$ONLY_LIST," | grep -q ",$name," || return 1
  fi
  return 0
}

if [ "$DRY_RUN" -eq 1 ]; then
  echo "DRY RUN — nothing will be executed, no directories or files will be created."
  echo "Request ID:     $REQUEST_ID"
  echo "Target kernel:  $TARGET_KERNEL_REL ($TARGET_KERNEL_SHA)"
  echo "Running kernel: $RUNNING_KERNEL"
  echo "Output dir:     $OUT_DIR"
  echo "Resume:         $RESUME"
  echo "Preflight sudo: sudo -v (interactive) + child setpgrp sudo -n true check"
  echo ""
  printf "%-10s %-8s %-58s %s\n" "STEP" "TIMEOUT" "SUDO COMMANDS" "DESCRIPTION"
  printf "%-10s %-8s %-58s %s\n" "----------" "--------" "----------------------------------------------------------" "-----------"
  for entry in "${STEPS[@]}"; do
    IFS='|' read -r s_name s_to _ s_sudo s_desc <<< "$entry"
    step_selected "$s_name" || continue
    printf "%-10s %-8s %-58s %s\n" "$s_name" "${s_to}s" "$s_sudo" "$s_desc"
  done
  exit 0
fi

# Kernel guard
if [ "$RUNNING_KERNEL" != "$TARGET_KERNEL_REL" ] && [ "$ALLOW_OTHER_KERNEL" -ne 1 ]; then
  echo "ERROR: running kernel is '$RUNNING_KERNEL', expected '$TARGET_KERNEL_REL' ($TARGET_KERNEL_SHA)." >&2
  echo "Boot into $TARGET_KERNEL_REL first, or pass --allow-other-kernel for diagnostic runs." >&2
  exit 2
fi

# Validate sudo once up front in the exact same preexec_fn=os.setpgrp context used by steps.
NEEDS_ANY_SUDO=0
for entry in "${STEPS[@]}"; do
  IFS='|' read -r s_name _ s_ns _ _ <<< "$entry"
  step_selected "$s_name" || continue
  [ "$s_ns" = "1" ] && NEEDS_ANY_SUDO=1
done
if [ "$NEEDS_ANY_SUDO" -eq 1 ]; then
  if ! ( sudo -n true 2>/dev/null || { [ -t 0 ] && sudo -v; } ); then
    echo "ERROR: sudo authentication failed, unavailable non-interactively, or refused." >&2
    exit 3
  fi
  if ! python3 -c 'import os, subprocess, sys; sys.exit(subprocess.call(["sudo", "-n", "true"], preexec_fn=os.setpgrp, stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL))'; then
    echo "ERROR: sudo -n is not usable inside step subshells (e.g. restrictive sudo timestamp_type)." >&2
    exit 3
  fi
fi

# Fail closed if output directory cannot be created.
if ! mkdir -p "$OUT_DIR/logs" "$OUT_DIR/state"; then
  echo "ERROR: cannot create output directory '$OUT_DIR'." >&2
  exit 1
fi
OUT_DIR="$(cd "$OUT_DIR" && pwd)" || { echo "ERROR: cannot resolve '$OUT_DIR'." >&2; exit 1; }

KERNEL_STAMP_FILE="$OUT_DIR/state/.kernel"
if [ "$RESUME" -eq 1 ]; then
  if [ -f "$KERNEL_STAMP_FILE" ]; then
    PREV_KERNEL="$(cat "$KERNEL_STAMP_FILE" 2>/dev/null || true)"
    if [ -n "$PREV_KERNEL" ] && [ "$PREV_KERNEL" != "$RUNNING_KERNEL" ]; then
      echo "ERROR: --resume refused: cached state in '$OUT_DIR' is from kernel '$PREV_KERNEL', current kernel is '$RUNNING_KERNEL'." >&2
      exit 2
    fi
  fi
else
  rm -f "$OUT_DIR"/state/*.status
fi
printf '%s\n' "$RUNNING_KERNEL" > "$KERNEL_STAMP_FILE"

RUN_TMP="$(mktemp -d "$OUT_DIR/.hwv-tmp.XXXXXX")" || { echo "ERROR: mktemp -d failed in '$OUT_DIR'." >&2; exit 1; }
export HWV_RUN_TMP="$RUN_TMP"

ACTIVE_RUNNER_PID=""
CLEANED_UP=0

stop_active_runner() {
  if [ -n "$ACTIVE_RUNNER_PID" ] && kill -0 "$ACTIVE_RUNNER_PID" 2>/dev/null; then
    kill -TERM "$ACTIVE_RUNNER_PID" 2>/dev/null || true
    for _ in $(seq 1 40); do
      kill -0 "$ACTIVE_RUNNER_PID" 2>/dev/null || break
      sleep 0.2
    done
    kill -KILL "$ACTIVE_RUNNER_PID" 2>/dev/null || true
    wait "$ACTIVE_RUNNER_PID" 2>/dev/null || true
  fi
  ACTIVE_RUNNER_PID=""
}

cleanup() {
  local rc="${1:-$?}"
  [ "$CLEANED_UP" -eq 1 ] && exit "$rc"
  CLEANED_UP=1
  stop_active_runner
  if [ -n "${RUN_TMP:-}" ] && [ -d "$RUN_TMP" ]; then
    rm -rf "${RUN_TMP:?RUN_TMP empty}" 2>/dev/null || sudo -n rm -rf "${RUN_TMP:?RUN_TMP empty}" 2>/dev/null || true
  fi
  exit "$rc"
}
trap cleanup EXIT
trap 'cleanup 130' INT
trap 'cleanup 143' TERM

# Collect sensitive literals in memory for live pre-write redaction.
build_redact_env() {
  local host_val user_val home_val serial_val ssids_val macs_val
  host_val="$(hostname 2>/dev/null || uname -n 2>/dev/null || true)"
  user_val="$(whoami 2>/dev/null || echo "${USER:-}")"
  home_val="${HOME:-}"
  serial_val=""
  [ -r /proc/device-tree/serial-number ] && serial_val="$(tr -d '\0\r\n' < /proc/device-tree/serial-number 2>/dev/null || true)"
  ssids_val=""
  if command -v iw >/dev/null 2>&1; then
    ssids_val="$(for w in $(iw dev 2>/dev/null | awk '$1=="Interface"{print $2}'); do
      iw dev "$w" link 2>/dev/null | awk -F'SSID: ' '/SSID: /{print $2}'
    done | sort -u | paste -sd '|' -)"
  fi
  macs_val="$(cat /sys/class/net/*/address 2>/dev/null | grep -v '^00:00:00:00:00:00$' | sort -u | paste -sd '|' -)"
  export HWV_REDACT_HOST="$host_val"
  export HWV_REDACT_USER="$user_val"
  export HWV_REDACT_HOME="$home_val"
  export HWV_REDACT_SERIAL="$serial_val"
  export HWV_REDACT_SSIDS="$ssids_val"
  export HWV_REDACT_MACS="$macs_val"
}
build_redact_env

# Write the embedded synthetic payload helper into RUN_TMP (never touches OUT_DIR/tmp).
cat > "$RUN_TMP/helper.py" <<'HELPER_PY'
import base64, ctypes, fcntl, glob, hashlib, math, os, pathlib, struct, subprocess, sys, zlib

H264_Z_B64 = "eNrtVX9sE3UUf9eVroOFtewHoHV+HUYX2bq7buu6ykk7GBtmCBoFEpFyvV7Xumt7u95YNw12xZkGcWA0ZBGCZ0hAEyHMBEQSSReHI1H/MCi/wh9sLgQksmE0mYGkvmsps/6h//mX717evfd9733eu/d9yQEA1dmSqrgMKnO8QnW5PgYoAKMm1NiI7AL0B77Z/Rm+DPPSafFq680vr19u/3xfzSVyednt6ZjN3kBqCR+RBcLYG4lcb7PZiLe+0U43cuhot2JA3boNrW21DcS9cRVG+gQeHasiUp8o+BVio+n6Whtta8TDgKJIzrq63t5e6/agT4iIXNgakTvrtCrWgBISMSYiKcFIOOokPOfleJYmsuBn64lP8IoRvotlnLSTJlyYE/uiAkvH0I4xDENCAhsQYiTa40WtiUjRPpbRpEf2sYyVxiQUJBSMCT6PhqhleGQu3CmwjJ3wATkS4jyYyhBFFkQxGEXNEXP4eAVb4LtDKH0C5+uPhAXWxtRgRT8XVTxStCsoYeh9gG7JE/H7o4LC1tqIEpAxA4FsRIxEurgAWp7coY1ExSAvzB3QJCxnivDBEKdojQTDiiCLHAbhuVfskbk+Dx8JSVymJZyRInPBMEJgoMxpMX6ZCwkaVK8Q7AwoEmpdQh+6WSaneULBMGJHeSEs8D0K20CTTLo2FFmIBrSB854H/WqJMs/ysp+EvDgZrS80WJvdSpNurRuWttpRlTTczJuLsfZmVKKKILENJCjhmPFK8RawFteNN6jdB8Rx5YTkmyW/euOwr+wAks8ME9uVUYBURdVxybXbPapjys96ye4N0GSB8aXNzc2O5BOFoEvdc4FpMRiSoKNSBWNuh1rQBhn3uSoqtTeewQCjccytQexM6L3Ld02SoSHf1NTUJOOC1pMOKPqlDah1n+SS3h/sMEEx5V1eqDeOWUzLzFs2VhnPApMq7n4PKZnYJkFNyRhQlASBOBALrFhd+n3K8BzS6VvHTvf354s8C/nmzXyRZ2l85Ei+yLM0PngwX+RZ/7fw37Swvwzm3eVxYX+QwPTyCaS33SmLLvoIjRuph82JzQ4dNbwzTpYmB7xks3PhODQePXr02IrVK2+YE9QOAsaCeAPGmqHIqa+KL7nenAFJgAX0FJjoksN6o36xmgJXu2W1xVVq6oYO96jBu9BYX6q2VFPvfPQd4n16bjIO+6ckMD8zBLqBk0inZt+4UaFLqrApuTgJBtfw3pFFFWRCN1JoLN+prqmG8SXXCrqQAqUFcUjMgvGx7QMO1XAB6Z/mdiv71frWQ3EYuopf3XsiQ+Ml6cTxtehYcGpAITVvDib3jpgWmGFEXLQLDNNnLly4WEml1TVFg1A4Bjr1XVjr1N/52nFFo58m0qPb5Nk4tFeZatRJiik0FSW1hh9emPFfmQ/Xnm057NhUSae/mnDx6t3BVnhokErB0O3yMTo9M/NC7aUDT1VTZ+5OZ281Md5RcfGVnovr16PY8q351eFl9zfm9M9LXirWXBorv/2O7/PnNaNev/Ww8VYu6gFnFyG7cH7jiQ5zLneOs/m5Uv1zpeY4m5/Zyi+Gq36k2/6KsFX767o/cDx6fXKgfPq1iZJ0evTJxJ55lfNXlMWqZ56/dmi07W/mWyV6ZYejZWbPnNdIsjAvFv5x58N0evbx2ep/e0xnmu6VvZ57TK4swLaVqcrirBp/+oGqNqH6J7RQ3ZU="
H264_NV12_SHA = "56a4b79deaa8ca2100c41c25e74e50906e6fae17fa37f3c9a56a2960e7b7c829"
H264_NV12_LEN = 2211840

H265_Z_B64 = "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"
H265_NV12_SHA = "f6a3c5198e5767bc743087f89d622f0d85c1d7b93c7bd67501f70ca7284e1113"
H265_NV12_LEN = 2211840

AV1_Z_B64 = "eNqTcr2/eLFTWyOj03cg/tTI4vS5kcOpqSM3saQovzg70akdKNTayCQR3JDOyAACbGmCvrNLDuxveZSnut53d3fw6hZRz5VpwWsaF0J4YiHrsoG8j767e4A8oZDD6cFrmpi9IVyZ4N1AySY2rzcQ0xiCGagPQO45vb/laWe0itb1jc38Tg6+Db0+iWVpZsZ6hmZ6hgYG4Y6o/OIlE1L+THKw/9GVfyfvf4Ra6PaZLp0dDk0HwOaBfOQUsr+lmfVS4zqIu5lcrzcyFh/t+CM3173/cBjvnEYGpa1zmkvzUjoaGdpaw+IdwwybGxmVHze3sH59yPBg2oYmpoZdTYwNsxqZQjd0hG5sZA3d2cgY+q6RARYSTAwMyYumNDLyMHDxAbk8R/7Xm+1z4eAQEYCqYLzIMAqGFwDlDoe2/S1n7S+rFRcvSD7QkH5iluvidlc/Z38X1yCXdrRkWnwr+UB3MiLZpZ9Yiqx6BlB1MlC1kQlItUJOZlJifq5uYplh+omFros7XEKDHEM8/f1c2icbGFiBkZ6ZARQwyDtvK3XK3d9SuuLA3eeNDIsd5zcyMDSgp0WjDmYRBsULBgws4owM0w/dVak7FWY9Y+6yVa6S/1ospY9vbTLsfXH0rdfRcl3lOn/pLcXnn/0TcXdguhuYnMNcdetfWiSb0pK6V0Iyz7rmNq7+d+Kpq+q79qe/GjvDLItjf3os1K+8HfAqPELAtP6Q/sNepY0hq+a1sJ3QDZAI71us9Ux8H5PODqfDMq4TzBqvKK3bv/LLZNYUtz96ty08U6w4kuKiZrlprg07ucRZcH74z3Kb9yxvC4sm/P51maHN+Nfu7HUOqV2LvAOWSKdbPgjdumXB5+w9l2RvhPHMdUvo+xsZUGMhXdJhUsv7Nm69ZJHq4m1n3n4Uqj3RF74lwjZjhbCd14G1EfWdr1mCvl+ImLFddF+Z0atFKZm7lL9tO5TZdEVFwnnRlOxZ5hN+NRc92cb64cLuBQe6HU0mN07iTdVkFe6a2fn8vnJv1Gu28513Zp+fck/hrZllyb/eo3/Cly0++z5XOnfqXP+394Re/lVk4Q+bGRXcs33JY77z3+UXZk6ZaB/wJmzbyTbvWoYrTxYcVv9YOytSrLvHYfHVRoYUBiNpRaYCBWDpsISBiYOBqYFBgWGm8qr1uSlXLwkrGEloMhY4MAgILr4BknRgKGCY8/LktdJDDUYSxowPGRgc2iYwcCgwcDEwHoDJLG5vZDjBIMW4YvGsRkYdBiMRY2YllgMMbf0NQIWcIIVXrh5YPL+RcQKDkaQxCwPHDAaYIQwNDB/7dIV1bzc9WLy4kfELg5GsMesRjpkMbAgFC7ffrZkuEXGOxdZCCFQbTN/fsrny8s/d/ZsbGbZ3AWuhj03M1z80cgIA7CDN8A=="
AV1_NV12_SHA = "140df307d0ddd902e59435b1afe15646fa5e6850b909c2bf081b98b93fda48a3"
AV1_NV12_LEN = 2211840

JPEG_Z_B64 = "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"
JPEG_NV12_SHA = "35ffd1b1479427b2180ac13ce0de5f8ac97fba601996d2855910ceb2c1a3cb2a"
JPEG_NV12_LEN = 460800

ANE_ADD128_Z_B64 = "eNrt201LG0EYwPHZqFUD8aW1tIUetraUHhMIRYTSjTXWirZSpIiXEDSYgBqJa2u9uNJLj0La4tFP0o/g5+it19KLndmZ3eyuiVoIpcL/J08mu5OdPFkTnMfNnP7++d0TQvTLSMkYkjGRlzfCVjfinoxZGaXSYuFlcaX49o2Ic8Sles04x/44M+8W5l9NRbqz/q3X/lgrEjf841frWztu2H+V8YYinQ8S43fMy7s4r5SJVl5rZbcsOuflXZzXw6vmJawuny/rr8/XD3+cpeLyUqTDS4zjhK/b12ciFebhVvbc6PlqP17Wao2n8jrO680nibzOv874eM6hyc/k5RT0+Qk8bvO2Vp+Au4n3VS3bod/8fuud+s15ruVan4mTAd2OpyLnL5lv98TH8xLbouvPBwAALpP4+6/mBfOJeZ1yZuj7cj400H64kcg4IjLvUvN8/xDn/oxqBs12MP5mubYVHDebEaJHtnM9ulWPmcjoxz3L6PlcMNf0TFgdX1+iteJ5BfvV7ueZzvNbAAAAAPhf+PXTXvhvYuooAAAAALhKHbUffl3Gr6MWE3VU6h/VUTPUUQAAAACuSx310anvutu7brg6QX/nT63rKbwuvrDf59KNyk6l3Fitlqof9kqr9c3t2kaloTrS9kJ9bXejYqtHTqYH7aVyY73iTtrV3NP1tF8vqTUOy3ldk32WbdrUTcO6psoG9duwv85Bb6vvIQ73+BWWzqmWVdmF9R4AAACA7jt/fWTW31c1S4eqv85ivWq9kHM7uLZixa6z9HmFr9Ftz0z+75hjp5q9h6eyPQ2eWMZKU4icLSwVhSMhGtaiH8Wjg+PYYnYZjhffVrEvH+vIO86ormqmx8Sh2p+zs5bzbeTTTbn3RP5oB8Lqt+zpZmu5/VxTPAruT33xwv3OLTGu1r4XTOuMifHcBZeTAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADX2x8v8Z46"

#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-2.0-only
"""Build the four host-built H16 LOAD sections for one H16G or H17 HWX.

H16_LOAD (ABI 3) takes the original HWX plus four sections that the host
builds from it: generic, operation, procedure and text properties. This
derives them from the HWX alone:

- generic: a 0x208-byte header (magic 1, version 0x10, buffer count at
  0x204) and one 0x30-byte entry per surface in HWX segment order. Each
  entry names its buffer ID, its type (0 input, 1 output), its direction
  (1 input, 2 output) and its size. The output gets ID 4 and the inputs
  5, 6, ... in segment order. A program with a __DATA scratch (a linked
  program's DRAM edges) gets one more entry, last, typed as an input of
  the __bss size with the next input ID; the kernel binds it to private
  memory. EXECUTE names buffers by these IDs.
- operation: one record whose BAR references bind every slot the task
  stream references. A slot takes its base from the program descriptor
  qword at +0x10 * (slot + 1); a surface base binds that surface's buffer
  ID, the __DATA base binds the scratch ID, the __KERN_0 base binds the
  kernel resource index 1007, and a zero base (a config-word slot) stays
  unbound.
- procedure: the fixed one-procedure form.
- text properties: one segment covering the whole __TEXT,__text stream,
  with one block per task.

The section layouts follow libane's section builder (omarchy-ane, MIT,
Copyright 2026 Joshua Warren) and the H16/H17 program facts; the kernel
validates the generic section against the HWX before LOAD.

  h16-sections.py --hwx program.hwx --out-dir DIR
"""

import argparse
import pathlib
import struct
import sys

GENERIC_MAGIC = 1
GENERIC_VERSION = 0x10
GENERIC_HEADER = 0x208
GENERIC_ENTRY = 0x30
OPERATION_RECORD = 0x40c
OPERATION_REFS_MAX = (OPERATION_RECORD - 0x0c) // 8
RESOURCE_KERNEL = 1007
FIRST_OUTPUT_ID = 4
# Mach-O CPU subtype to the u32 that opens the task stream.
PROLOGUE = {7: 1, 9: 0}
SECTION_NAMES = ("generic.bin", "operation.bin", "procedure.bin", "text-properties.bin")
# Byte ranges of the H16 register image that task records may name.
REGISTERS = ((0x0000, 0x005c), (0x4100, 0x41a4), (0x44d0, 0x44d4), (0x4500, 0x453c),
             (0x4900, 0x4930), (0x4d00, 0x4e44), (0x5100, 0x5154), (0x5500, 0x5620),
             (0x5900, 0x5930))


class HwxError(ValueError):
    pass


def u32(b, o):
    return struct.unpack_from("<I", b, o)[0]


def u64(b, o):
    return struct.unpack_from("<Q", b, o)[0]


def cstr(b):
    return b.split(b"\0", 1)[0].decode()


def parse(hwx):
    """Surfaces in segment order, the text and kernel sections, the program descriptor."""
    if len(hwx) < 32 or u32(hwx, 0) != 0xbeefface or u32(hwx, 8) not in PROLOGUE:
        raise HwxError("not an H16G or H17 HWX")
    surfaces, text, kernel, scratch, descriptor, tensors = [], None, None, None, None, {}
    pos = 32
    for _ in range(u32(hwx, 16)):
        cmd, size = u32(hwx, pos), u32(hwx, pos + 4)
        if size < 8 or pos + size > len(hwx):
            raise HwxError("truncated load command")
        if cmd == 0x19:
            segment = cstr(hwx[pos + 8:pos + 24])
            vm, vmsize = u64(hwx, pos + 24), u64(hwx, pos + 32)
            prot = u32(hwx, pos + 60)
            for i in range(u32(hwx, pos + 64)):
                at = pos + 72 + 80 * i
                name = cstr(hwx[at:at + 16])
                svm, ssize, soff = u64(hwx, at + 32), u64(hwx, at + 40), u32(hwx, at + 48)
                if segment == "__FVMLIB":
                    if prot not in (1, 2):
                        raise HwxError("surface segment is neither input nor output")
                    surfaces.append({"vm": svm, "allocation": vmsize, "direction": prot})
                elif segment == "__TEXT" and name == "__text":
                    text = (svm, ssize, soff)
                elif segment == "__KERN_0" and name == "__kern_0":
                    kernel = (svm, ssize, soff)
                elif segment == "__DATA" and name == "__bss":
                    if prot != 3:
                        raise HwxError("scratch segment is not read/write")
                    scratch = (svm, ssize)
        elif cmd == 4 and u32(hwx, pos + 8) == 4:
            descriptor = pos
        elif cmd == 4 and u32(hwx, pos + 8) == 3:
            shortoff = u32(hwx, pos + 0x7c)
            n, batch = u32(hwx, pos + 0x28), u64(hwx, pos + 0x50)
            tensors[cstr(hwx[pos + shortoff:pos + size])] = (u32(hwx, pos + 0x14), n * batch)
        elif cmd == 0x40:
            vm, name = u64(hwx, pos + 16), cstr(hwx[pos + 24:pos + size])
            for s in surfaces:
                if s["vm"] == vm:
                    s["name"] = name
        pos += size
    if text is None or descriptor is None or len(surfaces) < 2:
        raise HwxError("HWX lacks a task stream, program descriptor or surfaces")
    for s in surfaces:
        direction, span = tensors.get(s.get("name"), (None, None))
        if direction != s["direction"] or not span or span > s["allocation"]:
            raise HwxError("surface %s has no matching tensor" % s.get("name"))
        s["span"] = span
    if sum(s["direction"] == 2 for s in surfaces) != 1:
        raise HwxError("an H16 program has exactly one output")
    return surfaces, text, kernel, scratch, descriptor


def register_valid(word):
    return any(start <= word * 4 < end for start, end in REGISTERS)


def walk(stream, prologue):
    """Count the tasks and collect the BAR slots their records reference."""
    if len(stream) < 16 or len(stream) % 4 or u32(stream, 0) != prologue or any(stream[4:16]):
        raise HwxError("task stream lacks the prologue of its target")
    pos, tasks, slots = 16, 0, set()
    while pos < len(stream):
        words = (u32(stream, pos) >> 16) & 0x7ff
        if not words:
            if any(stream[pos:pos + 16]):
                raise HwxError("nonzero padding in the task stream")
            pos += 16
            continue
        end = pos + 4 * words
        header = 10 if (u32(stream, pos + 32) & 3) == 3 else 9
        if words < header or end > len(stream):
            raise HwxError("task overruns the stream")
        rec = pos + 4 * header
        while rec < end:
            h = u32(stream, rec)
            rec += 4
            if h & (1 << 31):
                count = 1 + bin((h >> 15) & 0xffff).count("1")
            else:
                count = ((h >> 15) & 0x3f) + 1
                if h & (1 << 29):
                    slots.add((h >> 23) & 0x3f)
            if not register_valid(h & 0x7fff) or rec + 4 * count > end:
                raise HwxError("task record outside the register image")
            rec += 4 * count
        pos = (end + 15) & ~15
        tasks += 1
    if not tasks:
        raise HwxError("task stream has no task")
    return tasks, slots


def build(hwx):
    """Return the four sections, in H16_LOAD kind order, and the buffer IDs."""
    surfaces, (text_vm, text_size, text_off), kernel, scratch, descriptor = parse(hwx)
    stream = hwx[text_off:text_off + text_size]
    tasks, slots = walk(stream, PROLOGUE[u32(hwx, 8)])

    inputs = iter(range(FIRST_OUTPUT_ID + 1, 0x3d))
    for s in surfaces:
        s["id"] = FIRST_OUTPUT_ID if s["direction"] == 2 else next(inputs)
    entries = [(s["id"], s["direction"], s["allocation"]) for s in surfaces]
    scratch_id = None
    if scratch:
        scratch_id = next(inputs)
        entries.append((scratch_id, 1, scratch[1]))

    generic = bytearray(GENERIC_HEADER + GENERIC_ENTRY * len(entries))
    struct.pack_into("<II", generic, 0, GENERIC_MAGIC, GENERIC_VERSION)
    struct.pack_into("<I", generic, 0x204, len(entries))
    for k, (ident, direction, size) in enumerate(entries):
        e = GENERIC_HEADER + GENERIC_ENTRY * k
        struct.pack_into("<III", generic, e, 1, ident, direction - 1)
        struct.pack_into("<I", generic, e + 0x10, direction)
        struct.pack_into("<Q", generic, e + 0x20, size)
        struct.pack_into("<I", generic, e + 0x28, 0xffff)

    refs = []
    for slot in sorted(slots):
        base = u64(hwx, descriptor + 0x10 * (slot + 1))
        if not base:
            continue
        hit = [s["id"] for s in surfaces if s["vm"] == base]
        if hit:
            refs.append((slot, hit[0]))
        elif scratch and base == scratch[0]:
            refs.append((slot, scratch_id))
        elif kernel and base == kernel[0]:
            refs.append((slot, RESOURCE_KERNEL))
        else:
            raise HwxError("BAR slot %d base %#x names no surface, scratch or kernel" %
                       (slot, base))
    if not refs or len(refs) > OPERATION_REFS_MAX:
        raise HwxError("program binds no buffer through a BAR slot")
    operation = bytearray(4 + OPERATION_RECORD)
    struct.pack_into("<I", operation, 0, 1)
    struct.pack_into("<I", operation, 4 + 0x08, len(refs))
    for j, (slot, tag) in enumerate(refs):
        struct.pack_into("<II", operation, 4 + 0x0c + 8 * j, slot, tag)

    procedure = bytearray(0x38)
    struct.pack_into("<IIQQ", procedure, 0, 1, 0, 0x18, 0x20)
    struct.pack_into("<8I", procedure, 0x18, 1, 3, 0, 0, 1, 0, 0xffffffff, 4)

    properties = bytearray(0x28)
    struct.pack_into("<IIII", properties, 0, 1, 0, 0, tasks)
    struct.pack_into("<QQQ", properties, 0x10, 0, 0, text_size)

    sections = [bytes(generic), bytes(operation), bytes(procedure), bytes(properties)]
    ids = {s["name"]: s["id"] for s in surfaces}
    if scratch:
        ids["scratch"] = scratch_id
    return sections, ids, refs, tasks

def write_embedded(name, out_path):
    table = {
        "h264": H264_Z_B64,
        "h265": H265_Z_B64,
        "av1": AV1_Z_B64,
        "jpeg": JPEG_Z_B64,
        "ane_add128": ANE_ADD128_Z_B64,
    }
    raw = zlib.decompress(base64.b64decode(table[name]))
    pathlib.Path(out_path).write_bytes(raw)
    return len(raw)

def gen_synthetic_nv12(w, h, frames, out_path):
    """Deterministic multi-bar + gradient NV12 frames (pure Python, no external encoder)."""
    y_frame = bytearray(w * h)
    uv_frame = bytearray(w * (h // 2))
    bar_y = (235, 210, 170, 145, 106, 81, 41, 16)
    bar_u = (128, 16, 166, 54, 202, 90, 240, 128)
    bar_v = (128, 146, 16, 34, 222, 240, 110, 128)
    with open(out_path, "wb") as fh:
        for f in range(frames):
            shift = (f * 32) % w
            for y in range(h):
                row_off = y * w
                grad = (y * 120) // h
                for x in range(w):
                    b = (((x + shift) % w) * 8) // w
                    y_frame[row_off + x] = max(16, min(235, (bar_y[b] * 3 + grad) // 4))
            for y in range(h // 2):
                row_off = y * w
                for x in range(0, w, 2):
                    b = (((x + shift) % w) * 8) // w
                    uv_frame[row_off + x] = bar_u[b]
                    uv_frame[row_off + x + 1] = bar_v[b]
            fh.write(y_frame)
            fh.write(uv_frame)

def gen_synthetic_nv16(w, h, frames, out_path):
    """Deterministic multi-bar + gradient NV16 frames (4:2:2 semi-planar for ProRes)."""
    y_frame = bytearray(w * h)
    uv_frame = bytearray(w * h)
    bar_y = (235, 210, 170, 145, 106, 81, 41, 16)
    bar_u = (128, 16, 166, 54, 202, 90, 240, 128)
    bar_v = (128, 146, 16, 34, 222, 240, 110, 128)
    with open(out_path, "wb") as fh:
        for f in range(frames):
            shift = (f * 32) % w
            for y in range(h):
                row_off = y * w
                grad = (y * 120) // h
                for x in range(w):
                    b = (((x + shift) % w) * 8) // w
                    y_frame[row_off + x] = max(16, min(235, (bar_y[b] * 3 + grad) // 4))
                for x in range(0, w, 2):
                    b = (((x + shift) % w) * 8) // w
                    uv_frame[row_off + x] = bar_u[b]
                    uv_frame[row_off + x + 1] = bar_v[b]
            fh.write(y_frame)
            fh.write(uv_frame)

def y_psnr_nv12(path_a, path_b, w, h, frames=1, plane_mult_a=1.5, plane_mult_b=1.5):
    """Compute Y-plane PSNR (dB) across frames between two planar/semi-planar files."""
    a = pathlib.Path(path_a).read_bytes()
    b = pathlib.Path(path_b).read_bytes()
    fsize_a = int(w * h * plane_mult_a)
    fsize_b = int(w * h * plane_mult_b)
    ysize = w * h
    if len(a) < frames * fsize_a or len(b) < frames * fsize_b:
        return -1.0, len(a), len(b)
    sse = 0
    total = frames * ysize
    for f in range(frames):
        ya = a[f * fsize_a : f * fsize_a + ysize]
        yb = b[f * fsize_b : f * fsize_b + ysize]
        for x, y in zip(ya, yb):
            d = x - y
            sse += d * d
    if sse == 0:
        return 99.0, len(a), len(b)
    mse = sse / total
    return 10.0 * math.log10((255.0 * 255.0) / mse), len(a), len(b)

def bilinear_scale_y_ref(nv12_in, sw, sh, dw, dh, frames, out_y):
    src = pathlib.Path(nv12_in).read_bytes()
    fsize = sw * sh * 3 // 2
    out = bytearray()
    for f in range(frames):
        y_in = src[f * fsize : f * fsize + sw * sh]
        for dy in range(dh):
            sy_f = (dy + 0.5) * sh / dh - 0.5
            sy0 = max(0, min(sh - 1, int(math.floor(sy_f))))
            sy1 = min(sh - 1, sy0 + 1)
            fy = max(0.0, sy_f - sy0)
            row0 = sy0 * sw
            row1 = sy1 * sw
            for dx in range(dw):
                sx_f = (dx + 0.5) * sw / dw - 0.5
                sx0 = max(0, min(sw - 1, int(math.floor(sx_f))))
                sx1 = min(sw - 1, sx0 + 1)
                fx = max(0.0, sx_f - sx0)
                v = ((y_in[row0 + sx0] * (1 - fx) + y_in[row0 + sx1] * fx) * (1 - fy) +
                     (y_in[row1 + sx0] * (1 - fx) + y_in[row1 + sx1] * fx) * fy)
                out.append(max(0, min(255, int(round(v)))))
    pathlib.Path(out_y).write_bytes(bytes(out))

def run_ane_proof():
    def ioc(d, nr, sz):
        return (d << 30) | (sz << 16) | (ord("d") << 8) | (0x40 + nr)
    GET_CAPS = struct.Struct("<10IQ")
    GET_CAPS_LEG = struct.Struct("<8I")
    SECTION_ST = struct.Struct("<IIQ")
    LOAD_ST = struct.Struct("<QQQIIII4Q4I")
    BUF_ST = struct.Struct("<QQ")
    EXEC_ST = struct.Struct("<QII")

    nodes = sorted(glob.glob("/dev/accel/accel*"))
    if not nodes:
        print("STATUS_NOTE=no /dev/accel/accel* node found")
        return 1
    fd = None
    used_node = None
    abi = chip = 0
    open_errs = []
    for node in nodes:
        try:
            cand = os.open(node, os.O_RDWR | os.O_CLOEXEC)
        except OSError as e:
            open_errs.append(f"{node}:{e.strerror}")
            continue
        caps = bytearray(GET_CAPS.size)
        try:
            fcntl.ioctl(cand, ioc(3, 0x00, GET_CAPS.size), caps)
            vals = GET_CAPS.unpack(caps)
            abi, chip = vals[2], vals[3]
            fd, used_node = cand, node
            print(f"ANE_CAPS node={node} abi={abi} chip=H{chip} max_surf={vals[8]} max_out={vals[9]} flags=0x{vals[10]:x}")
            break
        except OSError:
            caps = bytearray(GET_CAPS_LEG.size)
            try:
                fcntl.ioctl(cand, ioc(3, 0x00, GET_CAPS_LEG.size), caps)
                vals = GET_CAPS_LEG.unpack(caps)
                abi, chip = vals[2], vals[3]
                fd, used_node = cand, node
                print(f"ANE_CAPS node={node} abi={abi} chip=H{chip}")
                break
            except OSError:
                os.close(cand)
    if fd is None:
        print(f"OPEN_ERRORS={open_errs}")
        print(f"STATUS_NOTE=cannot open/query ANE accel node ({' '.join(open_errs) or 'none'})")
        return 1
    try:
        if abi != 3 or chip not in (16, 17):
            print(f"STATUS_NOTE=ane_abi{abi}_H{chip}_not_covered_by_h16_h17_add128_fixture")
            return 10
        raw = bytearray(zlib.decompress(base64.b64decode(ANE_ADD128_Z_B64)))
        if chip == 17:
            struct.pack_into("<I", raw, 0x08, 9)           # H17 CPU subtype
            struct.pack_into("<I", raw, 16384 + 0 * 4, 0)  # H17 prologue
            struct.pack_into("<I", raw, 16384 + 75 * 4, 0x01000021) # H17 resDepCode
        hwx = bytes(raw)
        built, ids, refs, _ = build(hwx)
        sections = ((1, built[0]), (2, built[1]), (3, built[2]), (4, built[3]))
        keep = []
        hwx_buf = ctypes.create_string_buffer(hwx, len(hwx))
        tbl = bytearray()
        for k, b in sections:
            cb = ctypes.create_string_buffer(b, len(b))
            keep.append(cb)
            tbl += SECTION_ST.pack(k, len(b), ctypes.addressof(cb))
        tbl_buf = ctypes.create_string_buffer(bytes(tbl), len(tbl))
        load = bytearray(LOAD_ST.pack(
            ctypes.addressof(hwx_buf), len(hwx),
            ctypes.addressof(tbl_buf), len(sections),
            0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0
        ))
        fcntl.ioctl(fd, ioc(3, 0x07, LOAD_ST.size), load)
        f = LOAD_ST.unpack(load)
        cnt, sizes, dirs = f[5], f[7:11][:f[5]], f[11:15][:f[5]]
        print(f"H16_LOAD OK: node={used_node} surfaces={cnt} sizes={sizes} dirs={dirs}")
        if cnt != 3 or sorted(dirs) != [1, 1, 2] or set(sizes) != {32768}:
            print("STATUS_NOTE=unexpected add128 surface layout")
            return 1
        a_vals = [((i % 17) * 0.5 - 4.0) for i in range(16384)]
        b_vals = [((i % 13) * 0.25 + 1.0) for i in range(16384)]
        a_bytes = struct.pack("<16384e", *a_vals)
        b_bytes = struct.pack("<16384e", *b_vals)
        exp_bytes = struct.pack("<16384e", *[x + y for x, y in zip(a_vals, b_vals)])
        inp = iter([a_bytes, b_bytes])
        bufs = [ctypes.create_string_buffer(next(inp) if d == 1 else b"\xff" * 32768, 32768) for d in dirs]
        out_buf = bufs[list(dirs).index(2)]
        btbl = ctypes.create_string_buffer(b"".join(BUF_ST.pack(ctypes.addressof(b), 32768) for b in bufs), cnt * BUF_ST.size)
        exact_runs = 0
        for r in range(5):
            ctypes.memset(out_buf, 0xff, 32768)
            fcntl.ioctl(fd, ioc(1, 0x08, EXEC_ST.size), EXEC_ST.pack(ctypes.addressof(btbl), cnt, 0))
            got = out_buf.raw
            if got == exp_bytes:
                exact_runs += 1
            else:
                bad = sum(1 for x, y in zip(got, exp_bytes) if x != y)
                print(f"RUN_{r}_MISMATCH bad_bytes={bad}")
        digest = hashlib.sha256(out_buf.raw).hexdigest()[:16]
        print(f"ANE_EXEC exact_runs={exact_runs}/5 lanes=16384 out_sha256={digest}")
        if exact_runs == 5:
            print(f"STATUS_NOTE=H{chip} add128_fp16 5/5 bit-exact (16384/16384 lanes, sha256={digest})")
            return 0
        print(f"STATUS_NOTE=H{chip} add128_fp16 mismatch ({exact_runs}/5 exact)")
        return 1
    except OSError as e:
        print(f"ANE_IOCTL_ERROR: {e}")
        print(f"STATUS_NOTE=ANE ioctl failed: {e}")
        return 1
    finally:
        os.close(fd)

def run_sme_check():
    libc = ctypes.CDLL("libc.so.6", use_errno=True)
    libc.getauxval.restype = ctypes.c_ulong
    libc.getauxval.argtypes = [ctypes.c_ulong]
    hwcap = libc.getauxval(16)
    hwcap2 = libc.getauxval(26)
    sme = (hwcap2 >> 23) & 1
    sme2 = (hwcap2 >> 37) & 1
    sme2p1 = (hwcap2 >> 38) & 1
    mte = (hwcap2 >> 18) & 1
    ctypes.set_errno(0)
    vl = libc.prctl(64, 0, 0, 0, 0) # PR_SME_GET_VL = 64
    err = ctypes.get_errno()
    cpuinfo = pathlib.Path("/proc/cpuinfo").read_text(errors="replace")
    feat_line = next((l for l in cpuinfo.splitlines() if l.startswith("Features")), "")
    cpu_sme = [t for t in feat_line.split() if t.startswith("sme")]
    dt_compat = ""
    if pathlib.Path("/proc/device-tree/compatible").is_file():
        dt_compat = pathlib.Path("/proc/device-tree/compatible").read_bytes().replace(b"\x00", b",").decode(errors="replace")
    print(f"AT_HWCAP=0x{hwcap:x}")
    print(f"AT_HWCAP2=0x{hwcap2:x}")
    print(f"HWCAP2_SME={sme} HWCAP2_SME2={sme2} HWCAP2_SME2P1={sme2p1} HWCAP2_MTE={mte}")
    print(f"PR_SME_GET_VL={vl} errno={err}")
    print(f"CPUINFO_SME_TOKENS={' '.join(cpu_sme) if cpu_sme else 'none'}")
    print(f"DT_COMPAT={dt_compat}")
    if sme == 1 and vl > 0:
        pid = os.fork()
        if pid == 0:
            cvl = libc.prctl(64, 0, 0, 0, 0)
            os._exit(0 if cvl == vl else 1)
        _, st = os.waitpid(pid, 0)
        fork_ok = os.WIFEXITED(st) and os.WEXITSTATUS(st) == 0
        print(f"FORK_VL_RETAIN={fork_ok}")
        if fork_ok:
            print(f"STATUS_NOTE=AT_HWCAP2=0x{hwcap2:x} SME=1 SME2={sme2} SVL={vl}B fork=PASS")
            return 0
        print(f"STATUS_NOTE=AT_HWCAP2=0x{hwcap2:x} SME=1 SVL={vl}B fork=FAIL")
        return 1
    if any(tok in dt_compat for tok in ("t8132", "t6040", "t6041", "t8140", "t8142", "t6050", "t6051", "t8152")):
        print(f"STATUS_NOTE=AT_HWCAP2=0x{hwcap2:x} HWCAP2_SME=0 PR_SME_GET_VL={vl} (SME default-off; boot with id_aa64pfr1.sme=2 to verify opt-in)")
        return 10
    print(f"STATUS_NOTE=AT_HWCAP2=0x{hwcap2:x} HWCAP2_SME=0 (CPU without SME)")
    return 11

if __name__ == "__main__":
    cmd = sys.argv[1]
    if cmd == "extract":
        n = write_embedded(sys.argv[2], sys.argv[3])
        print(f"EXTRACTED {sys.argv[2]} bytes={n}")
    elif cmd == "sha-check":
        got_b = pathlib.Path(sys.argv[2]).read_bytes()
        want_sha = {"h264": H264_NV12_SHA, "h265": H265_NV12_SHA, "av1": AV1_NV12_SHA, "jpeg": JPEG_NV12_SHA}[sys.argv[3]]
        want_len = {"h264": H264_NV12_LEN, "h265": H265_NV12_LEN, "av1": AV1_NV12_LEN, "jpeg": JPEG_NV12_LEN}[sys.argv[3]]
        got_sha = hashlib.sha256(got_b).hexdigest()
        print(f"SHA_CHECK kind={sys.argv[3]} bytes={len(got_b)}/{want_len} got={got_sha[:16]} want={want_sha[:16]}")
        sys.exit(0 if len(got_b) == want_len and got_sha == want_sha else 1)
    elif cmd == "gen-nv12":
        gen_synthetic_nv12(int(sys.argv[2]), int(sys.argv[3]), int(sys.argv[4]), sys.argv[5])
    elif cmd == "gen-nv16":
        gen_synthetic_nv16(int(sys.argv[2]), int(sys.argv[3]), int(sys.argv[4]), sys.argv[5])
    elif cmd == "psnr":
        db, la, lb = y_psnr_nv12(sys.argv[2], sys.argv[3], int(sys.argv[4]), int(sys.argv[5]), int(sys.argv[6]), float(sys.argv[7]), float(sys.argv[8]))
        min_db = float(sys.argv[9])
        print(f"PSNR={db:.2f}dB min={min_db:.1f}dB bytes_a={la} bytes_b={lb}")
        sys.exit(0 if db >= min_db else 1)
    elif cmd == "scale-ref":
        bilinear_scale_y_ref(sys.argv[2], int(sys.argv[3]), int(sys.argv[4]), int(sys.argv[5]), int(sys.argv[6]), int(sys.argv[7]), sys.argv[8])
    elif cmd == "ane":
        sys.exit(run_ane_proof())
    elif cmd == "sme":
        sys.exit(run_sme_check())
HELPER_PY

run_isolated_sanitized() {
  local step_name="$1"
  local timeout_sec="$2"
  local script_body="$3"
  local log_path="$OUT_DIR/logs/${step_name}.log"

  python3 - "$timeout_sec" "$log_path" "$script_body" <<'RUNNER_PY' &
import os, re, signal, subprocess, sys, threading, time

timeout_s = int(sys.argv[1])
log_path = sys.argv[2]
body = sys.argv[3]

exact_literals = []
for key, repl in [
    ("HWV_REDACT_SERIAL", "[serial-redacted]"),
    ("HWV_REDACT_HOME", "[home-redacted]"),
]:
    v = os.environ.get(key, "").strip()
    if len(v) >= 3:
        exact_literals.append((v, repl))
for v in os.environ.get("HWV_REDACT_SSIDS", "").split("|"):
    v = v.strip()
    if len(v) >= 2:
        exact_literals.append((v, "[ssid-redacted]"))
for v in os.environ.get("HWV_REDACT_MACS", "").split("|"):
    v = v.strip()
    if len(v) >= 8:
        exact_literals.append((v, "[mac-redacted]"))

word_literals = []
host_v = os.environ.get("HWV_REDACT_HOST", "").strip()
if len(host_v) >= 3:
    word_literals.append((host_v, "[host-redacted]"))
user_v = os.environ.get("HWV_REDACT_USER", "").strip()
if len(user_v) >= 3 and user_v not in ("root", "user"):
    word_literals.append((user_v, "[user-redacted]"))

PARTS_OK = {
    "H264", "H265", "HEVC", "NV12", "NV16", "AV1", "JPEG", "MJPG", "PRORES",
    "T6050", "T6040", "T8132", "T8122", "T8112", "T6000", "T8140",
    "J775D", "K114S", "J616S", "J713", "J615", "J413", "J473", "J316S", "J700",
}

RX_RULES = [
    (re.compile(r"\b[0-9A-Fa-f]{2}([:-][0-9A-Fa-f]{2}){5}\b"), "[mac-redacted]"),
    (re.compile(r"\b(10(\.\d{1,3}){3}|192\.168(\.\d{1,3}){2}|172\.(1[6-9]|2\d|3[01])(\.\d{1,3}){2}|100\.(6[4-9]|[7-9]\d|1[01]\d|12[0-7])(\.\d{1,3}){2})\b"), "[ip-redacted]"),
    (re.compile(r"(?i)(?:\b(?:[0-9a-f]{1,4}:){3,7}[0-9a-f]{1,4}\b|\b(?:[0-9a-f]{1,4}:){1,7}:(?:[0-9a-f]{1,4}:?){0,6}\b|::(?:[0-9a-f]{1,4}:?){1,7}\b)"), "[ipv6-redacted]"),
    (re.compile(r"\b[0-9a-fA-F]{8}(?:-[0-9a-fA-F]{4}){3}-[0-9a-fA-F]{12}\b"), "[uuid-redacted]"),
    (re.compile(r"[\w.+-]+@[\w-]+\.\w+"), "[email-redacted]"),
    (re.compile(r"(?i)(SSID\s*[:=]\s*).*$"), r"\1[ssid-redacted]"),
    (re.compile(r"/(?:home|Users)/[^/\s]+"), "/[home-redacted]"),
]
RX_SERIAL = re.compile(r"(?<![\w./-])(?=[A-Z0-9]*[A-Z])(?=(?:[A-Z]*\d){2})[A-Z0-9]{10,12}(?![\w./-])")

def sanitize_line(line):
    s = line
    for lit, repl in exact_literals:
        s = re.sub(re.escape(lit), repl, s, flags=re.IGNORECASE)
    for lit, repl in word_literals:
        s = re.sub(r"(?<![A-Za-z0-9_])" + re.escape(lit) + r"(?![A-Za-z0-9_])", repl, s, flags=re.IGNORECASE)
    for rx, repl in RX_RULES:
        s = rx.sub(repl, s)
    def scrub_serial(m):
        tok = m.group(0)
        return tok if tok in PARTS_OK else "[serial-redacted]"
    return RX_SERIAL.sub(scrub_serial, s)

proc = subprocess.Popen(
    ["bash", "-c", body],
    stdin=subprocess.DEVNULL,
    stdout=subprocess.PIPE,
    stderr=subprocess.STDOUT,
    text=True,
    errors="replace",
    preexec_fn=os.setpgrp,
)
pgid = proc.pid
stop_event = threading.Event()
timed_out = [False]
interrupted = [False]

def pgid_alive():
    if proc.poll() is None:
        return True
    try:
        os.killpg(pgid, 0)
        return True
    except ProcessLookupError:
        return False
    except PermissionError:
        return True

def kill_group(wait_sec=3.0):
    try:
        os.killpg(pgid, signal.SIGTERM)
    except (ProcessLookupError, PermissionError):
        return
    deadline = time.monotonic() + wait_sec
    while time.monotonic() < deadline:
        if not pgid_alive():
            return
        time.sleep(0.1)
    try:
        os.killpg(pgid, signal.SIGKILL)
    except (ProcessLookupError, PermissionError):
        pass

def on_signal(_signum, _frame):
    interrupted[0] = True
    stop_event.set()
    kill_group(wait_sec=3.0)

signal.signal(signal.SIGINT, on_signal)
signal.signal(signal.SIGTERM, on_signal)

def watchdog():
    if not stop_event.wait(timeout_s):
        timed_out[0] = True
        stop_event.set()
        kill_group(wait_sec=5.0)

wt = threading.Thread(target=watchdog, daemon=True)
wt.start()

with open(log_path, "w", encoding="utf-8") as fh:
    assert proc.stdout is not None
    try:
        for raw_line in proc.stdout:
            fh.write(sanitize_line(raw_line))
            fh.flush()
    except Exception:
        pass

rc = proc.wait()
stop_event.set()
wt.join(timeout=1)

if interrupted[0]:
    with open(log_path, "a", encoding="utf-8") as fh:
        fh.write("\n[INTERRUPTED; process group terminated]\n")
    sys.exit(130)
if timed_out[0] and rc != 0:
    with open(log_path, "a", encoding="utf-8") as fh:
        fh.write(f"\n[TIMEOUT after {timeout_s}s; process group terminated]\n")
    sys.exit(124)
sys.exit(rc)
RUNNER_PY
  ACTIVE_RUNNER_PID=$!
  wait "$ACTIVE_RUNNER_PID"
  local rc=$?
  ACTIVE_RUNNER_PID=""
  return "$rc"
}

step_script() {
  local step="$1"
  case "$step" in
    video) cat <<'EOF'
set -u
AVD_NODE=""
for s in /sys/class/video4linux/video*; do
  [ -r "$s/name" ] || continue
  if grep -qi 'avd' "$s/name" 2>/dev/null; then
    AVD_NODE="/dev/$(basename "$s")"
    echo "AVD_NODE=$AVD_NODE name=$(cat "$s/name")"
    break
  fi
done
if [ -z "$AVD_NODE" ]; then
  echo "STATUS_NOTE=no AVD V4L2 node found"
  exit 1
fi
RUN_PREFIX=""
[ ! -r "$AVD_NODE" ] && RUN_PREFIX="sudo -n"
if ! command -v gst-launch-1.0 >/dev/null 2>&1 || ! $RUN_PREFIX timeout --foreground --kill-after=5 15 gst-inspect-1.0 v4l2slh264dec >/dev/null 2>&1 || ! $RUN_PREFIX timeout --foreground --kill-after=5 15 gst-inspect-1.0 h264parse >/dev/null 2>&1; then
  echo "STATUS_NOTE=missing gstreamer v4l2slh264dec/h264parse (install gst-plugins-bad)"
  exit 11
fi
H264_IN="${HWV_RUN_TMP}/clip.h264"
H264_OUT="${HWV_RUN_TMP}/hw_h264.nv12"
H265_IN="${HWV_RUN_TMP}/clip.h265"
H265_OUT="${HWV_RUN_TMP}/hw_h265.nv12"
python3 "${HWV_RUN_TMP}/helper.py" extract h264 "$H264_IN"
python3 "${HWV_RUN_TMP}/helper.py" extract h265 "$H265_IN"

if ! DM_PRE=$(sudo -n timeout --foreground --kill-after=5 15 dmesg 2>&1); then
  echo "STATUS_NOTE=sudo dmesg failed before step"
  exit 1
fi
DM_TS=$(printf '%s\n' "$DM_PRE" | awk 'match($0,/^\[ *[0-9]+\.[0-9]+\]/){t=substr($0,2,RLENGTH-2)+0} END{print (t=="" ? -1 : t)}')
$RUN_PREFIX timeout --foreground --kill-after=5 30 gst-launch-1.0 -q filesrc location="$H264_IN" ! h264parse ! v4l2slh264dec ! videoconvert ! video/x-raw,format=I420 ! videoconvert ! video/x-raw,format=NV12 ! filesink location="$H264_OUT" 2>&1
H264_RC=$?
H264_OK=0
if [ "$H264_RC" -eq 0 ] && [ -s "$H264_OUT" ] && python3 "${HWV_RUN_TMP}/helper.py" sha-check "$H264_OUT" h264; then
  H264_OK=1
fi

H265_OK="skipped"
if $RUN_PREFIX timeout --foreground --kill-after=5 15 gst-inspect-1.0 v4l2slh265dec >/dev/null 2>&1 && $RUN_PREFIX timeout --foreground --kill-after=5 15 gst-inspect-1.0 h265parse >/dev/null 2>&1; then
  $RUN_PREFIX timeout --foreground --kill-after=5 30 gst-launch-1.0 -q filesrc location="$H265_IN" ! h265parse ! v4l2slh265dec ! videoconvert ! video/x-raw,format=I420 ! videoconvert ! video/x-raw,format=NV12 ! filesink location="$H265_OUT" 2>&1
  H265_RC=$?
  if [ "$H265_RC" -eq 0 ] && [ -s "$H265_OUT" ] && python3 "${HWV_RUN_TMP}/helper.py" sha-check "$H265_OUT" h265; then
    H265_OK="PASS"
  else
    H265_OK="FAIL"
  fi
fi
$RUN_PREFIX rm -f "$H264_IN" "$H264_OUT" "$H265_IN" "$H265_OUT"

if ! DM=$(sudo -n timeout --foreground --kill-after=5 15 dmesg 2>&1); then
  echo "STATUS_NOTE=sudo dmesg failed"
  exit 1
fi
DM_NEW=$(printf '%s\n' "$DM" | awk -v t="$DM_TS" 'match($0,/^\[ *[0-9]+\.[0-9]+\]/){s=substr($0,2,RLENGTH-2)+0; on=(s>t+0)} on')
FAULTS=$(printf '%s\n' "$DM_NEW" | grep -ciE '(\bapple[-_]avd\b|\bavd\b).*(fault|error|timeout|hang)|dart.*(\bapple[-_]avd\b|\bavd\b)' || true)
echo "AVD_FAULTS=$FAULTS"
echo "STATUS_NOTE=v4l2slh264dec=$([ "$H264_OK" -eq 1 ] && echo BIT_EXACT_PASS || echo FAIL) v4l2slh265dec=$H265_OK faults=$FAULTS"
[ "$H264_OK" -eq 1 ] && [ "$H265_OK" != "FAIL" ] && [ "$FAULTS" -eq 0 ]
EOF
    ;;

    av1) cat <<'EOF'
set -u
AVD_NODE=""
for s in /sys/class/video4linux/video*; do
  [ -r "$s/name" ] || continue
  if grep -qi 'avd' "$s/name" 2>/dev/null; then
    AVD_NODE="/dev/$(basename "$s")"
    echo "AVD_NODE=$AVD_NODE name=$(cat "$s/name")"
    break
  fi
done
if [ -z "$AVD_NODE" ]; then
  echo "STATUS_NOTE=no AVD V4L2 node found"
  exit 1
fi
RUN_PREFIX=""
[ ! -r "$AVD_NODE" ] && RUN_PREFIX="sudo -n"
if command -v v4l2-ctl >/dev/null 2>&1; then
  if ! $RUN_PREFIX timeout --foreground --kill-after=5 15 v4l2-ctl -d "$AVD_NODE" --list-formats-out 2>/dev/null | grep -qi 'AV1'; then
    echo "STATUS_NOTE=AVD on this SoC does not advertise AV1 hardware decode"
    exit 11
  fi
fi
if ! command -v gst-launch-1.0 >/dev/null 2>&1 || ! $RUN_PREFIX timeout --foreground --kill-after=5 15 gst-inspect-1.0 v4l2slav1dec >/dev/null 2>&1 || ! $RUN_PREFIX timeout --foreground --kill-after=5 15 gst-inspect-1.0 av1parse >/dev/null 2>&1 || ! $RUN_PREFIX timeout --foreground --kill-after=5 15 gst-inspect-1.0 matroskademux >/dev/null 2>&1; then
  echo "STATUS_NOTE=missing gstreamer v4l2slav1dec/av1parse/matroskademux (install gst-plugins-bad)"
  exit 11
fi
AV1_IN="${HWV_RUN_TMP}/clip.mkv"
AV1_OUT="${HWV_RUN_TMP}/hw_av1.nv12"
python3 "${HWV_RUN_TMP}/helper.py" extract av1 "$AV1_IN"
if ! DM_PRE=$(sudo -n timeout --foreground --kill-after=5 15 dmesg 2>&1); then
  echo "STATUS_NOTE=sudo dmesg failed before step"
  exit 1
fi
DM_TS=$(printf '%s\n' "$DM_PRE" | awk 'match($0,/^\[ *[0-9]+\.[0-9]+\]/){t=substr($0,2,RLENGTH-2)+0} END{print (t=="" ? -1 : t)}')
$RUN_PREFIX timeout --foreground --kill-after=5 30 gst-launch-1.0 -q filesrc location="$AV1_IN" ! matroskademux ! av1parse ! v4l2slav1dec ! videoconvert ! video/x-raw,format=I420 ! videoconvert ! video/x-raw,format=NV12 ! filesink location="$AV1_OUT" 2>&1
RC=$?
OK=0
if [ "$RC" -eq 0 ] && [ -s "$AV1_OUT" ] && python3 "${HWV_RUN_TMP}/helper.py" sha-check "$AV1_OUT" av1; then
  OK=1
fi
$RUN_PREFIX rm -f "$AV1_IN" "$AV1_OUT"
if ! DM=$(sudo -n timeout --foreground --kill-after=5 15 dmesg 2>&1); then
  echo "STATUS_NOTE=sudo dmesg failed"
  exit 1
fi
DM_NEW=$(printf '%s\n' "$DM" | awk -v t="$DM_TS" 'match($0,/^\[ *[0-9]+\.[0-9]+\]/){s=substr($0,2,RLENGTH-2)+0; on=(s>t+0)} on')
FAULTS=$(printf '%s\n' "$DM_NEW" | grep -ciE '(\bapple[-_]avd\b|\bavd\b).*(fault|error|timeout|hang)|dart.*(\bapple[-_]avd\b|\bavd\b)' || true)
echo "AVD_AV1_FAULTS=$FAULTS"
echo "STATUS_NOTE=v4l2slav1dec=$([ "$OK" -eq 1 ] && echo BIT_EXACT_PASS || echo FAIL) faults=$FAULTS"
[ "$OK" -eq 1 ] && [ "$FAULTS" -eq 0 ]
EOF
    ;;

    jpeg) cat <<'EOF'
set -u
NEED_SUDO=0
JPEG_NODES=0
for s in /sys/class/video4linux/video*; do
  [ -r "$s/name" ] || continue
  if grep -qi 'jpeg' "$s/name" 2>/dev/null; then
    v="/dev/$(basename "$s")"
    [ ! -r "$v" ] && NEED_SUDO=1
    JPEG_NODES=$((JPEG_NODES+1))
    echo "JPEG_NODE=$v name=$(cat "$s/name")"
  fi
done
if [ "$JPEG_NODES" -eq 0 ]; then
  echo "STATUS_NOTE=no Apple JPEG V4L2 node found"
  exit 1
fi
if ! command -v gst-launch-1.0 >/dev/null 2>&1; then
  echo "STATUS_NOTE=gst-launch-1.0 not installed"
  exit 11
fi
RUN_PREFIX=""
[ "$NEED_SUDO" -eq 1 ] && RUN_PREFIX="sudo -n"

REF_NV12="${HWV_RUN_TMP}/jpeg_src.nv12"
HW_JPG="${HWV_RUN_TMP}/hw_enc.jpg"
SW_DEC_ENC="${HWV_RUN_TMP}/sw_dec_enc.nv12"
EMB_JPG="${HWV_RUN_TMP}/emb_ref.jpg"
HW_DEC="${HWV_RUN_TMP}/hw_dec.nv12"
SW_DEC_REF="${HWV_RUN_TMP}/sw_dec_ref.nv12"

python3 "${HWV_RUN_TMP}/helper.py" gen-nv12 640 480 1 "$REF_NV12"
python3 "${HWV_RUN_TMP}/helper.py" extract jpeg "$EMB_JPG"

if ! DM_PRE=$(sudo -n timeout --foreground --kill-after=5 15 dmesg 2>&1); then
  echo "STATUS_NOTE=sudo dmesg failed before step"
  exit 1
fi
DM_TS=$(printf '%s\n' "$DM_PRE" | awk 'match($0,/^\[ *[0-9]+\.[0-9]+\]/){t=substr($0,2,RLENGTH-2)+0} END{print (t=="" ? -1 : t)}')
ENC_OK=0
ENC_FAIL=0
ENC_NOTE="skipped"
if $RUN_PREFIX timeout --foreground --kill-after=5 15 gst-inspect-1.0 v4l2jpegenc >/dev/null 2>&1 && $RUN_PREFIX timeout --foreground --kill-after=5 15 gst-inspect-1.0 rawvideoparse >/dev/null 2>&1; then
  $RUN_PREFIX timeout --foreground --kill-after=5 30 gst-launch-1.0 -q filesrc location="$REF_NV12" ! rawvideoparse format=nv12 width=640 height=480 framerate=1/1 ! v4l2jpegenc ! filesink location="$HW_JPG" 2>&1 || true
  if [ -s "$HW_JPG" ] && command -v ffmpeg >/dev/null 2>&1; then
    ffmpeg -hide_banner -loglevel error -y -i "$HW_JPG" -pix_fmt nv12 -f rawvideo "$SW_DEC_ENC" 2>&1 || true
    PSNR_OUT=$(python3 "${HWV_RUN_TMP}/helper.py" psnr "$REF_NV12" "$SW_DEC_ENC" 640 480 1 1.5 1.5 30.0 2>&1)
    PRC=$?
    echo "JPEG_ENC_CHECK $PSNR_OUT"
    if [ "$PRC" -eq 0 ]; then
      ENC_OK=1
      ENC_NOTE="PASS($(stat -c%s "$HW_JPG")B,$(echo "$PSNR_OUT" | awk '{print $1}'))"
    else
      ENC_FAIL=1
      ENC_NOTE="FAIL"
    fi
  else
    ENC_FAIL=1
    ENC_NOTE="FAIL(no_output_or_ffmpeg)"
  fi
fi

DEC_OK=0
DEC_FAIL=0
DEC_NOTE="skipped"
if $RUN_PREFIX timeout --foreground --kill-after=5 15 gst-inspect-1.0 v4l2jpegdec >/dev/null 2>&1; then
  if $RUN_PREFIX timeout --foreground --kill-after=5 15 gst-inspect-1.0 jpegparse >/dev/null 2>&1; then
    $RUN_PREFIX timeout --foreground --kill-after=5 30 gst-launch-1.0 -q filesrc location="$EMB_JPG" ! jpegparse ! v4l2jpegdec ! video/x-raw,format=NV12 ! filesink location="$HW_DEC" 2>&1 || true
  else
    $RUN_PREFIX timeout --foreground --kill-after=5 30 gst-launch-1.0 -q filesrc location="$EMB_JPG" blocksize=65536 ! image/jpeg,width=640,height=480,framerate=1/1,parsed=true,colorimetry=bt601 ! v4l2jpegdec ! video/x-raw,format=NV12 ! filesink location="$HW_DEC" 2>&1 || true
  fi
  if [ -s "$HW_DEC" ] && command -v ffmpeg >/dev/null 2>&1; then
    ffmpeg -hide_banner -loglevel error -y -i "$EMB_JPG" -pix_fmt nv12 -f rawvideo "$SW_DEC_REF" 2>&1 || true
    PSNR_OUT=$(python3 "${HWV_RUN_TMP}/helper.py" psnr "$HW_DEC" "$SW_DEC_REF" 640 480 1 1.5 1.5 40.0 2>&1)
    PRC=$?
    echo "JPEG_DEC_CHECK $PSNR_OUT"
    if [ "$PRC" -eq 0 ]; then
      DEC_OK=1
      DEC_NOTE="PASS($(stat -c%s "$HW_DEC")B,$(echo "$PSNR_OUT" | awk '{print $1}'))"
    else
      DEC_FAIL=1
      DEC_NOTE="FAIL"
    fi
  else
    DEC_FAIL=1
    DEC_NOTE="FAIL(no_output_or_ffmpeg)"
  fi
fi

$RUN_PREFIX rm -f "$REF_NV12" "$HW_JPG" "$SW_DEC_ENC" "$EMB_JPG" "$HW_DEC" "$SW_DEC_REF"
if ! DM=$(sudo -n timeout --foreground --kill-after=5 15 dmesg 2>&1); then
  echo "STATUS_NOTE=sudo dmesg failed"
  exit 1
fi
DM_NEW=$(printf '%s\n' "$DM" | awk -v t="$DM_TS" 'match($0,/^\[ *[0-9]+\.[0-9]+\]/){s=substr($0,2,RLENGTH-2)+0; on=(s>t+0)} on')
FAULTS=$(printf '%s\n' "$DM_NEW" | grep -ciE 'apple[-_]jpeg.*(fault|error|timeout|hang)|dart.*jpeg' || true)
echo "JPEG_FAULTS=$FAULTS"
echo "STATUS_NOTE=enc=$ENC_NOTE dec=$DEC_NOTE faults=$FAULTS"
if [ "$FAULTS" -gt 0 ] || [ "$ENC_FAIL" -eq 1 ] || [ "$DEC_FAIL" -eq 1 ]; then exit 1; fi
if [ "$ENC_OK" -eq 1 ] && [ "$DEC_OK" -eq 1 ]; then exit 0; fi
if [ "$ENC_OK" -eq 1 ] || [ "$DEC_OK" -eq 1 ]; then exit 10; fi
exit 11
EOF
    ;;

    prores) cat <<'EOF'
set -u
NEED_SUDO=0
NODES=0
for s in /sys/class/video4linux/video*; do
  [ -r "$s/name" ] || continue
  nm=$(cat "$s/name" 2>/dev/null || true)
  if echo "$nm" | grep -qi 'prores'; then
    v="/dev/$(basename "$s")"
    [ ! -r "$v" ] && NEED_SUDO=1
    NODES=$((NODES+1))
    echo "PRORES_NODE=$v name=$nm"
  fi
done
if [ "$NODES" -eq 0 ]; then
  echo "STATUS_NOTE=no Apple ProRes V4L2 node found"
  exit 1
fi
if ! command -v ffmpeg >/dev/null 2>&1; then
  echo "STATUS_NOTE=ffmpeg not installed"
  exit 11
fi
RUN_PREFIX=""
[ "$NEED_SUDO" -eq 1 ] && RUN_PREFIX="sudo -n"

REF_NV16="${HWV_RUN_TMP}/prores_src.nv16"
HW_MOV="${HWV_RUN_TMP}/hw_prores.mov"
DEC_IN_MOV=""
SW_DEC_NV16="${HWV_RUN_TMP}/sw_prores_dec.nv16"
HW_DEC_Y="${HWV_RUN_TMP}/hw_prores_dec.raw"
python3 "${HWV_RUN_TMP}/helper.py" gen-nv16 640 384 5 "$REF_NV16"

if ! DM_PRE=$(sudo -n timeout --foreground --kill-after=5 15 dmesg 2>&1); then
  echo "STATUS_NOTE=sudo dmesg failed before step"
  exit 1
fi
DM_TS=$(printf '%s\n' "$DM_PRE" | awk 'match($0,/^\[ *[0-9]+\.[0-9]+\]/){t=substr($0,2,RLENGTH-2)+0} END{print (t=="" ? -1 : t)}')
ENC_OK=0
ENC_FAIL=0
ENC_NOTE="skipped(no_prores_v4l2m2m_in_ffmpeg)"
if ffmpeg -hide_banner -encoders 2>/dev/null | grep -qw prores_v4l2m2m; then
  ENC_NOTE="FAIL"
  $RUN_PREFIX timeout --foreground --kill-after=5 30 ffmpeg -hide_banner -loglevel warning -y -f rawvideo -pix_fmt nv16 -s 640x384 -r 10 -i "$REF_NV16" -c:v prores_v4l2m2m "$HW_MOV" 2>&1 || true
  if [ -s "$HW_MOV" ]; then
    ffmpeg -hide_banner -loglevel error -y -i "$HW_MOV" -pix_fmt nv16 -f rawvideo "$SW_DEC_NV16" 2>&1 || true
    PSNR_OUT=$(python3 "${HWV_RUN_TMP}/helper.py" psnr "$REF_NV16" "$SW_DEC_NV16" 640 384 5 2.0 2.0 32.0 2>&1)
    if [ $? -eq 0 ]; then
      ENC_OK=1
      DEC_IN_MOV="$HW_MOV"
      ENC_NOTE="PASS($(stat -c%s "$HW_MOV")B,$(echo "$PSNR_OUT" | awk '{print $1}'))"
    else
      ENC_FAIL=1
    fi
    echo "PRORES_ENC_CHECK $PSNR_OUT"
  else
    ENC_FAIL=1
  fi
fi

DEC_OK=0
DEC_FAIL=0
DEC_NOTE="not_run"
if command -v gst-launch-1.0 >/dev/null 2>&1 && $RUN_PREFIX timeout --foreground --kill-after=5 15 gst-inspect-1.0 v4l2proresdec >/dev/null 2>&1 && $RUN_PREFIX timeout --foreground --kill-after=5 15 gst-inspect-1.0 qtdemux >/dev/null 2>&1; then
  if [ -z "$DEC_IN_MOV" ]; then
    SW_MOV="${HWV_RUN_TMP}/sw_prores_ref.mov"
    ffmpeg -hide_banner -loglevel error -y -f rawvideo -pix_fmt nv16 -s 640x384 -r 10 -i "$REF_NV16" -c:v prores_ks -profile:v 2 -pix_fmt yuv422p10le "$SW_MOV" 2>&1 || true
    if [ -s "$SW_MOV" ]; then
      DEC_IN_MOV="$SW_MOV"
      ffmpeg -hide_banner -loglevel error -y -i "$SW_MOV" -pix_fmt nv16 -f rawvideo "$SW_DEC_NV16" 2>&1 || true
    fi
  fi
  if [ -n "$DEC_IN_MOV" ] && [ -s "$SW_DEC_NV16" ]; then
    $RUN_PREFIX timeout --foreground --kill-after=5 30 gst-launch-1.0 -q filesrc location="$DEC_IN_MOV" ! qtdemux ! v4l2proresdec ! video/x-raw,format=NV16 ! filesink location="$HW_DEC_Y" 2>&1 || true
    if [ -s "$HW_DEC_Y" ]; then
      PSNR_OUT=$(python3 "${HWV_RUN_TMP}/helper.py" psnr "$HW_DEC_Y" "$SW_DEC_NV16" 640 384 5 2.0 2.0 40.0 2>&1)
      if [ $? -eq 0 ]; then
        DEC_OK=1
        DEC_NOTE="PASS($(echo "$PSNR_OUT" | awk '{print $1}'))"
      else
        DEC_FAIL=1
        DEC_NOTE="FAIL"
      fi
      echo "PRORES_DEC_CHECK $PSNR_OUT"
    else
      DEC_FAIL=1
      DEC_NOTE="FAIL(no_output)"
    fi
  fi
fi

$RUN_PREFIX rm -f "$REF_NV16" "$HW_MOV" "${HWV_RUN_TMP}/sw_prores_ref.mov" "$SW_DEC_NV16" "$HW_DEC_Y"
if ! DM=$(sudo -n timeout --foreground --kill-after=5 15 dmesg 2>&1); then
  echo "STATUS_NOTE=sudo dmesg failed"
  exit 1
fi
DM_NEW=$(printf '%s\n' "$DM" | awk -v t="$DM_TS" 'match($0,/^\[ *[0-9]+\.[0-9]+\]/){s=substr($0,2,RLENGTH-2)+0; on=(s>t+0)} on')
FAULTS=$(printf '%s\n' "$DM_NEW" | grep -ciE 'apple[-_]prores.*(fault|error|timeout|hang)|dart.*prores' || true)
echo "PRORES_FAULTS=$FAULTS"
echo "STATUS_NOTE=enc=$ENC_NOTE dec=$DEC_NOTE faults=$FAULTS"
if [ "$FAULTS" -gt 0 ] || [ "$ENC_FAIL" -eq 1 ] || [ "$DEC_FAIL" -eq 1 ]; then exit 1; fi
if [ "$ENC_OK" -eq 1 ] && [ "$DEC_OK" -eq 1 ]; then exit 0; fi
if [ "$ENC_OK" -eq 1 ] || [ "$DEC_OK" -eq 1 ]; then exit 10; fi
exit 11
EOF
    ;;

    scaler) cat <<'EOF'
set -u
NEED_SUDO=0
NODES=0
for s in /sys/class/video4linux/video*; do
  [ -r "$s/name" ] || continue
  if grep -qi 'scaler' "$s/name" 2>/dev/null; then
    v="/dev/$(basename "$s")"
    [ ! -r "$v" ] && NEED_SUDO=1
    NODES=$((NODES+1))
    echo "SCALER_NODE=$v name=$(cat "$s/name")"
  fi
done
if [ "$NODES" -eq 0 ]; then
  echo "STATUS_NOTE=no Apple scaler V4L2 node found"
  exit 1
fi
RUN_PREFIX=""
[ "$NEED_SUDO" -eq 1 ] && RUN_PREFIX="sudo -n"
if ! command -v gst-launch-1.0 >/dev/null 2>&1 || ! $RUN_PREFIX timeout --foreground --kill-after=5 15 gst-inspect-1.0 v4l2convert >/dev/null 2>&1 || ! $RUN_PREFIX timeout --foreground --kill-after=5 15 gst-inspect-1.0 rawvideoparse >/dev/null 2>&1; then
  echo "STATUS_NOTE=missing gstreamer v4l2convert/rawvideoparse"
  exit 11
fi
SRC_NV12="${HWV_RUN_TMP}/scaler_src.nv12"
HW_SCALED="${HWV_RUN_TMP}/scaler_hw.nv12"
REF_Y="${HWV_RUN_TMP}/scaler_ref.y"

python3 "${HWV_RUN_TMP}/helper.py" gen-nv12 640 384 5 "$SRC_NV12"
python3 "${HWV_RUN_TMP}/helper.py" scale-ref "$SRC_NV12" 640 384 384 256 5 "$REF_Y"
if ! DM_PRE=$(sudo -n timeout --foreground --kill-after=5 15 dmesg 2>&1); then
  echo "STATUS_NOTE=sudo dmesg failed before step"
  exit 1
fi
DM_TS=$(printf '%s\n' "$DM_PRE" | awk 'match($0,/^\[ *[0-9]+\.[0-9]+\]/){t=substr($0,2,RLENGTH-2)+0} END{print (t=="" ? -1 : t)}')
$RUN_PREFIX timeout --foreground --kill-after=5 30 gst-launch-1.0 -q filesrc location="$SRC_NV12" ! rawvideoparse format=nv12 width=640 height=384 framerate=10/1 ! v4l2convert ! video/x-raw,format=NV12,width=384,height=256 ! filesink location="$HW_SCALED" 2>&1
RC=$?
OK=0
PNOTE="FAIL"
if [ "$RC" -eq 0 ] && [ -s "$HW_SCALED" ]; then
  PSNR_OUT=$(python3 "${HWV_RUN_TMP}/helper.py" psnr "$HW_SCALED" "$REF_Y" 384 256 5 1.5 1.0 30.0 2>&1)
  if [ $? -eq 0 ]; then
    OK=1
    PNOTE="PASS($(stat -c%s "$HW_SCALED")B,$(echo "$PSNR_OUT" | awk '{print $1}'))"
  fi
  echo "SCALER_CHECK $PSNR_OUT"
fi
$RUN_PREFIX rm -f "$SRC_NV12" "$HW_SCALED" "$REF_Y"
if ! DM=$(sudo -n timeout --foreground --kill-after=5 15 dmesg 2>&1); then
  echo "STATUS_NOTE=sudo dmesg failed"
  exit 1
fi
DM_NEW=$(printf '%s\n' "$DM" | awk -v t="$DM_TS" 'match($0,/^\[ *[0-9]+\.[0-9]+\]/){s=substr($0,2,RLENGTH-2)+0; on=(s>t+0)} on')
FAULTS=$(printf '%s\n' "$DM_NEW" | grep -ciE 'apple[-_]scaler.*(fault|error|timeout|hang)|dart.*scaler' || true)
echo "SCALER_FAULTS=$FAULTS"
echo "STATUS_NOTE=v4l2convert_640x384_to_384x256=$PNOTE faults=$FAULTS"
[ "$OK" -eq 1 ] && [ "$FAULTS" -eq 0 ]
EOF
    ;;

    ane) cat <<'EOF'
set -u
USE_SUDO=0
for n in /dev/accel/accel*; do
  [ -e "$n" ] && [ ! -w "$n" ] && USE_SUDO=1
done
if ! DM_PRE=$(sudo -n timeout --foreground --kill-after=5 15 dmesg 2>&1); then
  echo "STATUS_NOTE=sudo dmesg failed before step"
  exit 1
fi
DM_TS=$(printf '%s\n' "$DM_PRE" | awk 'match($0,/^\[ *[0-9]+\.[0-9]+\]/){t=substr($0,2,RLENGTH-2)+0} END{print (t=="" ? -1 : t)}')
if [ "$USE_SUDO" -eq 1 ]; then
  sudo -n timeout --foreground --kill-after=5 30 python3 "${HWV_RUN_TMP}/helper.py" ane
else
  timeout --foreground --kill-after=5 30 python3 "${HWV_RUN_TMP}/helper.py" ane
fi
RC=$?
if ! DM=$(sudo -n timeout --foreground --kill-after=5 15 dmesg 2>&1); then
  echo "STATUS_NOTE=sudo dmesg failed after ANE run"
  exit 1
fi
DM_NEW=$(printf '%s\n' "$DM" | awk -v t="$DM_TS" 'match($0,/^\[ *[0-9]+\.[0-9]+\]/){s=substr($0,2,RLENGTH-2)+0; on=(s>t+0)} on')
FAULTS=$(printf '%s\n' "$DM_NEW" | grep -ciE '(\bapple[-_]ane\b|\bane\b|accel[0-9]).*(quarantine|wedge|dart fault|timeout|error)|dart.*(\bapple[-_]ane\b|\bane\b)' || true)
echo "ANE_FAULTS=$FAULTS"
if [ "$FAULTS" -gt 0 ]; then
  echo "STATUS_NOTE=ANE kernel faults detected ($FAULTS)"
  exit 1
fi
exit "$RC"
EOF
    ;;

    sme) cat <<'EOF'
set -u
python3 "${HWV_RUN_TMP}/helper.py" sme
RC=$?
if DM=$(sudo -n timeout --foreground --kill-after=5 15 dmesg 2>&1); then
  printf '%s\n' "$DM" | grep -iE 'SME|id_aa64pfr1' | head -n 10 || true
fi
exit "$RC"
EOF
    ;;
  esac
}

echo "Starting media/ANE/SME proof ($REQUEST_ID, kernel=$RUNNING_KERNEL) -> $OUT_DIR"
for entry in "${STEPS[@]}"; do
  IFS='|' read -r s_name s_to _ _ _ <<< "$entry"
  step_selected "$s_name" || continue
  state_file="$OUT_DIR/state/${s_name}.status"
  if [ "$RESUME" -eq 1 ] && [ -f "$state_file" ]; then
    prev="$(awk '{print $1}' "$state_file" 2>/dev/null || true)"
    if [ "$prev" = "PASS" ] || [ "$prev" = "SKIP" ]; then
      echo "[RESUME] $s_name -> $prev (cached)"
      continue
    fi
  fi
  if [ "$NEEDS_ANY_SUDO" -eq 1 ]; then
    sudo -n -v 2>/dev/null || true
  fi
  printf "[RUN]    %-10s (timeout %ss) ... " "$s_name" "$s_to"
  body="$(step_script "$s_name")"
  run_isolated_sanitized "$s_name" "$s_to" "$body"
  rc=$?
  case "$rc" in
    0)   status="PASS" ;;
    10)  status="PARTIAL" ;;
    11)  status="SKIP" ;;
    124) status="TIMEOUT" ;;
    130) status="INTERRUPTED"; exit 130 ;;
    *)   status="FAIL" ;;
  esac
  note="$(grep '^STATUS_NOTE=' "$OUT_DIR/logs/${s_name}.log" 2>/dev/null | tail -n 1 | sed 's/^STATUS_NOTE=//' || true)"
  [ -z "$note" ] && note="rc=$rc"
  printf '%s\t%s\n' "$status" "$note" > "$state_file"
  printf "%s (%s)\n" "$status" "$note"
done

{
  printf "feature\tstatus\tnote\tlog\n"
  for entry in "${STEPS[@]}"; do
    IFS='|' read -r s_name _ _ _ _ <<< "$entry"
    [ -f "$OUT_DIR/state/${s_name}.status" ] || continue
    IFS=$'\t' read -r st nt < "$OUT_DIR/state/${s_name}.status"
    printf "%s\t%s\t%s\tlogs/%s.log\n" "$s_name" "$st" "$nt" "$s_name"
  done
} > "$OUT_DIR/summary.tsv"

{
  echo "# Media, ANE & SME Hardware Proof Summary"
  echo ""
  echo "- Request ID: \`$REQUEST_ID\`"
  echo "- Target kernel: \`$TARGET_KERNEL_REL\` (\`$TARGET_KERNEL_SHA\`)"
  echo "- Running kernel: \`$RUNNING_KERNEL\`"
  echo "- Completed (UTC): \`$(date -u +%Y-%m-%dT%H:%M:%SZ)\`"
  echo ""
  echo "| Feature | Status | Summary | Log |"
  echo "|---|---|---|---|"
  for entry in "${STEPS[@]}"; do
    IFS='|' read -r s_name _ _ _ _ <<< "$entry"
    [ -f "$OUT_DIR/state/${s_name}.status" ] || continue
    IFS=$'\t' read -r st nt < "$OUT_DIR/state/${s_name}.status"
    printf '| `%s` | **%s** | %s | `logs/%s.log` |\n' "$s_name" "$st" "$nt" "$s_name"
  done
} > "$OUT_DIR/summary.md"

echo ""
echo "Done. Summary written to $OUT_DIR/summary.md"
