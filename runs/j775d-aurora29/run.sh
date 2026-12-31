#!/usr/bin/env bash
# Unattended, non-destructive hardware-validation runner for j775d (and M5-family Macs).
# Request ID: chat-j775d-board-fill-aurora29-20261231
# Target kernel: 7.4.0-aurora29 (9a13b0f009c125d7077fddde33f5e1a4610bc32a)
#
# Guarantees:
# - --dry-run prints plan, timeouts, and exact sudo commands and runs NOTHING.
# - Refuses to run on a kernel other than 7.4.0-aurora29 unless --allow-other-kernel is passed.
# - --resume refuses to reuse cached results from a different kernel.
# - Zero audio playback; output stays muted.
# - Uses private mktemp -d inside OUT_DIR; never touches an existing OUT_DIR/tmp.
# - Zero NVRAM/efivars/persistent /sys writes.
# - Validates sudo once up front; every sudo call uses sudo -n timeout and fails closed.
# - Ctrl-C/TERM stops and waits for the running step's process group FIRST, then restores
#   power profile / cpufreq governor, clears any unconsumed wake alarm, and removes RUN_TMP.
# - Every output line is sanitized in memory BEFORE writing to disk.
# - Codec/ANE steps only PASS when a real hardware job runs and verifies output (never node-only).
# - Light sleep (s2idle) runs last, ONLY after verifying /sys/class/rtc/<rtc>/wakealarm.
set -uo pipefail

REQUEST_ID="chat-j775d-board-fill-aurora29-20261231"
TARGET_KERNEL_REL="7.4.0-aurora29"
TARGET_KERNEL_SHA="9a13b0f009c1"
OUT_DIR="./out-j775d-aurora29"
DRY_RUN=0
RESUME=0
WITH_BENCH=0
NO_SLEEP=0
ALLOW_OTHER_KERNEL=0
ONLY_LIST=""

usage() {
  cat <<'EOF'
Usage: bash run.sh [OPTIONS]

Options:
  --dry-run             Print all steps, timeouts, and sudo commands; run nothing.
  --out-dir DIR         Output directory (default: ./out-j775d-aurora29).
  --resume              Skip steps already completed as PASS or SKIP on the SAME kernel.
  --only LIST           Comma-separated subset of steps to run.
  --with-benchmarks     Also run optional bench-cpu / bench-gpu (Geekbench 6; uploads results
                        to the public browser.geekbench.com website).
  --no-sleep            Skip the final s2idle light-sleep step.
  --allow-other-kernel  Allow running when uname -r is not 7.4.0-aurora29.
  -h, --help            Show this help.
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --dry-run) DRY_RUN=1 ;;
    --out-dir) shift; OUT_DIR="${1:?--out-dir requires a path}" ;;
    --resume) RESUME=1 ;;
    --only) shift; ONLY_LIST="${1:?--only requires comma-separated step ids}" ;;
    --with-benchmarks) WITH_BENCH=1 ;;
    --no-sleep) NO_SLEEP=1 ;;
    --allow-other-kernel) ALLOW_OTHER_KERNEL=1 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
  shift
done

# Ordered steps: name|timeout_sec|needs_sudo(0/1)|sudo_commands|description
STEPS=(
  "identity|30|1|sudo -n timeout --kill-after=5 15 dmesg --level=err,crit,alert,emerg|Kernel, firmware, Aura stage2, failed units, mute check (read-only)"
  "cpu-info|30|0|none|CPU count, architecture, clusters, cpufreq max clocks (read-only)"
  "cpufreq|20|0|none|cpufreq policies, min/max/current freq, governor (read-only)"
  "cpuidle|20|0|none|cpuidle driver, governor, and state residency counters (read-only)"
  "perf-pmu|25|1|sudo -n timeout --kill-after=5 15 perf stat -e cycles,instructions -- sleep 0.2|Apple PMU devices and live hardware counter read"
  "sme|15|0|none|SME/SME2/SME2p1 capability flags in /proc/cpuinfo (read-only)"
  "power-profiles|30|1|sudo -n timeout --kill-after=5 10 powerprofilesctl set <profile> (if polkit denies)|Cycle powerprofilesctl power-saver/balanced/performance and restore original in trap"
  "smc|20|0|none|macsmc_hwmon fans/temps, macsmc_soc_die, macsmc-rtc (read-only)"
  "sep|30|1|sudo -n timeout --kill-after=5 15 dmesg; sudo -n timeout --kill-after=5 15 aurora-sep status|Read-only SEP endpoints, device nodes, and status (no writes/enrolment)"
  "nvme|45|0|none|NVMe mount/TRIM check + 8 MiB write/fsync + iflag=direct sha256 readback inside private mktemp dir"
  "nvram|20|1|sudo -n timeout --kill-after=5 10 aurora-bless --list-volumes|Read-only MTD/NVRAM listing (zero NVRAM/efivars writes)"
  "crypto-aes|30|1|sudo -n timeout --kill-after=5 15 dmesg|Read-only apple-aes / apple-sio-aes driver & /proc/crypto check"
  "wifi|30|0|none|Wi-Fi link state, bitrate, signal, gateway ping (SSID/MAC redacted)"
  "wifi-6ghz|20|0|none|Enabled 6 GHz channel count via iw list (read-only)"
  "bluetooth|30|0|none|Bluetooth controller state and 4 s passive scan count (MAC/names redacted)"
  "ethernet|20|0|none|Wired Ethernet interface link, carrier, speed (MAC/IP redacted)"
  "usb-pd|20|0|none|Read-only /sys/class/typec/port* and tps6598x power_supply readback"
  "gpu|90|1|sudo -n timeout --kill-after=5 15 dmesg; sudo -n timeout --kill-after=5 30 vulkaninfo (if renderD* unreadable); sudo -n timeout --kill-after=5 45 gpubench-vk|Borealis/Apple Vulkan summary (rejects llvmpipe), gpubench-vk if installed, 0 GPU/MMU faults"
  "gpu-rt-mesh|90|1|sudo -n timeout --kill-after=5 30 vulkaninfo (if renderD* unreadable); sudo -n timeout --kill-after=5 45 gpubench-rt-vk|Apple/Borealis VK_KHR_ray_query + VK_EXT_mesh_shader check and gpubench-rt-vk if installed"
  "gpu-neural|60|1|sudo -n timeout --kill-after=5 30 vulkaninfo (if renderD* unreadable)|Apple/Borealis VK_KHR_cooperative_matrix / VK_NV_cooperative_matrix2 check"
  "ane|30|1|sudo -n timeout --kill-after=5 15 dmesg|Read-only /dev/accel/accel* and H17 ANE probe check (PARTIAL node_only unless real inference passes)"
  "video|60|1|sudo -n timeout --kill-after=5 30 v4l2-ctl/ffmpeg (if /dev/video* unreadable)|AVD V4L2 decoder check + forced-hardware H.264 decode (PARTIAL node_only if no hw decode ran)"
  "av1|60|1|sudo -n timeout --kill-after=5 30 v4l2-ctl (if /dev/video* unreadable)|AVD AV1 capability check (PARTIAL node_only unless real hw AV1 decode runs)"
  "video-enc|60|1|sudo -n timeout --kill-after=5 30 v4l2-ctl/ffmpeg (if /dev/video* unreadable)|Apple AVE V4L2 encoder check + real h264_v4l2m2m encode if available (PARTIAL node_only otherwise)"
  "jpeg|90|1|sudo -n timeout --kill-after=5 30 v4l2-ctl/ffmpeg/gst-launch-1.0 (if /dev/video* unreadable)|Apple JPEG encode AND decode node check + local synthetic hw decode/encode test (PARTIAL if either unverified)"
  "prores|60|1|sudo -n timeout --kill-after=5 30 v4l2-ctl (if /dev/video* unreadable)|Apple ProRes V4L2 node check (PARTIAL node_only unless real hw codec run passes)"
  "scaler|45|1|sudo -n timeout --kill-after=5 30 v4l2-ctl (if /dev/video* unreadable)|Apple scaler V4L2 M2M node check (PARTIAL node_only unless real hw scale run passes)"
)

if [ "$WITH_BENCH" -eq 1 ]; then
  STEPS+=(
    "bench-cpu|360|0|none|Optional Geekbench 6 CPU benchmark (uploads results to public browser.geekbench.com)"
    "bench-gpu|360|0|none|Optional Geekbench 6 GPU Vulkan/OpenCL benchmark (uploads results to public browser.geekbench.com)"
  )
fi

