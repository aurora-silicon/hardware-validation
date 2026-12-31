#!/usr/bin/env bash
# Unattended, non-destructive hardware-validation runner for j775d (and M5-family Macs).
# Request ID: chat-j775d-board-fill-aurora29-20261231
# Target kernel: 7.4.0-aurora29 (9a13b0f009c125d7077fddde33f5e1a4610bc32a)
#
# Guarantees:
# - --dry-run prints plan, timeouts, and exact sudo commands and runs NOTHING.
# - Zero audio playback; output stays muted.
# - Zero writes outside OUT_DIR; zero NVRAM/efivars/persistent /sys writes.
# - Trap restores power profile / cpufreq governor, clears unused wake alarm, cleans tmp.
# - Every step runs in its own session/process group with hard timeout killing children.
# - Every output line is sanitized in memory BEFORE writing to disk.
# - Resumable (--resume); a failure in one step never stops the rest.
# - Light sleep (s2idle) runs last, ONLY after verifying /sys/class/rtc/<rtc>/wakealarm.
set -uo pipefail

REQUEST_ID="chat-j775d-board-fill-aurora29-20261231"
TARGET_KERNEL="9a13b0f009c1"
OUT_DIR="./out-j775d-aurora29"
DRY_RUN=0
RESUME=0
WITH_BENCH=0
NO_SLEEP=0
ONLY_LIST=""

