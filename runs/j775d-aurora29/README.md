# Mac Studio M5 Ultra (`j775d`) — `7.4.0-aurora29` Board Validation Kit

- **Request ID:** `chat-j775d-board-fill-aurora29-20261231`
- **Target kernel:** `7.4.0-aurora29` (`9a13b0f009c125d7077fddde33f5e1a4610bc32a`, short `9a13b0f009c1`)
- **Signed kernel payload:** `https://github.com/aurora-silicon/linux/releases/download/dist-release-7.4.0-aurora29/kernel-dist-7.4.0-aurora29.tar.xz`
- **Payload SHA-256:** `65a0218f65f312c2196b8e6312c498500097619e88f32485358412efa70d3c3f`
- **Loader:** Aura Stage 2 as installed (record the exact version reported in `identity.log`).

## Time estimates

| Part | File | Time | Notes |
|---|---|---:|---|
| 1. Unattended remote checks (light sleep only) | `run.sh` | ~5–8 min | 28 non-destructive checks, zero playback, zero writes outside output folder |
| 1b. Optional benchmarks (`--with-benchmarks`) | `run.sh --with-benchmarks` | +6–8 min | Geekbench 6 CPU + GPU Vulkan/OpenCL (off by default; requires `geekbench6` installed) |
| 2. Hands-on checks (person + cables/devices) | `HANDS-ON.md` | ~33 min | Start/input (~5 min), monitors (~15 min), ports/cards (~10 min), sound (~3 min); skip what you don't have |

## Usage (`run.sh`)

```sh
# 1. Inspect every step, timeout, and sudo command without executing anything:
bash run.sh --dry-run

# 2. Run all unattended checks (writes only to ./out-j775d-aurora29 by default):
bash run.sh

# 3. Resume an interrupted run (skips steps already marked PASS or SKIP):
bash run.sh --resume

# 4. Run benchmarks too (Geekbench 6 CPU + GPU, off by default):
bash run.sh --with-benchmarks

# 5. Run one or more specific steps, or skip light sleep:
bash run.sh --only jpeg,video,av1
bash run.sh --no-sleep
```

## Safety and privacy guarantees

- **`--dry-run` runs nothing:** prints the full step list, timeouts, and exact `sudo` commands, creates no directories, and exits `0`.
- **Zero audio playback:** never plays sound or unmutes any output; checks mute state read-only.
- **Zero writes outside `--out-dir`:** no writes to NVRAM, efivars, `/boot`, `/etc`, or persistent `/sys` attributes.
- **Automatic restore trap (`EXIT`, `INT`, `TERM`):** restores the original `powerprofilesctl` profile (and cpufreq governor if ever touched), clears any unconsumed RTC wake alarm, kills active child process groups, and removes `$OUT_DIR/tmp`.
- **Light sleep (`s2idle`) runs last and verifies wake alarm first:** locates `apple-pmu-rtc` dynamically, programs a dry-run wake alarm (`rtcwake -m no`), confirms `/sys/class/rtc/<rtc>/wakealarm` holds a future timestamp, and only then runs one `rtcwake -m freeze -s 15`. Never attempts deep sleep (`mem`).
- **Per-step timeout kills entire process groups:** every step runs in its own session (`setsid`) and terminates/kills the whole process group on timeout; one failed or timed-out step never stops the rest.
- **Pre-write output sanitization:** every line of stdout/stderr is scrubbed in memory before writing to disk, removing serial numbers, MAC addresses, Wi-Fi SSIDs, private IPs, IPv6 addresses, UUIDs, hostnames, usernames, local home paths, and per-unit voltage/leakage values.
- **Zero downloads:** `run.sh` downloads nothing from the network; synthetic media inputs are generated locally inside `$OUT_DIR/tmp`.

## Exact `sudo` commands used by `run.sh`

Every `sudo` call is non-destructive and explicitly named below (and printed by `--dry-run`):

| Step | Exact `sudo` command | Purpose |
|---|---|---|
| `identity` | `sudo dmesg --level=err,crit,alert,emerg` | Count kernel errors |
| `perf-pmu` | `sudo perf stat -e cycles,instructions -- sleep 0.2` | Read hardware PMU counters |
| `sep` | `sudo dmesg`, `sudo aurora-sep status` | Read-only SEP probe & status (no enrolment, no writes) |
| `nvram` | `sudo aurora-bless --list` | Read-only boot target listing (no `--next`, no NVRAM writes) |
| `crypto-aes` | `sudo dmesg` | Read-only `apple-aes` / `apple-sio-aes` driver probe check |
| `gpu` | `sudo dmesg` | Read-only check for 0 GPU/MMU faults |
| `ane` | `sudo dmesg` | Read-only ANE firmware/ABI probe check |
| `s2idle` | `sudo rtcwake -d <rtc> -m no -s 20`, `sudo rtcwake -d <rtc> -m freeze -s 15`, `sudo rtcwake -d <rtc> -m disable` (on abort/trap), `sudo dmesg` | Verify wake alarm before sleeping, run one 15 s light sleep, clear alarm on abort, check 0 post-wake faults |

## Output

All results land inside `--out-dir` (default `./out-j775d-aurora29`):
- `summary.md` and `summary.tsv`: one-table status (`PASS`, `PARTIAL`, `SKIP`, `FAIL`, `TIMEOUT`) per hardware-validation feature ID.
- `logs/<step>.log`: sanitized per-step log (scrubbed before writing).
- `state/<step>.status`: resume markers for `--resume`.