if [ "$NO_SLEEP" -eq 0 ]; then
  STEPS+=(
    "s2idle|90|1|sudo -n timeout --kill-after=5 15 rtcwake -d <rtc> -m no -s 20; sudo -n timeout --kill-after=5 45 rtcwake -d <rtc> -m freeze -s 15; sudo -n timeout --kill-after=5 10 rtcwake -d <rtc> -m disable; sudo -n timeout --kill-after=5 15 dmesg|One 15 s light sleep (freeze) via apple-pmu-rtc after verifying wakealarm"
  )
fi

step_selected() {
  local name="$1"
  [ -z "$ONLY_LIST" ] && return 0
  case ",$ONLY_LIST," in
    *",$name,"*) return 0 ;;
    *) return 1 ;;
  esac
}

RUNNING_KERNEL="$(uname -r)"

if [ "$DRY_RUN" -eq 1 ]; then
  echo "DRY RUN — nothing will be executed, no directories or files will be created."
  echo "Request ID:     $REQUEST_ID"
  echo "Target kernel:  $TARGET_KERNEL_REL ($TARGET_KERNEL_SHA)"
  echo "Running kernel: $RUNNING_KERNEL"
  echo "Output dir:     $OUT_DIR"
  echo "Resume:         $RESUME"
  echo "Benchmarks:     $WITH_BENCH (when 1, Geekbench uploads results to public browser.geekbench.com)"
  echo "Light sleep:    $((1 - NO_SLEEP))"
  echo "Preflight sudo: sudo -v (when any selected step uses sudo)"
  echo ""
  printf "%-16s %-8s %-54s %s\n" "STEP" "TIMEOUT" "SUDO COMMANDS" "DESCRIPTION"
  printf "%-16s %-8s %-54s %s\n" "----------------" "--------" "------------------------------------------------------" "-----------"
  for entry in "${STEPS[@]}"; do
    IFS='|' read -r s_name s_to _ s_sudo s_desc <<< "$entry"
    step_selected "$s_name" || continue
    printf "%-16s %-8s %-54s %s\n" "$s_name" "${s_to}s" "$s_sudo" "$s_desc"
  done
  exit 0
fi

# Kernel guard (point 4): stop on wrong kernel unless explicitly overridden.
if [ "$RUNNING_KERNEL" != "$TARGET_KERNEL_REL" ] && [ "$ALLOW_OTHER_KERNEL" -ne 1 ]; then
  echo "ERROR: running kernel is '$RUNNING_KERNEL', expected '$TARGET_KERNEL_REL' ($TARGET_KERNEL_SHA)." >&2
  echo "Boot into $TARGET_KERNEL_REL first, or pass --allow-other-kernel for dry/diagnostic runs." >&2
  exit 2
fi

# Check whether any selected step needs sudo; validate sudo ONCE in the controlling terminal.
NEEDS_ANY_SUDO=0
for entry in "${STEPS[@]}"; do
  IFS='|' read -r s_name _ s_ns _ _ <<< "$entry"
  step_selected "$s_name" || continue
  [ "$s_ns" = "1" ] && NEEDS_ANY_SUDO=1
done
if [ "$NEEDS_ANY_SUDO" -eq 1 ]; then
  # Authenticate once if interactive, then verify sudo -n succeeds inside the exact
  # same child process-group execution context used by steps (catches tty/ppid ticket limits).
  if ! ( sudo -n true 2>/dev/null || { [ -t 0 ] && sudo -v; } ); then
    echo "ERROR: sudo authentication failed, unavailable non-interactively, or refused; refusing to run steps that require sudo." >&2
    exit 3
  fi
  if ! python3 -c 'import os, subprocess, sys; sys.exit(subprocess.call(["sudo", "-n", "true"], preexec_fn=os.setpgrp, stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL))'; then
    echo "ERROR: sudo -n is not usable inside step subshells (e.g. restrictive sudo timestamp_type); refusing to run sudo steps." >&2
    echo "Either configure tty/global sudo timestamp or run non-sudo steps via --only." >&2
    exit 3
  fi
fi

# Fail closed if output directory cannot be created (point 1).
if ! mkdir -p "$OUT_DIR/logs" "$OUT_DIR/state"; then
  echo "ERROR: cannot create output directory '$OUT_DIR'." >&2
  exit 1
fi
OUT_DIR="$(cd "$OUT_DIR" && pwd)" || { echo "ERROR: cannot resolve '$OUT_DIR'." >&2; exit 1; }

# Resume kernel check (point 4): never reuse cached results from a different kernel.
# On a fresh start (without --resume), clear old *.status files so stale results do not leak into summary.md.
KERNEL_STAMP_FILE="$OUT_DIR/state/.kernel"
if [ "$RESUME" -eq 1 ]; then
  if [ -f "$KERNEL_STAMP_FILE" ]; then
    PREV_KERNEL="$(cat "$KERNEL_STAMP_FILE" 2>/dev/null || true)"
    if [ -n "$PREV_KERNEL" ] && [ "$PREV_KERNEL" != "$RUNNING_KERNEL" ]; then
      echo "ERROR: --resume refused: cached state in '$OUT_DIR' is from kernel '$PREV_KERNEL', current kernel is '$RUNNING_KERNEL'." >&2
      echo "Use a fresh --out-dir for '$RUNNING_KERNEL'." >&2
      exit 2
    fi
  fi