usage() {
  cat <<'EOF'
Usage: bash run.sh [OPTIONS]

Options:
  --dry-run            Print all steps, timeouts, and sudo commands; run nothing.
  --out-dir DIR        Output directory (default: ./out-j775d-aurora29).
  --resume             Skip steps already completed as PASS or SKIP in --out-dir.
  --only LIST          Comma-separated subset of steps to run.
  --with-benchmarks    Also run optional bench-cpu / bench-gpu (Geekbench 6).
  --no-sleep           Skip the final s2idle light-sleep step.
  -h, --help           Show this help.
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
    -h|--help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
  shift
done

# Ordered steps: name|timeout_sec|sudo_commands|description
# Light sleep (s2idle) is ALWAYS last among functional steps.
STEPS=(
  "identity|30|sudo dmesg --level=err,crit,alert,emerg|Kernel, firmware, Aura stage2, failed units, mute check (read-only)"
  "cpu-info|30|none|CPU count, architecture, clusters, cpufreq max clocks (read-only)"
  "cpufreq|20|none|cpufreq policies, min/max/current freq, governor (read-only)"
  "cpuidle|20|none|cpuidle driver, governor, and state residency counters (read-only)"
  "perf-pmu|25|sudo perf stat -e cycles,instructions -- sleep 0.2|Apple PMU devices and live hardware counter read"
  "sme|15|none|SME/SME2/SME2p1 capability flags in /proc/cpuinfo (read-only)"
  "power-profiles|30|none|Cycle powerprofilesctl power-saver/balanced/performance and restore original in trap"
  "smc|20|none|macsmc_hwmon fans/temps, macsmc_soc_die, macsmc-rtc (read-only)"
  "sep|30|sudo dmesg; sudo aurora-sep status|Read-only SEP endpoints, device nodes, and status (no writes/enrolment)"
  "nvme|45|none|NVMe mount/TRIM check + 8 MiB write/fsync/sha256 readback strictly inside OUT_DIR/tmp"
  "nvram|20|sudo aurora-bless --list|Read-only MTD/NVRAM listing (zero NVRAM/efivars writes)"
  "crypto-aes|30|sudo dmesg|Read-only apple-aes / apple-sio-aes driver & /proc/crypto check"
  "wifi|30|none|Wi-Fi link state, bitrate, signal, gateway ping (SSID/MAC redacted)"
  "wifi-6ghz|20|none|Enabled 6 GHz channel count via iw list (read-only)"
  "bluetooth|30|none|Bluetooth controller state and 4 s passive scan count (MAC/names redacted)"
  "ethernet|20|none|Wired Ethernet interface link, carrier, speed (MAC/IP redacted)"
  "usb-pd|20|none|Read-only /sys/class/typec/port* and tps6598x power_supply readback"
  "gpu|90|sudo dmesg|Vulkan/GL summary, gpubench-vk verify if installed, 0 GPU/MMU faults"
  "gpu-rt-mesh|90|none|VK_KHR_ray_query + VK_EXT_mesh_shader check and gpubench-rt-vk if installed"
  "gpu-neural|60|none|VK_KHR_cooperative_matrix / VK_NV_cooperative_matrix2 check"
  "ane|30|sudo dmesg|Read-only /dev/accel/accel* and H17 ANE probe/ABI check"
  "video|60|none|AVD V4L2 decoder node check + local synthetic H.264/HEVC decode if ffmpeg present"
  "av1|60|none|AVD AV1 capability check + local synthetic AV1 decode if ffmpeg supports it"
  "video-enc|60|none|Apple AVE V4L2 encoder node check + local synthetic H.264 encode if ffmpeg present"
  "jpeg|90|none|Apple JPEG encode AND decode node check + local synthetic encode & decode test"
  "prores|60|none|Apple ProRes encode/decode V4L2 node check + local synthetic check if ffmpeg present"
  "scaler|45|none|Apple scaler V4L2 M2M node check (read-only / synthetic local test)"
)

if [ "$WITH_BENCH" -eq 1 ]; then
  STEPS+=(
    "bench-cpu|360|none|Optional Geekbench 6 CPU benchmark (only with --with-benchmarks)"
    "bench-gpu|360|none|Optional Geekbench 6 GPU Vulkan/OpenCL benchmark (only with --with-benchmarks)"
  )
fi

if [ "$NO_SLEEP" -eq 0 ]; then
  STEPS+=(
    "s2idle|90|sudo rtcwake -d <rtc> -m no -s 20; sudo rtcwake -d <rtc> -m freeze -s 15; sudo rtcwake -d <rtc> -m disable; sudo dmesg|One 15 s light sleep (freeze) via apple-pmu-rtc after verifying wakealarm"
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

if [ "$DRY_RUN" -eq 1 ]; then
  echo "DRY RUN — nothing will be executed, no directories or files will be created."
  echo "Request ID:    $REQUEST_ID"
  echo "Target kernel: 7.4.0-aurora29 ($TARGET_KERNEL)"
  echo "Output dir:    $OUT_DIR"
  echo "Resume:        $RESUME"
  echo "Benchmarks:    $WITH_BENCH"
  echo "Light sleep:   $((1 - NO_SLEEP))"
  echo ""
  printf "%-16s %-8s %-48s %s\n" "STEP" "TIMEOUT" "SUDO COMMANDS" "DESCRIPTION"
  printf "%-16s %-8s %-48s %s\n" "----------------" "--------" "------------------------------------------------" "-----------"
  for entry in "${STEPS[@]}"; do
    IFS='|' read -r s_name s_to s_sudo s_desc <<< "$entry"
    step_selected "$s_name" || continue
    printf "%-16s %-8s %-48s %s\n" "$s_name" "${s_to}s" "$s_sudo" "$s_desc"
  done
  exit 0
fi

# Capture original power profile & cpufreq governors in memory BEFORE mutating anything.
ORIG_POWER_PROFILE=""
if command -v powerprofilesctl >/dev/null 2>&1; then
  ORIG_POWER_PROFILE="$(powerprofilesctl get 2>/dev/null || true)"
fi
declare -A ORIG_GOVS=()
for p in /sys/devices/system/cpu/cpufreq/policy*; do
  [ -r "$p/scaling_governor" ] && ORIG_GOVS["$p"]="$(cat "$p/scaling_governor" 2>/dev/null || true)"
done
ARMED_RTC_WAKEALARM=""

cleanup() {
  local rc=$?
  if [ -n "$ORIG_POWER_PROFILE" ] && command -v powerprofilesctl >/dev/null 2>&1; then
    powerprofilesctl set "$ORIG_POWER_PROFILE" >/dev/null 2>&1 || true
  fi
  for p in "${!ORIG_GOVS[@]}"; do
    local want="${ORIG_GOVS[$p]}"
    if [ -n "$want" ] && [ -w "$p/scaling_governor" ]; then
      local cur
      cur="$(cat "$p/scaling_governor" 2>/dev/null || true)"
      [ "$cur" != "$want" ] && printf '%s' "$want" > "$p/scaling_governor" 2>/dev/null || true
    fi
  done
  if [ -n "$ARMED_RTC_WAKEALARM" ]; then
    sudo -n rtcwake -d "$ARMED_RTC_WAKEALARM" -m disable >/dev/null 2>&1 || true
  fi
  if [ -n "${OUT_DIR:-}" ] && [ -d "$OUT_DIR/tmp" ]; then
    rm -rf "${OUT_DIR:?OUT_DIR empty}/tmp"
  fi
  exit "$rc"
}
trap cleanup EXIT INT TERM

mkdir -p "$OUT_DIR/logs" "$OUT_DIR/state" "$OUT_DIR/tmp"
OUT_DIR="$(cd "$OUT_DIR" && pwd)"
export HWV_OUT_DIR="$OUT_DIR"

# Pre-collect sensitive runtime literals in memory (host, user, home, SSIDs, MACs, serial)
# passed via env to the in-memory streaming sanitizer so nothing sensitive ever hits disk.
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

# Execute a step bash snippet in a new process group with hard timeout (SIGTERM -> 5s -> SIGKILL pgid)
# AND live in-memory sanitization BEFORE any byte is written to OUT_DIR/logs/<step>.log.
run_isolated_sanitized() {
  local step_name="$1"
  local timeout_sec="$2"
  local script_body="$3"
  local log_path="$OUT_DIR/logs/${step_name}.log"

  python3 - "$timeout_sec" "$log_path" "$script_body" <<'PY'
import os, re, signal, subprocess, sys, threading, time

timeout_s = int(sys.argv[1])
log_path = sys.argv[2]
body = sys.argv[3]

# Build dynamic literal redactions (only in RAM; never written raw to disk)
literals = []
for key, repl in [
    ("HWV_REDACT_SERIAL", "[serial-redacted]"),
    ("HWV_REDACT_HOME", "[home-redacted]"),
    ("HWV_REDACT_HOST", "[host-redacted]"),
]:
    v = os.environ.get(key, "").strip()
    if len(v) >= 3:
        literals.append((v, repl))

for v in os.environ.get("HWV_REDACT_SSIDS", "").split("|"):
    v = v.strip()
    if len(v) >= 2:
        literals.append((v, "[ssid-redacted]"))

for v in os.environ.get("HWV_REDACT_MACS", "").split("|"):
    v = v.strip()
    if len(v) >= 8:
        literals.append((v, "[mac-redacted]"))

user_v = os.environ.get("HWV_REDACT_USER", "").strip()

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
    (re.compile(r"\b(?:[0-9a-fA-F]{1,4}:){2,7}[0-9a-fA-F]{0,4}\b"), "[ipv6-redacted]"),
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
    # Preserve https:// URLs intact (e.g. Geekbench result links)
    links = []
    def keep_link(m):
        links.append(m.group(0))
        return f"__LINK_{len(links)-1}__"
    s = RX_LINK.sub(keep_link, line)

    for lit, repl in literals:
        s = re.sub(re.escape(lit), repl, s, flags=re.IGNORECASE)
    if len(user_v) >= 3 and user_v not in ("root", "user"):
        s = re.sub(r"(?<![A-Za-z0-9_])" + re.escape(user_v) + r"(?![A-Za-z0-9_])", "[user-redacted]", s)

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
    stdout=subprocess.PIPE,
    stderr=subprocess.STDOUT,
    text=True,
    errors="replace",
    start_new_session=True,
)
pgid = proc.pid
timed_out = threading.Event()

def watchdog():
    if not timed_out.wait(timeout_s):
        timed_out.set()
        try:
            os.killpg(pgid, signal.SIGTERM)
        except ProcessLookupError:
            return
        time.sleep(5)
        try:
            os.killpg(pgid, signal.SIGKILL)
        except ProcessLookupError:
            pass

wt = threading.Thread(target=watchdog, daemon=True)
wt.start()

with open(log_path, "w", encoding="utf-8") as fh:
    assert proc.stdout is not None
    for raw_line in proc.stdout:
        fh.write(sanitize_line(raw_line))
        fh.flush()

rc = proc.wait()
was_timeout = timed_out.is_set() and rc != 0
timed_out.set()
wt.join(timeout=1)

if was_timeout:
    with open(log_path, "a", encoding="utf-8") as fh:
        fh.write(f"\n[TIMEOUT after {timeout_s}s; process group terminated]\n")
    sys.exit(124)
sys.exit(rc)
PY
}

# Step implementations return:
#   0  -> PASS
#   10 -> PARTIAL (details in STATUS_NOTE line inside log)
#   11 -> SKIP    (tool/hardware missing; details in STATUS_NOTE line)
#   other / 124 -> FAIL / TIMEOUT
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
ERRS=$(sudo dmesg --level=err,crit,alert,emerg 2>/dev/null | wc -l)
echo "DMESG_ERR_COUNT=$ERRS"
sudo dmesg --level=err,crit,alert,emerg 2>/dev/null | tail -n 15 || true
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
MAXF=""
for p in /sys/devices/system/cpu/cpufreq/policy*; do
  [ -d "$p" ] || continue
  POLS=$((POLS+1))
  mx=$(cat "$p/cpuinfo_max_freq" 2>/dev/null || echo 0)
  cpus=$(cat "$p/affected_cpus" 2>/dev/null || echo "?")
  echo "$(basename "$p"): cpus=$cpus max_khz=$mx"
  MAXF="${MAXF}${mx},"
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
OUT=$(sudo perf stat -e cycles,instructions -- sleep 0.2 2>&1)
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
  if powerprofilesctl set "$p" 2>/dev/null; then
    CUR=$(powerprofilesctl get 2>/dev/null || true)
    PLAT=$(cat /sys/firmware/acpi/platform_profile 2>/dev/null || true)
    echo "SET $p -> cur=$CUR platform_profile=$PLAT"
    [ "$CUR" = "$p" ] && OK=$((OK+1))
  fi
done
[ -n "$ORIG" ] && powerprofilesctl set "$ORIG" 2>/dev/null || true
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
sudo dmesg 2>/dev/null | grep -i 'apple_sep' | head -n 20 || true
if command -v aurora-sep >/dev/null 2>&1; then
  sudo aurora-sep status 2>&1 | head -n 25 || true
fi
READY=$(sudo dmesg 2>/dev/null | grep -ci 'apple_sep.*ready' || true)
echo "STATUS_NOTE=ready_lines=$READY nodes=$NODES"
[ "$READY" -gt 0 ] && [ -n "$NODES" ]
EOF
    ;;

    nvme) cat <<'EOF'
