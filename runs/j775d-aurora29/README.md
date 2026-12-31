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
| 1b. Optional benchmarks (`--with-benchmarks`) | `run.sh --with-benchmarks` | +6–8 min | Geekbench 6 CPU + GPU Vulkan/OpenCL (off by default; requires `geekbench6` installed; **note: Geekbench uploads results to the public `browser.geekbench.com` website**) |
| 2. Hands-on checks (person + cables/devices) | `HANDS-ON.md` | ~33 min | Start/input (~5 min), monitors (~15 min), ports/cards (~10 min), sound (~3 min); skip what you don't have |

## Usage (`run.sh`)

```sh
# 1. Inspect every step, timeout, and sudo command without executing anything:
bash run.sh --dry-run

# 2. Run all unattended checks on 7.4.0-aurora29 (writes only to ./out-j775d-aurora29 by default):
bash run.sh

# 3. Resume an interrupted run on the SAME kernel (skips steps already marked PASS or SKIP):
bash run.sh --resume

# 4. Run benchmarks too (Geekbench 6 CPU + GPU; off by default; uploads results to public browser.geekbench.com):
bash run.sh --with-benchmarks

# 5. Run one or more specific steps, skip light sleep, or test on another kernel:
bash run.sh --only jpeg,video,av1
bash run.sh --no-sleep
bash run.sh --allow-other-kernel
```

## Safety and privacy guarantees

- **`--dry-run` runs nothing:** prints the full step list, timeouts, and exact `sudo` commands, creates no directories, and exits `0`.
- **Kernel guard:** refuses to run if `uname -r` is not `7.4.0-aurora29` unless `--allow-other-kernel` is passed. Records the actual running `uname -r` in `summary.md`, and `--resume` refuses to reuse cached results from a different kernel.
- **Zero audio playback:** never plays sound or unmutes any output; checks mute state read-only.
- **Safe temporary files inside `--out-dir`:** creates a private `mktemp -d "$OUT_DIR/.hwv-tmp.XXXXXX"` directory and removes only that directory on exit (never touches or deletes any pre-existing `$OUT_DIR/tmp` folder). Zero writes to NVRAM, efivars, `/boot`, `/etc`, or persistent `/sys` attributes.
- **Preflight `sudo` check & root-safe timeouts:** validates `sudo -v` once in the controlling terminal before starting; every `sudo` invocation inside steps runs as `sudo -n timeout --kill-after=5 <sec> ...` and fails closed if `sudo` is refused (never reports "0 faults / PASS" when a log could not be read).
- **Signal-safe cleanup trap (`EXIT`, `INT`, `TERM`):** terminates and waits for the active step's entire process group FIRST, then restores the original `powerprofilesctl` profile (and cpufreq governor if ever touched), clears any unconsumed RTC wake alarm, and removes only its own `mktemp -d` temp directory.
- **Light sleep (`s2idle`) runs last and verifies wake alarm first:** locates `apple-pmu-rtc` dynamically, programs a dry-run wake alarm (`rtcwake -m no`), confirms `/sys/class/rtc/<rtc>/wakealarm` holds a future timestamp, and only then runs one `rtcwake -m freeze -s 15`. Never attempts deep sleep (`mem`).
- **Honest codec/ANE verdicts:** `video`, `av1`, `video-enc`, `jpeg`, `prores`, `scaler`, and `ane` only report `PASS` when a real hardware job executes and its output is verified (never letting software decode silently substitute); device-node presence alone reports `PARTIAL` (`node_only`).
- **Direct NVMe readback:** `nvme` reads its 8 MiB verification file back with `iflag=direct` to bypass the page cache.
- **Pre-write output sanitization:** every line of stdout/stderr is scrubbed in memory before writing to disk, removing serial numbers, MAC addresses, Wi-Fi SSIDs, private IPs, IPv6 addresses (preserving `HH:MM:SS` timestamps), UUIDs, hostnames, usernames, local home paths, and per-unit voltage/leakage values.
- **Zero downloads:** `run.sh` downloads nothing from the network; synthetic media inputs are generated locally inside the private temp directory.

## Exact `sudo` commands used by `run.sh`

Every `sudo` call is non-destructive, wrapped with `sudo -n timeout --kill-after=5 <sec>`, and explicitly named below (and printed by `--dry-run`):

| Step | Exact `sudo` command | Purpose |
|---|---|---|
| preflight | `sudo -v` | Authenticate once in the controlling terminal before starting steps |
| `identity` | `sudo -n timeout --kill-after=5 15 dmesg --level=err,crit,alert,emerg` | Count kernel errors (fails if unreadable) |
| `perf-pmu` | `sudo -n timeout --kill-after=5 15 perf stat -e cycles,instructions -- sleep 0.2` | Read hardware PMU counters |
| `power-profiles` | `sudo -n timeout --kill-after=5 10 powerprofilesctl set <profile>` (only if polkit denies non-root over SSH; restored in trap) | Cycle `power-saver`/`balanced`/`performance` and restore original profile |
| `sep` | `sudo -n timeout --kill-after=5 15 dmesg`, `sudo -n timeout --kill-after=5 15 aurora-sep status` | Read-only SEP probe & status (no enrolment, no writes) |
| `nvram` | `sudo -n timeout --kill-after=5 10 aurora-bless --list-volumes` | Read-only boot target listing (no `--next`, no NVRAM writes) |
| `crypto-aes` | `sudo -n timeout --kill-after=5 15 dmesg` | Read-only `apple-aes` / `apple-sio-aes` driver probe check |
| `gpu`, `gpu-rt-mesh`, `gpu-neural` | `sudo -n timeout --kill-after=5 15 dmesg`, `sudo -n timeout --kill-after=5 30 vulkaninfo` (only if `/dev/dri/renderD*` is not readable over SSH), `sudo -n timeout --kill-after=5 45 gpubench-vk` / `gpubench-rt-vk` (if installed & render node unreadable) | Query Borealis/Apple Vulkan device (never `llvmpipe`) and verify 0 GPU/MMU faults |
| `ane` | `sudo -n timeout --kill-after=5 15 dmesg` | Read-only ANE firmware/ABI probe check |
| `video`, `av1`, `video-enc`, `jpeg`, `prores`, `scaler` | `sudo -n timeout --kill-after=5 30 v4l2-ctl` / `ffmpeg` / `gst-launch-1.0` (only if `/dev/video*` is not readable over SSH) | Query V4L2 media nodes and run local synthetic hardware codec jobs in `$RUN_TMP` |
| `s2idle` | `sudo -n timeout --kill-after=5 15 rtcwake -d <rtc> -m no -s 20`, `sudo -n timeout --kill-after=5 45 rtcwake -d <rtc> -m freeze -s 15`, `sudo -n timeout --kill-after=5 10 rtcwake -d <rtc> -m disable` (on abort/trap), `sudo -n timeout --kill-after=5 15 dmesg` | Verify wake alarm before sleeping, run one 15 s light sleep, clear alarm on abort, check 0 post-wake faults |

## Output

All results land inside `--out-dir` (default `./out-j775d-aurora29`):
- `summary.md` and `summary.tsv`: one-table status (`PASS`, `PARTIAL`, `SKIP`, `FAIL`, `TIMEOUT`) per hardware-validation feature ID, including both target and actual running kernel.
- `logs/<step>.log`: sanitized per-step log (scrubbed before writing).
- `state/<step>.status` and `state/.kernel`: kernel-checked resume markers for `--resume`.