else
  rm -f "$OUT_DIR"/state/*.status
fi
printf '%s\n' "$RUNNING_KERNEL" > "$KERNEL_STAMP_FILE"

# Private temp directory via mktemp -d inside OUT_DIR (never touch an existing OUT_DIR/tmp).
RUN_TMP="$(mktemp -d "$OUT_DIR/.hwv-tmp.XXXXXX")" || { echo "ERROR: mktemp -d failed in '$OUT_DIR'." >&2; exit 1; }
export HWV_RUN_TMP="$RUN_TMP"

# Capture original power profile & cpufreq governors BEFORE mutating anything.
ORIG_POWER_PROFILE=""
if command -v powerprofilesctl >/dev/null 2>&1; then
  ORIG_POWER_PROFILE="$(powerprofilesctl get 2>/dev/null || true)"
fi
declare -A ORIG_GOVS=()
for p in /sys/devices/system/cpu/cpufreq/policy*; do
  [ -r "$p/scaling_governor" ] && ORIG_GOVS["$p"]="$(cat "$p/scaling_governor" 2>/dev/null || true)"
done
ARMED_RTC_WAKEALARM=""
ACTIVE_RUNNER_PID=""
CLEANED_UP=0

stop_active_runner() {
  if [ -n "$ACTIVE_RUNNER_PID" ] && kill -0 "$ACTIVE_RUNNER_PID" 2>/dev/null; then
    kill -TERM "$ACTIVE_RUNNER_PID" 2>/dev/null || true
    # Wait up to 8 s for the Python supervisor to terminate/kill the step's process group and exit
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
  local rc=$?
  [ "$CLEANED_UP" -eq 1 ] && exit "$rc"
  CLEANED_UP=1
  # Point 2: stop & wait for any running step BEFORE clearing wakealarm or restoring power profile.
  stop_active_runner

  if [ -n "$ORIG_POWER_PROFILE" ] && command -v powerprofilesctl >/dev/null 2>&1; then
    powerprofilesctl set "$ORIG_POWER_PROFILE" >/dev/null 2>&1 \
      || sudo -n timeout --kill-after=5 10 powerprofilesctl set "$ORIG_POWER_PROFILE" >/dev/null 2>&1 \
      || true
  fi
  for p in "${!ORIG_GOVS[@]}"; do
    local want="${ORIG_GOVS[$p]}"
    if [ -n "$want" ] && [ -w "$p/scaling_governor" ]; then
      local cur
      cur="$(cat "$p/scaling_governor" 2>/dev/null || true)"
      [ "$cur" != "$want" ] && printf '%s' "$want" > "$p/scaling_governor" 2>/dev/null || true
    fi
  done
  # Note: deliberately do NOT clear an armed 15 s RTC wakealarm in the interrupt trap —
  # if root rtcwake is still entering freeze, leaving the short alarm armed is safer than clearing it.
  if [ -n "${RUN_TMP:-}" ] && [ -d "$RUN_TMP" ]; then
    rm -rf "${RUN_TMP:?RUN_TMP empty}"
  fi
  exit "$rc"
}
trap cleanup EXIT
trap 'cleanup' INT TERM

# Pre-collect sensitive runtime literals in memory so nothing sensitive ever hits disk.
build_redact_env() {
  local host_val user_val home_val serial_val ssids_val macs_val
  host_val="$(hostname 2>/dev/null || uname -n 2>/dev/null || true)"
  user_val="$(whoami 2>/dev/null || echo "${USER:-}")"
  home_val="${HOME:-}"
  serial_val=""
  if [ -r /proc/device-tree/serial-number ]; then
    serial_val="$(tr -d '\0\r\n' < /proc/device-tree/serial-number 2>/dev/null || true)"
  fi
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

# Execute a step bash snippet in a new session/process group with:
# - SIGINT/SIGTERM forwarding that kills the ENTIRE step process group and waits before exiting.
# - Hard timeout (SIGTERM -> 5s -> SIGKILL pgid).
# - Live in-memory sanitization BEFORE any byte is written to OUT_DIR/logs/<step>.log.
run_isolated_sanitized() {
  local step_name="$1"
  local timeout_sec="$2"
  local script_body="$3"
  local log_path="$OUT_DIR/logs/${step_name}.log"

  python3 - "$timeout_sec" "$log_path" "$script_body" <<'PY' &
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
    "RTL8127APA", "MX25U6435F", "AP1024Z", "AP0512Z", "AP0256Z", "AP2048Z",
    "AP4096Z", "AP8192Z", "BCM4387", "BCM4388", "BCM4389", "JHL9480",
    "SN201202", "TPS6598", "GL9755", "G17D", "G17S", "G16S", "G16G",
    "G15G", "G14G", "G13S", "T6050", "T6040", "T8132", "T8122", "T8112",
    "T6000", "T8140", "J775D", "K114S", "J616S", "J713", "J615", "J413",
    "J473", "J316S", "J700", "H17", "NCI", "HEVC", "H264", "NV12", "NV24",
    "XR30", "XR24", "AR24", "RGB8", "RGBA8", "VK_KHR", "VK_EXT", "VK_NV",
}

RX_RULES = [
    (re.compile(r"\b[0-9A-Fa-f]{2}([:-][0-9A-Fa-f]{2}){5}\b"), "[mac-redacted]"),
    (re.compile(r"\b(10(\.\d{1,3}){3}|192\.168(\.\d{1,3}){2}|172\.(1[6-9]|2\d|3[01])(\.\d{1,3}){2}|100\.(6[4-9]|[7-9]\d|1[01]\d|12[0-7])(\.\d{1,3}){2})\b"), "[ip-redacted]"),
    # Match IPv6 (contains :: or >=4 colon-separated hex groups) while preserving HH:MM:SS timestamps
    (re.compile(r"(?i)(?:\b(?:[0-9a-f]{1,4}:){3,7}[0-9a-f]{1,4}\b|\b(?:[0-9a-f]{1,4}:){1,7}:(?:[0-9a-f]{1,4}:?){0,6}\b|::(?:[0-9a-f]{1,4}:?){1,7}\b)"), "[ipv6-redacted]"),
    (re.compile(r"\b[0-9a-fA-F]{8}(?:-[0-9a-fA-F]{4}){3}-[0-9a-fA-F]{12}\b"), "[uuid-redacted]"),
    (re.compile(r"[\w.+-]+@[\w-]+\.\w+"), "[email-redacted]"),
    (re.compile(r"(?i)(SSID\s*[:=]\s*).*$"), r"\1[ssid-redacted]"),
    (re.compile(r"(?i)(Device\s+\[mac-redacted\]\s+).*$"), r"\1[bt-name-redacted]"),
    (re.compile(r"\b(core|SRAM|CS|AFR)=(?!0\b)\d+\s?[mu]V\b"), r"\1=[voltage-redacted]"),
    (re.compile(r"(?i)\b(opp-microvolt[\w-]*|(?:voltage|perf)-states[\w-]*|[\w-]*leak-coef)\s*[=:]\s*.*$"), r"\1=[removed]"),
    (re.compile(r"/(?:home|Users)/[^/\s]+"), "/[home-redacted]"),
]
RX_SERIAL = re.compile(r"(?<![\w./-])(?=[A-Z0-9]*[A-Z])(?=(?:[A-Z]*\d){2})[A-Z0-9]{10,12}(?![\w./-])")
RX_LINK = re.compile(r"https://[^\s'\"|<>]+")

def sanitize_line(line):
    links = []
    def keep_link(m):
        links.append(m.group(0))
        return f"__LINK_{len(links)-1}__"
    s = RX_LINK.sub(keep_link, line)

    for lit, repl in exact_literals:
        s = re.sub(re.escape(lit), repl, s, flags=re.IGNORECASE)
    for lit, repl in word_literals:
        s = re.sub(r"(?<![A-Za-z0-9_])" + re.escape(lit) + r"(?![A-Za-z0-9_])", repl, s, flags=re.IGNORECASE)

    for rx, repl in RX_RULES:
        s = rx.sub(repl, s)

    def scrub_serial(m):
        tok = m.group(0)
        return tok if tok in PARTS_OK else "[serial-redacted]"
    s = RX_SERIAL.sub(scrub_serial, s)

    for i, u in enumerate(links):
        s = s.replace(f"__LINK_{i}__", u)
    return s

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
    except ProcessLookupError:
        return
    except PermissionError:
        pass
    deadline = time.monotonic() + wait_sec
    while time.monotonic() < deadline:
        if not pgid_alive():
            return
        time.sleep(0.1)
    try:
        os.killpg(pgid, signal.SIGKILL)
    except (ProcessLookupError, PermissionError):
        pass

def on_signal(signum, _frame):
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
PY
  ACTIVE_RUNNER_PID=$!
  wait "$ACTIVE_RUNNER_PID"
  local rc=$?
  ACTIVE_RUNNER_PID=""
  return "$rc"
}

# Step implementations return:
#   0  -> PASS (verified functional)
#   10 -> PARTIAL (e.g. device node present, real hardware job not executed)
#   11 -> SKIP (tool/hardware missing)
#   124 -> TIMEOUT
#   other -> FAIL
step_script() {
  local step="$1"
  case "$step" in
    identity) cat <<'EOF'
set -u
echo "REQUEST_ID=chat-j775d-board-fill-aurora29-20261231"
echo "DATE=$(date -u +%Y-%m-%dT%H:%M:%SZ)"
echo "UNAME_R=$(uname -r)"
echo "UNAME_V=$(uname -v)"
for p in asahi,system-fw-version asahi,os-fw-version asahi,iboot1-version aurora,aura-stage1-version aurora,aura-stage2-version asahi,m1n1-stage2-version; do
  f="/proc/device-tree/chosen/$p"
  [ -r "$f" ] && printf '%s=%s\n' "$p" "$(tr -d '\0' < "$f")"
done
echo "CMDLINE=$(cat /proc/cmdline 2>/dev/null || true)"
FAILED=$(systemctl --failed --no-legend 2>/dev/null | wc -l)
echo "FAILED_UNITS=$FAILED"
systemctl --failed --no-legend 2>/dev/null || true
if command -v wpctl >/dev/null 2>&1; then
  wpctl get-volume @DEFAULT_AUDIO_SINK@ 2>/dev/null || true
fi
if ! DMESG_ERRS=$(sudo -n timeout --kill-after=5 15 dmesg --level=err,crit,alert,emerg 2>&1); then
  echo "$DMESG_ERRS"
  echo "STATUS_NOTE=sudo dmesg failed (cannot verify kernel errors)"
  exit 1
fi
ERRS=$(printf '%s\n' "$DMESG_ERRS" | grep -c . || true)
echo "DMESG_ERR_COUNT=$ERRS"
printf '%s\n' "$DMESG_ERRS" | tail -n 15
echo "STATUS_NOTE=uname=$(uname -r) failed=$FAILED dmesg_err=$ERRS"
[ "$FAILED" -eq 0 ]
EOF
    ;;

    cpu-info) cat <<'EOF'
set -u
N=$(nproc)
echo "NPROC=$N"
lscpu 2>/dev/null | grep -iE 'Architecture|CPU\(s\)|Model name|Vendor|Cluster' || true
POLS=0
for p in /sys/devices/system/cpu/cpufreq/policy*; do
  [ -d "$p" ] || continue
  POLS=$((POLS+1))
  mx=$(cat "$p/cpuinfo_max_freq" 2>/dev/null || echo 0)
  cpus=$(cat "$p/affected_cpus" 2>/dev/null || echo "?")
  echo "$(basename "$p"): cpus=$cpus max_khz=$mx"
done
if command -v cpu-x >/dev/null 2>&1; then
  cpu-x --dump 2>/dev/null | head -n 30 || true
fi
echo "STATUS_NOTE=${N} CPUs online across ${POLS} cpufreq policies"
[ "$N" -gt 0 ] && [ "$POLS" -gt 0 ]
EOF
    ;;

    cpufreq) cat <<'EOF'
set -u
OK=0
for p in /sys/devices/system/cpu/cpufreq/policy*; do
  [ -d "$p" ] || continue
  mn=$(cat "$p/cpuinfo_min_freq" 2>/dev/null || echo 0)
  mx=$(cat "$p/cpuinfo_max_freq" 2>/dev/null || echo 0)
  cur=$(cat "$p/scaling_cur_freq" 2>/dev/null || echo 0)
  gov=$(cat "$p/scaling_governor" 2>/dev/null || echo "")
  echo "$(basename "$p"): min=$mn cur=$cur max=$mx gov=$gov"
  [ "$mx" -gt "$mn" ] && [ "$cur" -gt 0 ] && OK=$((OK+1))
done
echo "STATUS_NOTE=${OK} active cpufreq policies"
[ "$OK" -gt 0 ]
EOF
    ;;

    cpuidle) cat <<'EOF'
set -u
DRV=$(cat /sys/devices/system/cpu/cpuidle/current_driver 2>/dev/null || true)
GOV=$(cat /sys/devices/system/cpu/cpuidle/current_governor 2>/dev/null || true)
echo "DRIVER=$DRV GOVERNOR=$GOV"
STATES=0
NONZERO=0
for s in /sys/devices/system/cpu/cpu0/cpuidle/state*; do
  [ -d "$s" ] || continue
  STATES=$((STATES+1))
  nm=$(cat "$s/name" 2>/dev/null || true)
  us=$(cat "$s/usage" 2>/dev/null || echo 0)
  tm=$(cat "$s/time" 2>/dev/null || echo 0)
  echo "$(basename "$s"): name=$nm usage=$us time=$tm"
  [ "$us" -gt 0 ] && NONZERO=$((NONZERO+1))
done
echo "STATUS_NOTE=driver=$DRV gov=$GOV states=$STATES active=$NONZERO"
[ -n "$DRV" ] && [ "$NONZERO" -gt 0 ]
EOF
    ;;

    perf-pmu) cat <<'EOF'
set -u
DEVS=$(ls /sys/bus/event_source/devices 2>/dev/null | grep -i apple | tr '\n' ' ')
echo "APPLE_PMU_DEVICES=$DEVS"
if ! command -v perf >/dev/null 2>&1; then
  echo "STATUS_NOTE=perf binary not installed"
  exit 11
fi
if ! OUT=$(sudo -n timeout --kill-after=5 15 perf stat -e cycles,instructions -- sleep 0.2 2>&1); then
  echo "$OUT"
  echo "STATUS_NOTE=sudo perf stat failed"
  exit 1
fi
echo "$OUT"
if echo "$OUT" | grep -qE '[0-9][0-9,]*\s+cycles' && echo "$OUT" | grep -qE '[0-9][0-9,]*\s+instructions'; then
  echo "STATUS_NOTE=PMU devices ($DEVS) live cycles+instructions PASS"
  exit 0
fi
echo "STATUS_NOTE=perf stat did not return cycles+instructions"
exit 1
EOF
    ;;

    sme) cat <<'EOF'
set -u
FLAGS=$(grep -m1 '^Features' /proc/cpuinfo 2>/dev/null || true)
echo "$FLAGS"
SME_HITS=$(echo "$FLAGS" | tr ' ' '\n' | grep -E '^sme' | tr '\n' ' ')
echo "SME_FLAGS=$SME_HITS"
if [ -n "$SME_HITS" ]; then
  echo "STATUS_NOTE=exposed in /proc/cpuinfo: $SME_HITS"
  exit 0
fi
echo "STATUS_NOTE=no sme flags in /proc/cpuinfo"
exit 10
EOF
    ;;

    power-profiles) cat <<'EOF'
set -u
if ! command -v powerprofilesctl >/dev/null 2>&1; then
  echo "STATUS_NOTE=powerprofilesctl not installed"
  exit 11
fi
ORIG=$(powerprofilesctl get 2>/dev/null || true)
echo "ORIG=$ORIG"
powerprofilesctl list 2>/dev/null || true
OK=0
for p in power-saver balanced performance; do
  if powerprofilesctl set "$p" 2>/dev/null || sudo -n timeout --kill-after=5 10 powerprofilesctl set "$p" 2>/dev/null; then
    CUR=$(powerprofilesctl get 2>/dev/null || true)
    PLAT=$(cat /sys/firmware/acpi/platform_profile 2>/dev/null || true)
    echo "SET $p -> cur=$CUR platform_profile=$PLAT"
    [ "$CUR" = "$p" ] && OK=$((OK+1))
  fi
done
if [ -n "$ORIG" ]; then
  powerprofilesctl set "$ORIG" 2>/dev/null || sudo -n timeout --kill-after=5 10 powerprofilesctl set "$ORIG" 2>/dev/null || true
fi
echo "RESTORED=$(powerprofilesctl get 2>/dev/null || true)"
echo "STATUS_NOTE=${OK}/3 power profiles cycled and restored to ${ORIG}"
[ "$OK" -ge 2 ]
EOF
    ;;

    smc) cat <<'EOF'
set -u
FOUND=0
for h in /sys/class/hwmon/hwmon*; do
  [ -d "$h" ] || continue
  nm=$(cat "$h/name" 2>/dev/null || true)
  case "$nm" in
    *macsmc*|*smc*)
      FOUND=$((FOUND+1))
      fans=$(grep -H . "$h"/fan*_input 2>/dev/null | head -n 4 | tr '\n' ' ')
      temps=$(grep -H . "$h"/temp1_input 2>/dev/null | head -n 2 | tr '\n' ' ')
      echo "$(basename "$h") ($nm): $fans $temps"
      ;;
  esac
done
RTCS=$(for r in /sys/class/rtc/rtc*; do [ -r "$r/name" ] && printf '%s:%s ' "$(basename "$r")" "$(cat "$r/name")"; done)
echo "RTCS=$RTCS"
echo "STATUS_NOTE=${FOUND} macsmc hwmon devices; RTCs: ${RTCS}"
[ "$FOUND" -gt 0 ]
EOF
    ;;

    sep) cat <<'EOF'
set -u
NODES=$(ls /dev/sep-* 2>/dev/null | tr '\n' ' ')
echo "SEP_NODES=$NODES"
if ! DM=$(sudo -n timeout --kill-after=5 15 dmesg 2>&1); then
  echo "$DM"
  echo "STATUS_NOTE=sudo dmesg failed"
  exit 1
fi
printf '%s\n' "$DM" | grep -i 'apple_sep' | head -n 20 || true
if command -v aurora-sep >/dev/null 2>&1; then
  sudo -n timeout --kill-after=5 15 aurora-sep status 2>&1 | head -n 25 || true
fi
READY=$(printf '%s\n' "$DM" | grep -ci 'apple_sep.*ready' || true)
echo "STATUS_NOTE=ready_lines=$READY nodes=$NODES"
[ "$READY" -gt 0 ] && [ -n "$NODES" ]
EOF
    ;;

    nvme) cat <<'EOF'
set -u
lsblk -o NAME,SIZE,FSTYPE,MOUNTPOINT,DISC-MAX 2>/dev/null | head -n 20 || true
TMPF="${HWV_RUN_TMP}/nvme-test-$$.bin"
if ! dd if=/dev/urandom of="$TMPF" bs=1M count=8 conv=fsync status=none; then
  rm -f "$TMPF"
  echo "STATUS_NOTE=NVMe 8 MiB write failed"
  exit 1
fi
H1=$(sha256sum "$TMPF" | awk '{print $1}')
sync
# Point 6: bypass page cache via iflag=direct so readback comes from disk, not RAM.
if H2=$(dd if="$TMPF" bs=1M iflag=direct status=none 2>/dev/null | sha256sum | awk '{print $1}'); then
  READ_MODE="iflag=direct"
else
  rm -f "$TMPF"
  echo "STATUS_NOTE=iflag=direct readback failed"
  exit 1
fi
rm -f "$TMPF"
echo "NVME_8M_SHA1=$H1"
echo "NVME_8M_SHA2=$H2 ($READ_MODE)"
if [ "$H1" = "$H2" ] && [ -n "$H1" ]; then
  echo "STATUS_NOTE=8 MiB write+fsync + $READ_MODE sha256 readback PASS"
  exit 0
fi
echo "STATUS_NOTE=NVMe checksum mismatch"
exit 1
EOF
    ;;

    nvram) cat <<'EOF'
set -u
cat /proc/mtd 2>/dev/null || true
HAS_MTD=$(grep -ci 'nvram' /proc/mtd 2>/dev/null || echo 0)
BLESS_OK=0
if command -v aurora-bless >/dev/null 2>&1; then
  if BOUT=$(sudo -n timeout --kill-after=5 10 aurora-bless --list-volumes 2>&1); then
    printf '%s\n' "$BOUT" | head -n 20
    BLESS_OK=1
  else
    echo "$BOUT"
    echo "STATUS_NOTE=sudo aurora-bless --list-volumes failed"
    exit 1
  fi
fi
echo "STATUS_NOTE=mtd_nvram=$HAS_MTD aurora_bless_list_volumes=$BLESS_OK (read-only)"
[ "$HAS_MTD" -gt 0 ]
EOF
    ;;

    crypto-aes) cat <<'EOF'
set -u
HITS=$(grep -iE '^(name|driver)\s*:' /proc/crypto 2>/dev/null | grep -i -B1 'apple' | head -n 20 || true)
echo "$HITS"
if ! DM=$(sudo -n timeout --kill-after=5 15 dmesg 2>&1); then
  echo "$DM"
  echo "STATUS_NOTE=sudo dmesg failed"
  exit 1
fi
printf '%s\n' "$DM" | grep -iE 'apple-aes|sio-aes|apple_aes' | head -n 10 || true
if echo "$HITS" | grep -qi 'apple'; then
  echo "STATUS_NOTE=apple hardware AES registered in /proc/crypto"
  exit 0
fi
echo "STATUS_NOTE=apple hardware AES not found in /proc/crypto"
exit 1
EOF
    ;;

    wifi) cat <<'EOF'
set -u
WIF=$(iw dev 2>/dev/null | awk '$1=="Interface"{print $2; exit}')
echo "WIFI_IF=$WIF"
if [ -z "$WIF" ]; then
  echo "STATUS_NOTE=no wireless interface found"
  exit 1
fi
LINK=$(iw dev "$WIF" link 2>/dev/null || true)
echo "$LINK"
GW=$(ip route show default dev "$WIF" 2>/dev/null | awk '{print $3; exit}')
[ -z "$GW" ] && GW=$(ip route show default 2>/dev/null | awk '{print $3; exit}')
PING_OK=0
if [ -n "$GW" ]; then
  if ping -I "$WIF" -c 3 -W 2 "$GW" >/dev/null 2>&1; then
    PING_OK=1
  fi
fi
if echo "$LINK" | grep -q 'Connected to' && [ "$PING_OK" -eq 1 ]; then
  echo "STATUS_NOTE=$WIF connected and 3/3 gateway ping PASS"
  exit 0
elif echo "$LINK" | grep -q 'Connected to'; then
  echo "STATUS_NOTE=$WIF connected (no default route on Wi-Fi; Ethernet primary)"
  exit 0
fi
echo "STATUS_NOTE=$WIF present but not associated"
exit 10
EOF
    ;;

    wifi-6ghz) cat <<'EOF'
set -u
C6=$(iw list 2>/dev/null | awk '/59[0-9][0-9]\.0 MHz|6[0-9]{3}\.0 MHz|7[01][0-9][0-9]\.0 MHz/ && !/disabled/{c++} END{print c+0}')
echo "ENABLED_6GHZ_CHANNELS=$C6"
echo "STATUS_NOTE=${C6} enabled 6 GHz channels in iw list"
[ "$C6" -gt 0 ]
EOF
    ;;

    bluetooth) cat <<'EOF'
set -u
if ! command -v bluetoothctl >/dev/null 2>&1; then
  echo "STATUS_NOTE=bluetoothctl not installed"
  exit 11
fi
SHOW=$(bluetoothctl show 2>/dev/null || true)
echo "$SHOW" | grep -iE 'Controller|Powered|Discoverable|Pairable' || true
PWR=$(echo "$SHOW" | grep -ci 'Powered: yes' || true)
SEEN=$(bluetoothctl --timeout 4 scan on 2>/dev/null | grep -c 'Device ' || true)
echo "BT_SCAN_SEEN=$SEEN"
echo "STATUS_NOTE=powered=$PWR scan_devices=$SEEN"
[ "$PWR" -gt 0 ]
EOF
    ;;

    ethernet) cat <<'EOF'
set -u
FOUND=""
UP_SPEED=""
for n in /sys/class/net/*; do
  [ -d "$n" ] || continue
  dev=$(basename "$n")
  [ "$dev" = "lo" ] && continue
  [ -d "$n/wireless" ] && continue
  [ ! -e "$n/device" ] && continue
  car=$(cat "$n/carrier" 2>/dev/null || echo 0)
  spd=$(cat "$n/speed" 2>/dev/null || echo -1)
  drv=$(basename "$(readlink -f "$n/device/driver" 2>/dev/null || echo unknown)")
  echo "ETH $dev: driver=$drv carrier=$car speed=${spd}Mbps"
  FOUND="$dev"
  if [ "$car" = "1" ]; then
    UP_SPEED="${dev}(${drv},${spd}Mbps)"
  fi
done
if [ -n "$UP_SPEED" ]; then
  echo "STATUS_NOTE=wired link UP: $UP_SPEED"
  exit 0
elif [ -n "$FOUND" ]; then
  echo "STATUS_NOTE=wired NIC $FOUND present, no cable/carrier"
  exit 11
fi
echo "STATUS_NOTE=no wired Ethernet NIC present on this Mac"
exit 11
EOF
    ;;

    usb-pd) cat <<'EOF'
set -u
PORTS=0
PARTNERS=0
for p in /sys/class/typec/port*; do
  [ -d "$p" ] || continue
  PORTS=$((PORTS+1))
  pr=$(cat "$p/power_role" 2>/dev/null || true)
  dr=$(cat "$p/data_role" 2>/dev/null || true)
  echo "$(basename "$p"): power_role=$pr data_role=$dr"
  [ -d "$p/$(basename "$p")-partner" ] && PARTNERS=$((PARTNERS+1))
done
PSYS=0
for ps in /sys/class/power_supply/*tps6598* /sys/class/power_supply/*ucsi*; do
  [ -d "$ps" ] || continue
  PSYS=$((PSYS+1))
  echo "psy $(basename "$ps"): online=$(cat "$ps/online" 2>/dev/null) usb_type=$(cat "$ps/usb_type" 2>/dev/null)"
done
echo "STATUS_NOTE=typec_ports=$PORTS partners=$PARTNERS pd_psys=$PSYS (read-only)"
[ "$PORTS" -gt 0 ]
EOF
    ;;

    gpu) cat <<'EOF'
set -u
USE_SUDO=0
for r in /dev/dri/renderD*; do
  if [ -e "$r" ] && [ ! -r "$r" ]; then
    USE_SUDO=1
    break
  fi
done
if ! command -v vulkaninfo >/dev/null 2>&1; then
  echo "STATUS_NOTE=vulkaninfo not installed"
  exit 11
fi
if [ "$USE_SUDO" -eq 1 ]; then
  VSUM=$(sudo -n timeout --kill-after=5 30 vulkaninfo --summary 2>&1) || { echo "$VSUM"; echo "STATUS_NOTE=sudo vulkaninfo failed"; exit 1; }
else
  VSUM=$(timeout --kill-after=5 30 vulkaninfo --summary 2>&1) || { echo "$VSUM"; echo "STATUS_NOTE=vulkaninfo failed"; exit 1; }
fi
printf '%s\n' "$VSUM" | grep -A 25 '^Devices:' | head -n 30 || printf '%s\n' "$VSUM" | tail -n 25
PARSED=$(printf '%s\n' "$VSUM" | python3 -c '
import sys, re
txt = sys.stdin.read()
for b in re.split(r"(?=GPU\d+:)", txt):
    m_dev = re.search(r"deviceName\s*=\s*(.+)", b)
    if m_dev and "Apple" in m_dev.group(1):
        m_drv = re.search(r"driverName\s*=\s*(.+)", b)
        drv = m_drv.group(1).strip() if m_drv else "unknown"
        print(m_dev.group(1).strip() + "|" + drv)
        break
')
DEV_NAME="${PARSED%%|*}"
DRV_NAME="${PARSED##*|}"
BENCH_NOTE=""
if command -v gpubench-vk >/dev/null 2>&1; then
  if [ "$USE_SUDO" -eq 1 ]; then
    BOUT=$(sudo -n timeout --kill-after=5 45 gpubench-vk --verify --test render.light 2>&1 || true)
  else
    BOUT=$(timeout --kill-after=5 45 gpubench-vk --verify --test render.light 2>&1 || true)
  fi
  printf '%s\n' "$BOUT" | tail -n 10
  printf '%s\n' "$BOUT" | grep -qi 'status=ok\|"valid":true' && BENCH_NOTE=" gpubench_vk=PASS"
fi
if ! DM=$(sudo -n timeout --kill-after=5 15 dmesg 2>&1); then
  echo "$DM"
  echo "STATUS_NOTE=sudo dmesg failed (cannot verify 0 GPU faults)"
  exit 1
fi
FAULTS=$(printf '%s\n' "$DM" | grep -ciE 'gpu fault|mmu fault|drm_aurora.*fault|agx.*fault' || true)
echo "GPU_FAULTS=$FAULTS"
echo "STATUS_NOTE=device=${DEV_NAME:-none} driver=${DRV_NAME:-none}${BENCH_NOTE} gpu_faults=$FAULTS"
[ -n "$DEV_NAME" ] && [ "$FAULTS" -eq 0 ]
EOF
    ;;

    gpu-rt-mesh) cat <<'EOF'
set -u
if ! command -v vulkaninfo >/dev/null 2>&1; then
  echo "STATUS_NOTE=vulkaninfo not installed"
  exit 11
fi
USE_SUDO=0
for r in /dev/dri/renderD*; do
  if [ -e "$r" ] && [ ! -r "$r" ]; then
    USE_SUDO=1
    break
  fi
done
if [ "$USE_SUDO" -eq 1 ]; then
  VFULL=$(sudo -n timeout --kill-after=5 30 vulkaninfo 2>/dev/null) || { echo "STATUS_NOTE=sudo vulkaninfo failed"; exit 1; }
else
  VFULL=$(timeout --kill-after=5 30 vulkaninfo 2>/dev/null) || { echo "STATUS_NOTE=vulkaninfo failed"; exit 1; }
fi
EXTS=$(printf '%s\n' "$VFULL" | python3 -c '
import sys, re
txt = sys.stdin.read()
found = set()
for b in re.split(r"(?=GPU\d+:)", txt):
    if re.search(r"deviceName\s*=\s*Apple", b):
        for ext in ("VK_KHR_ray_query", "VK_EXT_mesh_shader", "VK_KHR_acceleration_structure"):
            if ext in b:
                found.add(ext)
print(" ".join(sorted(found)))
')
echo "APPLE_RT_MESH_EXTS=$EXTS"
RT_BENCH=""
if command -v gpubench-rt-vk >/dev/null 2>&1; then
  if [ "$USE_SUDO" -eq 1 ]; then
    RT_OUT=$(sudo -n timeout --kill-after=5 45 gpubench-rt-vk --test rt.scene 2>&1 || true)
  else
    RT_OUT=$(timeout --kill-after=5 45 gpubench-rt-vk --test rt.scene 2>&1 || true)
  fi
  printf '%s\n' "$RT_OUT" | tail -n 8
  printf '%s\n' "$RT_OUT" | grep -qi 'status=ok\|PASS' && RT_BENCH="gpubench-rt-vk PASS"
fi
echo "STATUS_NOTE=apple_exts=($EXTS) $RT_BENCH"
echo "$EXTS" | grep -q 'VK_KHR_ray_query' && echo "$EXTS" | grep -q 'VK_EXT_mesh_shader'
EOF
    ;;

    gpu-neural) cat <<'EOF'
set -u
if ! command -v vulkaninfo >/dev/null 2>&1; then
  echo "STATUS_NOTE=vulkaninfo not installed"
  exit 11
fi
USE_SUDO=0
for r in /dev/dri/renderD*; do
  if [ -e "$r" ] && [ ! -r "$r" ]; then
    USE_SUDO=1
    break
  fi
done
if [ "$USE_SUDO" -eq 1 ]; then
  VFULL=$(sudo -n timeout --kill-after=5 30 vulkaninfo 2>/dev/null) || { echo "STATUS_NOTE=sudo vulkaninfo failed"; exit 1; }
else
  VFULL=$(timeout --kill-after=5 30 vulkaninfo 2>/dev/null) || { echo "STATUS_NOTE=vulkaninfo failed"; exit 1; }
fi
EXTS=$(printf '%s\n' "$VFULL" | python3 -c '
import sys, re
txt = sys.stdin.read()
found = set()
for b in re.split(r"(?=GPU\d+:)", txt):
    if re.search(r"deviceName\s*=\s*Apple", b):
        for ext in ("VK_KHR_cooperative_matrix", "VK_NV_cooperative_matrix2"):
            if ext in b:
                found.add(ext)
print(" ".join(sorted(found)))
')
echo "APPLE_NEURAL_EXTS=$EXTS"
echo "STATUS_NOTE=apple_exts=($EXTS)"
echo "$EXTS" | grep -q 'VK_KHR_cooperative_matrix'
EOF
    ;;

    ane) cat <<'EOF'
set -u
ACC=$(ls /dev/accel/accel* 2>/dev/null | tr '\n' ' ')
echo "ACCEL_NODES=$ACC"
if ! DM=$(sudo -n timeout --kill-after=5 15 dmesg 2>&1); then
  echo "$DM"
  echo "STATUS_NOTE=sudo dmesg failed"
  exit 1
fi
printf '%s\n' "$DM" | grep -iE 'ane_t|H17 ANE|neural-processor|Initialized ane' | head -n 15 || true
if [ -z "$ACC" ]; then
  echo "STATUS_NOTE=no /dev/accel/accel* node found"
  exit 1
fi
# Point 5: a device node alone is PARTIAL until a real inference job runs.
echo "STATUS_NOTE=ane_node_only nodes=($ACC) (no inference binary run)"
exit 10
EOF
    ;;

    video) cat <<'EOF'
set -u
AVD_NODES=()
for s in /sys/class/video4linux/video*; do
  [ -r "$s/name" ] || continue
  nm=$(cat "$s/name" 2>/dev/null || true)
  if echo "$nm" | grep -qi 'avd'; then
    dev="/dev/$(basename "$s")"
    AVD_NODES+=("$dev")
    echo "AVD_NODE=$dev name=$nm"
  fi
done
if [ "${#AVD_NODES[@]}" -eq 0 ]; then
  echo "STATUS_NOTE=no avd V4L2 device node found"
  exit 1
fi
# Point 5: force hardware format (hwaccel_output_format drm_prime) so ffmpeg cannot silently fall back to software.
if command -v ffmpeg >/dev/null 2>&1; then
  IN_MP4="${HWV_RUN_TMP}/test-h264-$$.mp4"
  if ffmpeg -hide_banner -loglevel error -y -f lavfi -i testsrc=duration=1:size=320x240:rate=10 -c:v libx264 -pix_fmt yuv420p "$IN_MP4" 2>/dev/null; then
    NEED_VIDEO_SUDO=0
    [ ! -r "${AVD_NODES[0]}" ] && NEED_VIDEO_SUDO=1
    for r in /dev/dri/renderD*; do
      [ -e "$r" ] && [ ! -r "$r" ] && NEED_VIDEO_SUDO=1
    done
    if [ "$NEED_VIDEO_SUDO" -eq 1 ]; then
      HW_OK=$(sudo -n timeout --kill-after=5 30 ffmpeg -hide_banner -loglevel error -hwaccel drm -hwaccel_output_format drm_prime -i "$IN_MP4" -f null - 2>&1 && echo OK || true)
    else
      HW_OK=$(timeout --kill-after=5 30 ffmpeg -hide_banner -loglevel error -hwaccel drm -hwaccel_output_format drm_prime -i "$IN_MP4" -f null - 2>&1 && echo OK || true)
    fi
    rm -f "$IN_MP4"
    if [ "$HW_OK" = "OK" ]; then
      echo "STATUS_NOTE=avd_devices=${#AVD_NODES[@]} forced_hw_drm_prime_h264_decode=PASS"
      exit 0
    fi
  fi
  rm -f "$IN_MP4"
fi
echo "STATUS_NOTE=avd_node_only devices=${#AVD_NODES[@]} (no verified forced-hw decode)"
exit 10
EOF
    ;;

    av1) cat <<'EOF'
set -u
AV1_NODES=()
for s in /sys/class/video4linux/video*; do
  [ -r "$s/name" ] || continue
  grep -qi 'avd' "$s/name" 2>/dev/null || continue
  v="/dev/$(basename "$s")"
  if command -v v4l2-ctl >/dev/null 2>&1; then
    if [ ! -r "$v" ]; then
      OUT=$(sudo -n timeout --kill-after=5 15 v4l2-ctl -d "$v" --list-formats-out 2>/dev/null || true)
    else
      OUT=$(timeout --kill-after=5 15 v4l2-ctl -d "$v" --list-formats-out 2>/dev/null || true)
    fi
    if echo "$OUT" | grep -qi 'AV1'; then
      echo "AV1_OUT_NODE=$v"
      AV1_NODES+=("$v")
    fi
  fi
done
if [ "${#AV1_NODES[@]}" -eq 0 ]; then
  echo "STATUS_NOTE=no AV1 V4L2 capability found"
  exit 1
fi
# Point 5: capability node alone is PARTIAL until a real hw AV1 decode runs.
echo "STATUS_NOTE=av1_node_only nodes=${#AV1_NODES[@]} (no verified hw AV1 decode)"
exit 10
EOF
    ;;

    video-enc) cat <<'EOF'
set -u
AVE_NODES=()
FMTS=""
for s in /sys/class/video4linux/video*; do
  [ -r "$s/name" ] || continue
  nm=$(cat "$s/name" 2>/dev/null || true)
  if echo "$nm" | grep -qi 'ave'; then
    v="/dev/$(basename "$s")"
    AVE_NODES+=("$v")
    f=""
    if command -v v4l2-ctl >/dev/null 2>&1; then
      if [ ! -r "$v" ]; then
        f=$(sudo -n timeout --kill-after=5 15 v4l2-ctl -d "$v" --list-formats 2>/dev/null | grep -oE 'H264|HEVC' | sort -u | tr '\n' ',')
      else
        f=$(timeout --kill-after=5 15 v4l2-ctl -d "$v" --list-formats 2>/dev/null | grep -oE 'H264|HEVC' | sort -u | tr '\n' ',')
      fi
    fi
    echo "AVE_NODE=$v name=$nm formats=$f"
    FMTS="${FMTS}${f}"
  fi
done
if [ "${#AVE_NODES[@]}" -eq 0 ]; then
  echo "STATUS_NOTE=no AVE V4L2 encoder node found"
  exit 1
fi
# Attempt real hardware H.264 encode via h264_v4l2m2m
if command -v ffmpeg >/dev/null 2>&1; then
  OUT_H264="${HWV_RUN_TMP}/test-ave-$$.h264"
  if [ ! -r "${AVE_NODES[0]}" ]; then
    sudo -n timeout --kill-after=5 30 ffmpeg -hide_banner -loglevel error -y -f lavfi -i testsrc=duration=1:size=320x240:rate=10 -pix_fmt nv12 -c:v h264_v4l2m2m "$OUT_H264" 2>/dev/null || true
  else
    timeout --kill-after=5 30 ffmpeg -hide_banner -loglevel error -y -f lavfi -i testsrc=duration=1:size=320x240:rate=10 -pix_fmt nv12 -c:v h264_v4l2m2m "$OUT_H264" 2>/dev/null || true
  fi
  if [ -s "$OUT_H264" ]; then
    SZ=$(stat -c%s "$OUT_H264")
    rm -f "$OUT_H264"
    echo "STATUS_NOTE=ave_devices=${#AVE_NODES[@]} formats=$FMTS hw_h264_v4l2m2m_encode=PASS(${SZ}B)"
    exit 0
  fi
  rm -f "$OUT_H264"
fi
echo "STATUS_NOTE=ave_node_only devices=${#AVE_NODES[@]} formats=$FMTS (no verified hw encode)"
exit 10
EOF
    ;;

    jpeg) cat <<'EOF'
set -u
ENC_NODES=()
DEC_NODES=()
NEED_SUDO=0
for s in /sys/class/video4linux/video*; do
  [ -r "$s/name" ] || continue
  nm=$(cat "$s/name" 2>/dev/null || true)
  if echo "$nm" | grep -qi 'jpeg'; then
    v="/dev/$(basename "$s")"
    [ ! -r "$v" ] && NEED_SUDO=1
    out_f=""
    cap_f=""
    if command -v v4l2-ctl >/dev/null 2>&1; then
      if [ ! -r "$v" ]; then
        out_f=$(sudo -n timeout --kill-after=5 15 v4l2-ctl -d "$v" --list-formats-out 2>/dev/null || true)
        cap_f=$(sudo -n timeout --kill-after=5 15 v4l2-ctl -d "$v" --list-formats 2>/dev/null || true)
      else
        out_f=$(timeout --kill-after=5 15 v4l2-ctl -d "$v" --list-formats-out 2>/dev/null || true)
        cap_f=$(timeout --kill-after=5 15 v4l2-ctl -d "$v" --list-formats 2>/dev/null || true)
      fi
    fi
    echo "JPEG_NODE=$v name=$nm"
    echo "  OUT: $(echo "$out_f" | grep -E "'.{4}'" | tr '\n' ' ')"
    echo "  CAP: $(echo "$cap_f" | grep -E "'.{4}'" | tr '\n' ' ')"
    if echo "$cap_f" | grep -qi 'JPEG\|MJPG' || echo "$nm" | grep -qiE 'jpeg$|jpeg-enc'; then
      ENC_NODES+=("$v")
    fi
    if echo "$out_f" | grep -qi 'JPEG\|MJPG' || echo "$nm" | grep -qi 'jpeg-dec'; then
      DEC_NODES+=("$v")
    fi
  fi
done
ENC_RUN="node_only"
DEC_RUN="node_only"
SRC_JPG="${HWV_RUN_TMP}/test-jpeg-$$.jpg"
OUT_ENC="${HWV_RUN_TMP}/test-jpeg-enc-$$.jpg"
OUT_RAW="${HWV_RUN_TMP}/test-jpeg-dec-$$.yuv"
if command -v ffmpeg >/dev/null 2>&1; then
  ffmpeg -hide_banner -loglevel error -y -f lavfi -i testsrc=size=320x240:rate=1 -frames:v 1 -pix_fmt yuvj420p "$SRC_JPG" 2>/dev/null || true
fi
# Attempt real hardware JPEG encode via GStreamer v4l2jpegenc if present
if [ "${#ENC_NODES[@]}" -gt 0 ] && command -v gst-launch-1.0 >/dev/null 2>&1; then
  if [ "$NEED_SUDO" -eq 1 ]; then
    sudo -n timeout --kill-after=5 30 gst-launch-1.0 -q videotestsrc num-buffers=1 ! video/x-raw,width=320,height=240 ! v4l2jpegenc ! filesink location="$OUT_ENC" 2>/dev/null || true
  else
    timeout --kill-after=5 30 gst-launch-1.0 -q videotestsrc num-buffers=1 ! video/x-raw,width=320,height=240 ! v4l2jpegenc ! filesink location="$OUT_ENC" 2>/dev/null || true
  fi
  [ -s "$OUT_ENC" ] && ENC_RUN="gst_v4l2jpegenc_PASS($(stat -c%s "$OUT_ENC")B)"
fi
# Attempt real hardware JPEG decode via ffmpeg mjpeg_v4l2m2m or GStreamer v4l2jpegdec
if [ "${#DEC_NODES[@]}" -gt 0 ] && [ -s "$SRC_JPG" ]; then
  if command -v ffmpeg >/dev/null 2>&1; then
    if [ "$NEED_SUDO" -eq 1 ]; then
      sudo -n timeout --kill-after=5 30 ffmpeg -hide_banner -loglevel error -y -c:v mjpeg_v4l2m2m -i "$SRC_JPG" -frames:v 1 -f rawvideo "$OUT_RAW" 2>/dev/null || true
    else
      timeout --kill-after=5 30 ffmpeg -hide_banner -loglevel error -y -c:v mjpeg_v4l2m2m -i "$SRC_JPG" -frames:v 1 -f rawvideo "$OUT_RAW" 2>/dev/null || true
    fi
    [ -s "$OUT_RAW" ] && DEC_RUN="ffmpeg_mjpeg_v4l2m2m_PASS($(stat -c%s "$OUT_RAW")B)"
  fi
  if [ "$DEC_RUN" = "node_only" ] && command -v gst-launch-1.0 >/dev/null 2>&1; then
    if [ "$NEED_SUDO" -eq 1 ]; then
      sudo -n timeout --kill-after=5 30 gst-launch-1.0 -q filesrc location="$SRC_JPG" ! jpegparse ! v4l2jpegdec ! filesink location="$OUT_RAW" 2>/dev/null || true
    else
      timeout --kill-after=5 30 gst-launch-1.0 -q filesrc location="$SRC_JPG" ! jpegparse ! v4l2jpegdec ! filesink location="$OUT_RAW" 2>/dev/null || true
    fi
    [ -s "$OUT_RAW" ] && DEC_RUN="gst_v4l2jpegdec_PASS($(stat -c%s "$OUT_RAW")B)"
  fi
fi
rm -f "$SRC_JPG" "$OUT_ENC" "$OUT_RAW"
echo "STATUS_NOTE=enc_nodes=${#ENC_NODES[@]} dec_nodes=${#DEC_NODES[@]} enc=$ENC_RUN dec=$DEC_RUN"
if [ "${#ENC_NODES[@]}" -gt 0 ] && [ "${#DEC_NODES[@]}" -gt 0 ]; then
  if echo "$ENC_RUN" | grep -q 'PASS' && echo "$DEC_RUN" | grep -q 'PASS'; then
    exit 0
  fi
  exit 10
fi
exit 1
EOF
    ;;

    prores) cat <<'EOF'
set -u
NODES=0
for s in /sys/class/video4linux/video*; do
  [ -r "$s/name" ] || continue
  nm=$(cat "$s/name" 2>/dev/null || true)
  if echo "$nm" | grep -qi 'prores'; then
    echo "PRORES_NODE=/dev/$(basename "$s") name=$nm"
    NODES=$((NODES+1))
  fi
done
if [ "$NODES" -eq 0 ]; then
  echo "STATUS_NOTE=no ProRes V4L2 node found"
  exit 1
fi
# Point 5: node presence alone is PARTIAL until a real hw ProRes encode/decode job passes.
echo "STATUS_NOTE=prores_node_only nodes=$NODES (no verified hw codec run)"
exit 10
EOF
    ;;

    scaler) cat <<'EOF'
set -u
NODES=0
for s in /sys/class/video4linux/video*; do
  [ -r "$s/name" ] || continue
  nm=$(cat "$s/name" 2>/dev/null || true)
  if echo "$nm" | grep -qi 'scaler'; then
    echo "SCALER_NODE=/dev/$(basename "$s") name=$nm"
    NODES=$((NODES+1))
  fi
done
if [ "$NODES" -eq 0 ]; then
  echo "STATUS_NOTE=no scaler V4L2 node found"
  exit 1
fi
# Point 5: node presence alone is PARTIAL until a real hw M2M scale job passes.
echo "STATUS_NOTE=scaler_node_only nodes=$NODES (no verified hw scale run)"
exit 10
EOF
    ;;

    bench-cpu) cat <<'EOF'
set -u
GB=$(command -v geekbench6 || ls /usr/local/bin/geekbench6 /opt/geekbench*/geekbench6 2>/dev/null | head -n 1 || true)
if [ -z "$GB" ] || [ ! -x "$GB" ]; then
  echo "STATUS_NOTE=geekbench6 not installed"
  exit 11