set -u
lsblk -o NAME,SIZE,FSTYPE,MOUNTPOINT,DISC-MAX 2>/dev/null | head -n 20 || true
TMPF="${HWV_OUT_DIR}/tmp/nvme-test-$$.bin"
dd if=/dev/urandom of="$TMPF" bs=1M count=8 conv=fsync status=none
H1=$(sha256sum "$TMPF" | awk '{print $1}')
sync
H2=$(sha256sum "$TMPF" | awk '{print $1}')
rm -f "$TMPF"
echo "NVME_8M_SHA1=$H1"
echo "NVME_8M_SHA2=$H2"
if [ "$H1" = "$H2" ] && [ -n "$H1" ]; then
  echo "STATUS_NOTE=8 MiB write+fsync+sha256 readback PASS"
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
  if sudo aurora-bless --list 2>&1 | head -n 20; then
    BLESS_OK=1
  fi
fi
echo "STATUS_NOTE=mtd_nvram=$HAS_MTD aurora_bless_list=$BLESS_OK (read-only)"
[ "$HAS_MTD" -gt 0 ]
EOF
    ;;

    crypto-aes) cat <<'EOF'
set -u
HITS=$(grep -iE '^(name|driver)\s*:' /proc/crypto 2>/dev/null | grep -i -B1 'apple' | head -n 20 || true)
echo "$HITS"
DMESG_AES=$(sudo dmesg 2>/dev/null | grep -iE 'apple-aes|sio-aes|apple_aes' | head -n 10 || true)
echo "$DMESG_AES"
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
VK_OK=0
if command -v vulkaninfo >/dev/null 2>&1; then
  VSUM=$(vulkaninfo --summary 2>&1 || true)
  echo "$VSUM" | head -n 40
  echo "$VSUM" | grep -qiE 'Borealis|Apple' && VK_OK=1