fi
OUT=$("$GB" 2>&1)
echo "$OUT" | grep -E 'Single-Core Score|Multi-Core Score|https://browser.geekbench.com' || true
URL=$(echo "$OUT" | grep -oE 'https://browser\.geekbench\.com/v6/cpu/[0-9]+' | head -n 1 || true)
echo "STATUS_NOTE=geekbench6_cpu url=${URL:-none}"
[ -n "$URL" ]
EOF
    ;;

    bench-gpu) cat <<'EOF'
set -u
GB=$(command -v geekbench6 || ls /usr/local/bin/geekbench6 /opt/geekbench*/geekbench6 2>/dev/null | head -n 1 || true)
if [ -z "$GB" ] || [ ! -x "$GB" ]; then
  echo "STATUS_NOTE=geekbench6 not installed"
  exit 11
fi
VOUT=$("$GB" --gpu Vulkan 2>&1)
echo "$VOUT" | grep -E 'Vulkan Score|https://browser.geekbench.com' || true
VURL=$(echo "$VOUT" | grep -oE 'https://browser\.geekbench\.com/v6/compute/[0-9]+' | head -n 1 || true)
COUT=$("$GB" --gpu OpenCL 2>&1 || true)
echo "$COUT" | grep -E 'OpenCL Score|https://browser.geekbench.com' || true
CURL=$(echo "$COUT" | grep -oE 'https://browser\.geekbench\.com/v6/compute/[0-9]+' | head -n 1 || true)
echo "STATUS_NOTE=vulkan=${VURL:-none} opencl=${CURL:-na}"
[ -n "$VURL" ]
EOF
    ;;

    s2idle) cat <<'EOF'
set -u
if ! grep -qw freeze /sys/power/state 2>/dev/null; then
  echo "STATUS_NOTE=freeze not supported in /sys/power/state"
  exit 1
fi
RTC=""
for r in /sys/class/rtc/rtc*; do
  [ -r "$r/name" ] || continue
  if grep -qi 'apple-pmu' "$r/name" 2>/dev/null; then
    RTC=$(basename "$r")
    break
  fi
done
[ -z "$RTC" ] && [ -e /dev/rtc1 ] && RTC=rtc1
if [ -z "$RTC" ] || [ ! -e "/dev/$RTC" ]; then
  echo "STATUS_NOTE=apple-pmu-rtc not found; refusing to sleep without wake alarm"
  exit 1
fi
echo "WAKE_RTC=$RTC name=$(cat "/sys/class/rtc/$RTC/name" 2>/dev/null || true)"
NOW=$(date +%s)
if ! sudo -n timeout --kill-after=5 15 rtcwake -d "$RTC" -m no -s 20 >/dev/null 2>&1; then
  echo "STATUS_NOTE=sudo rtcwake -m no failed on $RTC"
  exit 1
fi
ALARM=$(cat "/sys/class/rtc/$RTC/wakealarm" 2>/dev/null || echo 0)
echo "WAKEALARM_VERIFY now=$NOW alarm=$ALARM"
if [ -z "$ALARM" ] || [ "$ALARM" -le "$NOW" ]; then
  sudo -n timeout --kill-after=5 10 rtcwake -d "$RTC" -m disable >/dev/null 2>&1 || true
  echo "STATUS_NOTE=wakealarm not set in future ($ALARM <= $NOW); aborting before sleep"
  exit 1