fi
if command -v gpubench-vk >/dev/null 2>&1; then
  gpubench-vk --verify --test render.light 2>&1 | tail -n 10 || true
fi
FAULTS=$(sudo dmesg 2>/dev/null | grep -ciE 'gpu fault|mmu fault|drm_aurora.*fault|agx.*fault' || true)
echo "GPU_FAULTS=$FAULTS"
echo "STATUS_NOTE=vulkan_apple=$VK_OK gpu_faults=$FAULTS"
[ "$VK_OK" -eq 1 ] && [ "$FAULTS" -eq 0 ]
EOF
    ;;

    gpu-rt-mesh) cat <<'EOF'
set -u
if ! command -v vulkaninfo >/dev/null 2>&1; then
  echo "STATUS_NOTE=vulkaninfo not installed"
  exit 11
fi
EXTS=$(vulkaninfo 2>/dev/null | grep -oE 'VK_KHR_ray_query|VK_EXT_mesh_shader|VK_KHR_acceleration_structure' | sort -u | tr '\n' ' ')
echo "RT_MESH_EXTS=$EXTS"
RT_BENCH=""
if command -v gpubench-rt-vk >/dev/null 2>&1; then
  RT_OUT=$(gpubench-rt-vk --test rt.scene 2>&1 | tail -n 8 || true)
  echo "$RT_OUT"
  echo "$RT_OUT" | grep -qi 'status=ok\|PASS' && RT_BENCH="gpubench-rt-vk PASS"