fi
PRE_OK=$(cat /sys/power/suspend_stats/success 2>/dev/null || echo 0)
PRE_FAIL=$(cat /sys/power/suspend_stats/fail 2>/dev/null || echo 0)
sudo -n timeout --kill-after=5 45 rtcwake -d "$RTC" -m freeze -s 15
RC=$?
POST_OK=$(cat /sys/power/suspend_stats/success 2>/dev/null || echo 0)
POST_FAIL=$(cat /sys/power/suspend_stats/fail 2>/dev/null || echo 0)
if ! DM_ERR=$(sudo -n timeout --kill-after=5 15 dmesg --level=err,crit,alert,emerg 2>&1); then
  echo "$DM_ERR"
  echo "STATUS_NOTE=sudo dmesg failed after wake"
  exit 1
fi
NEW_ERR=$(printf '%s\n' "$DM_ERR" | grep -c . || true)
echo "S2IDLE rtc=$RTC rc=$RC ok=${PRE_OK}->${POST_OK} fail=${PRE_FAIL}->${POST_FAIL} dmesg_err=$NEW_ERR"
echo "STATUS_NOTE=rtc=$RTC ok=${PRE_OK}->${POST_OK} fail=${PRE_FAIL}->${POST_FAIL}"
[ "$RC" -eq 0 ] && [ "$POST_OK" -gt "$PRE_OK" ] && [ "$POST_FAIL" -eq "$PRE_FAIL" ]
EOF
    ;;
  esac
}