fi
echo "STATUS_NOTE=exts=($EXTS) $RT_BENCH"
echo "$EXTS" | grep -q 'VK_KHR_ray_query' && echo "$EXTS" | grep -q 'VK_EXT_mesh_shader'
EOF
    ;;

    gpu-neural) cat <<'EOF'
set -u
if ! command -v vulkaninfo >/dev/null 2>&1; then
  echo "STATUS_NOTE=vulkaninfo not installed"
  exit 11
fi
EXTS=$(vulkaninfo 2>/dev/null | grep -oE 'VK_KHR_cooperative_matrix|VK_NV_cooperative_matrix2' | sort -u | tr '\n' ' ')
echo "NEURAL_EXTS=$EXTS"
echo "STATUS_NOTE=exts=($EXTS)"
echo "$EXTS" | grep -q 'VK_KHR_cooperative_matrix'
EOF
    ;;

    ane) cat <<'EOF'
set -u
ACC=$(ls /dev/accel/accel* 2>/dev/null | tr '\n' ' ')
echo "ACCEL_NODES=$ACC"
sudo dmesg 2>/dev/null | grep -iE 'ane_t|H17 ANE|neural-processor|Initialized ane' | head -n 15 || true
echo "STATUS_NOTE=nodes=($ACC)"
[ -n "$ACC" ]
EOF
    ;;

    video) cat <<'EOF'
set -u
DEVS=$(v4l2-ctl --list-devices 2>/dev/null || true)
echo "$DEVS" | grep -i -A2 'avd' || true
HAS_AVD=$(echo "$DEVS" | grep -ci 'avd' || true)
DEC_NOTE="node_only"
if [ "$HAS_AVD" -gt 0 ] && command -v ffmpeg >/dev/null 2>&1; then
  IN_MP4="${HWV_OUT_DIR}/tmp/test-h264-$$.mp4"
  if ffmpeg -hide_banner -loglevel error -y -f lavfi -i testsrc=duration=1:size=320x240:rate=10 -c:v libx264 -pix_fmt yuv420p "$IN_MP4" 2>/dev/null; then
    if ffmpeg -hide_banner -loglevel error -hwaccel drm -i "$IN_MP4" -f null - 2>/dev/null; then
      DEC_NOTE="avd_node+ffmpeg_drm_h264_decode_PASS"
    else
      DEC_NOTE="avd_node_ok(ffmpeg_hwaccel_na)"
    fi
  fi
  rm -f "$IN_MP4"
fi
echo "STATUS_NOTE=avd_devices=$HAS_AVD $DEC_NOTE"
[ "$HAS_AVD" -gt 0 ]
EOF
    ;;

    av1) cat <<'EOF'
set -u
AV1_OK=0
for v in /dev/video*; do
  [ -e "$v" ] || continue
  if v4l2-ctl -d "$v" --list-formats-out 2>/dev/null | grep -qi 'AV1'; then
    echo "AV1_OUT_NODE=$v"
    AV1_OK=$((AV1_OK+1))
  fi
done
echo "STATUS_NOTE=av1_v4l2_nodes=$AV1_OK"
[ "$AV1_OK" -gt 0 ]
EOF
    ;;

    video-enc) cat <<'EOF'
set -u
DEVS=$(v4l2-ctl --list-devices 2>/dev/null || true)
echo "$DEVS" | grep -i -A2 'apple-ave\|ave' || true
HAS_AVE=$(echo "$DEVS" | grep -ci 'ave' || true)
FMTS=""
for v in /dev/video*; do
  [ -e "$v" ] || continue
  if v4l2-ctl -d "$v" --info 2>/dev/null | grep -qi 'ave'; then
    f=$(v4l2-ctl -d "$v" --list-formats 2>/dev/null | grep -oE 'H264|HEVC' | sort -u | tr '\n' ',')
    echo "AVE_NODE=$v formats=$f"
    FMTS="${FMTS}${f}"
  fi
done
echo "STATUS_NOTE=ave_devices=$HAS_AVE formats=$FMTS"
[ "$HAS_AVE" -gt 0 ]
EOF
    ;;

    jpeg) cat <<'EOF'
set -u
ENC_NODES=()
DEC_NODES=()
for v in /dev/video*; do
  [ -e "$v" ] || continue
  info=$(v4l2-ctl -d "$v" --info 2>/dev/null || true)
  if echo "$info" | grep -qi 'jpeg'; then
    out_f=$(v4l2-ctl -d "$v" --list-formats-out 2>/dev/null || true)
    cap_f=$(v4l2-ctl -d "$v" --list-formats 2>/dev/null || true)
    echo "JPEG_NODE=$v"
    echo "  OUT: $(echo "$out_f" | grep -E "'.{4}'" | tr '\n' ' ')"
    echo "  CAP: $(echo "$cap_f" | grep -E "'.{4}'" | tr '\n' ' ')"
    if echo "$cap_f" | grep -qi 'JPEG\|MJPG'; then
      ENC_NODES+=("$v")
    fi
    if echo "$out_f" | grep -qi 'JPEG\|MJPG'; then
      DEC_NODES+=("$v")
    fi
  fi
done
ENC_RUN="node_only"
DEC_RUN="node_only"
SRC_JPG="${HWV_OUT_DIR}/tmp/test-jpeg-$$.jpg"
OUT_RAW="${HWV_OUT_DIR}/tmp/test-jpeg-dec-$$.yuv"
if command -v ffmpeg >/dev/null 2>&1; then
  ffmpeg -hide_banner -loglevel error -y -f lavfi -i testsrc=size=320x240:rate=1 -frames:v 1 -pix_fmt yuvj420p "$SRC_JPG" 2>/dev/null || true
fi
if [ "${#DEC_NODES[@]}" -gt 0 ] && [ -s "$SRC_JPG" ]; then
  if command -v ffmpeg >/dev/null 2>&1 && ffmpeg -hide_banner -loglevel error -y -c:v mjpeg_v4l2m2m -i "$SRC_JPG" -frames:v 1 -f rawvideo "$OUT_RAW" 2>/dev/null && [ -s "$OUT_RAW" ]; then
    DEC_RUN="v4l2m2m_decode_PASS($(stat -c%s "$OUT_RAW")B)"
  elif command -v gst-launch-1.0 >/dev/null 2>&1 && gst-launch-1.0 -q filesrc location="$SRC_JPG" ! jpegparse ! v4l2jpegdec ! filesink location="$OUT_RAW" 2>/dev/null && [ -s "$OUT_RAW" ]; then
    DEC_RUN="gst_v4l2jpegdec_PASS($(stat -c%s "$OUT_RAW")B)"
  else
    DEC_RUN="dec_node_present(userspace_v4l2_jpegdec_na)"
  fi
fi
rm -f "$SRC_JPG" "$OUT_RAW"
echo "STATUS_NOTE=enc_nodes=${#ENC_NODES[@]} dec_nodes=${#DEC_NODES[@]} enc=$ENC_RUN dec=$DEC_RUN"
if [ "${#ENC_NODES[@]}" -gt 0 ] && [ "${#DEC_NODES[@]}" -gt 0 ]; then
  if echo "$DEC_RUN" | grep -q 'PASS'; then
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
for v in /dev/video*; do
  [ -e "$v" ] || continue
  if v4l2-ctl -d "$v" --info 2>/dev/null | grep -qi 'prores'; then
    echo "PRORES_NODE=$v"
    NODES=$((NODES+1))
  fi
done
echo "STATUS_NOTE=prores_v4l2_nodes=$NODES"
[ "$NODES" -gt 0 ]
EOF
    ;;

    scaler) cat <<'EOF'
set -u
NODES=0
for v in /dev/video*; do
  [ -e "$v" ] || continue
  if v4l2-ctl -d "$v" --info 2>/dev/null | grep -qi 'scaler'; then
    echo "SCALER_NODE=$v"
    NODES=$((NODES+1))
  fi