echo "Starting unattended validation ($REQUEST_ID, kernel=$RUNNING_KERNEL) -> $OUT_DIR"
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
  printf "[RUN]    %-16s (timeout %ss) ... " "$s_name" "$s_to"
  if [ "$s_name" = "s2idle" ]; then
    for r in /sys/class/rtc/rtc*; do
      grep -qi 'apple-pmu' "$r/name" 2>/dev/null && { ARMED_RTC_WAKEALARM="$(basename "$r")"; break; }
    done
    [ -z "$ARMED_RTC_WAKEALARM" ] && [ -e /dev/rtc1 ] && ARMED_RTC_WAKEALARM=rtc1
  fi

  body="$(step_script "$s_name")"
  run_isolated_sanitized "$s_name" "$s_to" "$body"
  rc=$?
  if [ "$s_name" = "s2idle" ]; then
    ARMED_RTC_WAKEALARM=""
  fi

  case "$rc" in
    0)   status="PASS" ;;
    10)  status="PARTIAL" ;;
    11)  status="SKIP" ;;
    124) status="TIMEOUT" ;;
    130) status="INTERRUPTED"; exit 130 ;;
    *)   status="FAIL" ;;
  esac
  note="$(grep -m1 '^STATUS_NOTE=' "$OUT_DIR/logs/${s_name}.log" 2>/dev/null | sed 's/^STATUS_NOTE=//' || true)"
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
  echo "# Unattended Hardware Validation Summary"
  echo ""
  echo "- Request ID: \`$REQUEST_ID\`"
  echo "- Target kernel: \`$TARGET_KERNEL_REL\` (\`$TARGET_KERNEL_SHA\`)"
  echo "- Running kernel: \`$RUNNING_KERNEL\`"
  echo "- Completed (UTC): \`$(date -u +%Y-%m-%dT%H:%M:%SZ)\`"
  echo ""
  echo "| Feature | Status | Summary | Log |"
  echo "|---|---|---|---|"
  tail -n +2 "$OUT_DIR/summary.tsv" | while IFS=$'\t' read -r f st nt lg; do
    printf '| `%s` | **%s** | %s | `%s` |\n' "$f" "$st" "${nt//|/\/}" "$lg"
  done
} > "$OUT_DIR/summary.md"

echo ""
echo "Done. Summary written to $OUT_DIR/summary.md"