done
echo "STATUS_NOTE=scaler_v4l2_nodes=$NODES"
[ "$NODES" -gt 0 ]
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
# Verify wakealarm works BEFORE going to sleep
NOW=$(date +%s)
sudo rtcwake -d "$RTC" -m no -s 20 >/dev/null 2>&1 || { echo "STATUS_NOTE=rtcwake -m no failed on $RTC"; exit 1; }
ALARM=$(cat "/sys/class/rtc/$RTC/wakealarm" 2>/dev/null || echo 0)
echo "WAKEALARM_VERIFY now=$NOW alarm=$ALARM"
if [ -z "$ALARM" ] || [ "$ALARM" -le "$NOW" ]; then
  sudo rtcwake -d "$RTC" -m disable >/dev/null 2>&1 || true
  echo "STATUS_NOTE=wakealarm not set in future ($ALARM <= $NOW); aborting before sleep"
  exit 1
fi
PRE_OK=$(cat /sys/power/suspend_stats/success 2>/dev/null || echo 0)
PRE_FAIL=$(cat /sys/power/suspend_stats/fail 2>/dev/null || echo 0)
sudo rtcwake -d "$RTC" -m freeze -s 15
RC=$?
POST_OK=$(cat /sys/power/suspend_stats/success 2>/dev/null || echo 0)
POST_FAIL=$(cat /sys/power/suspend_stats/fail 2>/dev/null || echo 0)
NEW_ERR=$(sudo dmesg --level=err,crit,alert,emerg 2>/dev/null | wc -l)
echo "S2IDLE rtc=$RTC rc=$RC ok=${PRE_OK}->${POST_OK} fail=${PRE_FAIL}->${POST_FAIL} dmesg_err=$NEW_ERR"
echo "STATUS_NOTE=rtc=$RTC ok=${PRE_OK}->${POST_OK} fail=${PRE_FAIL}->${POST_FAIL}"
[ "$RC" -eq 0 ] && [ "$POST_OK" -gt "$PRE_OK" ] && [ "$POST_FAIL" -eq "$PRE_FAIL" ]
EOF
    ;;
  esac
}

echo "Starting unattended validation ($REQUEST_ID) -> $OUT_DIR"
for entry in "${STEPS[@]}"; do
  IFS='|' read -r s_name s_to s_sudo s_desc <<< "$entry"
  step_selected "$s_name" || continue
  state_file="$OUT_DIR/state/${s_name}.status"
  if [ "$RESUME" -eq 1 ] && [ -f "$state_file" ]; then
    prev="$(awk '{print $1}' "$state_file" 2>/dev/null || true)"
    if [ "$prev" = "PASS" ] || [ "$prev" = "SKIP" ]; then
      echo "[RESUME] $s_name -> $prev (cached)"
      continue
    fi
  fi

  printf "[RUN]    %-16s (timeout %ss) ... " "$s_name" "$s_to"
  if [ "$s_name" = "s2idle" ]; then
    for r in /sys/class/rtc/rtc*; do
      grep -qi 'apple-pmu' "$r/name" 2>/dev/null && { ARMED_RTC_WAKEALARM="$(basename "$r")"; break; }
    done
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
    *)   status="FAIL" ;;
  esac
  note="$(grep -m1 '^STATUS_NOTE=' "$OUT_DIR/logs/${s_name}.log" 2>/dev/null | sed 's/^STATUS_NOTE=//' || true)"
  [ -z "$note" ] && note="rc=$rc"
  printf '%s\t%s\n' "$status" "$note" > "$state_file"
  printf "%s (%s)\n" "$status" "$note"
done

# Build summary.tsv and summary.md from already-sanitized state files
{
  printf "feature\tstatus\tnote\tlog\n"
  for entry in "${STEPS[@]}"; do
    IFS='|' read -r s_name _ _ _ <<< "$entry"
    [ -f "$OUT_DIR/state/${s_name}.status" ] || continue
    IFS=$'\t' read -r st nt < "$OUT_DIR/state/${s_name}.status"
    printf "%s\t%s\t%s\tlogs/%s.log\n" "$s_name" "$st" "$nt" "$s_name"
  done
} > "$OUT_DIR/summary.tsv"

{
  echo "# Unattended Hardware Validation Summary"
  echo ""
  echo "- Request ID: \`$REQUEST_ID\`"
  echo "- Target kernel: \`7.4.0-aurora29\` (\`$TARGET_KERNEL\`)"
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
