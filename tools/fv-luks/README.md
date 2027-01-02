# FileVault-in-LUKS multi-Mac validation kit

This kit verifies the full 3-layer **FileVault-in-LUKS** stack (SEP ANS `dm-inlinecrypt` hardware inline encryption + Native SEP Verified-Boot LUKS2 autounlock + initramfs/Plymouth integration) across Apple Silicon Macs (**M1 Pro, M2 mini, M3 Air, M4 Air, M4 Pro, M5 Pro**, macOS firmware `27.2`, and lab hardware).

## Exact Stack Manifest

All three kernel layers are linearly rebased onto `aurora-silicon/linux` `main` (`bd5ff058ba8f575f39dac4ae0f5fa506d6bc49a0`):

| Layer | Repo / PR | Branch | Exact Tip SHA | Scope |
| --- | --- | --- | --- | --- |
| Kernel L1 | `aurora-silicon/linux#7934` (Draft) | `feat/luks-sep-ans` | `630217723dd742d7b6df36f4eae21bdaa6a5c78c` | SEP ANS `dm-inlinecrypt` volume keys, `aurora-sep-luks`, crash-safe SW<->ANS migration & completed-stage guard |
| Kernel L2 | `aurora-silicon/linux#8439` (Open) | `feat/sep-verified-boot-unlock` | `0eb8d2bfcdb8aac4b7fa19062ef8ed8746b628eb` | Native `/dev/sep-attest` verified-boot policy sealing, PIN v2 binding, one-way `lock-unseal` latch |
| Kernel L3 | `aurora-silicon/linux#8555` (Draft) | `feat/sep-luks-initrd-ans-config` | `22674fce9d681fd776a24139d66a263bc2c31692` | `APPLE_SEP_ANS_VOLUME=m`, initrd `keystore_only=1` SEP loading, dracut + mkinitcpio Plymouth unlock, multi-token PIN fix |
| Userspace | `aurora-silicon/aurora-sep-userspace` | `main` (`19584090c46e`) + `#51` (`70ca31c36c79`) + `#52` (`04c0f5aaa8cb`) | Optional companion | Coexists cleanly: both `#51` and `linux#8555` use the same `64-aurora-sep-store.rules` (`/dev/disk/by-id/aurora-sep-store`) + `udevadm wait` + `apple_sep keystore_only=1` so Touch ID / `fprintd` on real root remain untouched |

> **What to build on each Mac:** Checkout Layer 3 tip (`feat/sep-luks-initrd-ans-config`, `22674fce9d681fd776a24139d66a263bc2c31692`), which includes all three kernel layers cleanly atop `main`.

## Package Contents

- `fv-luks-validate.sh` — validation harness (`--dry-run` supported on every phase)
- `fv_luks_report.py` — `macsmc-hwmon` wattage sampler (laptop `System Total` / `PSTR` + desktop `DC In` / `PD0R` + `power_supply` fallback), `/proc/stat` CPU breakdown, `fio` JSON parser, xART diff auditor, and JSON/Markdown report generator
- `apfs-xart-inspect.py` — read-only, metadata-only iBoot APFS xART inspector (0 writes, never dumps gigalocker contents)
- `STACK_MANIFEST.json` — machine-readable exact SHA manifest embedded in every generated report
- `test_validation_kit.py` — offline host unit & safety-gate test suite (`python3 -m unittest discover -s . -p 'test_*.py' -v`)

## Mandatory Pre-Flight Safety Rules (Read First!)

1. **NEVER test on a Mac with macOS FileVault enabled:** Confirm `fdesetup status` reports `FileVault is Off.` in macOS before creating any SEP volume key on that Mac.
2. **Take a verified raw backup of `iBootSystemContainer` before your first ANS key creation:**
   ```bash
   sudo ./fv-luks-validate.sh --phase preflight \
     --confirm-macos-fv-off \
     --take-xart-backup /var/backups/aurora-xart \
     --report-dir ./report
   ```
   This takes a `dd` + `cmp`-verified raw backup of `iBootSystemContainer` and captures a baseline `apfs-xart-inspect.py` metadata snapshot. Every subsequent phase (`verify-boot`, `sleep`, `bench`) diffs the before/after snapshots and fails if ANY unexpected xART mutation occurs.

   > **Recovery note:** The `--take-xart-backup` raw `dd` snapshot is for baseline diffing and forensics only — it has **not** been proven as a SEP anti-replay rollback to recover macOS FileVault or Touch ID.
   > If `iBootSystemContainer` / xART ever desyncs or corrupts, a **USB-C DFU restore from a second Mac** is the real recovery path (which is why `FileVault is Off`, `xart_guard=1`, and `keystore_only=1` in initrd are mandatory).
3. **Check the active guard and the slot table.** Before setup, verification, sleep, tamper, package testing and benchmarking, the harness requires `--confirm-macos-fv-off`, effective `xart_guard=1`, `xart_guard_list=loaded` and `xart_guard_refusals=0` under `/sys/bus/platform/devices/*.sep/diag/`. It requires at least 16 free slots from the inspector's 170-slot gigalocker table. Missing, malformed, ambiguous and CRC-invalid records stop the run. A matching raw SHA-256 and a complete table are required for any zero-mutation result.
4. **Keep the state private.** Setup creates a new directory with mode `0700` and a `.fv-luks-state-marker`. Use an absolute, canonical `--state-dir` under an existing trusted parent. The default is `/var/lib/aurora-fv-luks-validate`. Keep the same state directory across reboots. Use separate state and report directories for separate tests. Never publish state, passphrases, recovery keys, raw images or machine-specific logs.
5. **Start with Stage 1.** Only Stage 2 writes a physical scratch partition. Never supply a production volume, an OS partition or a disk containing data you need. ANS key creation consumes permanent SEP storage even if a later step fails.

## Building & Installing the Stack on a Test Mac

```bash
# 1. Build kernel from Layer 3 tip (22674fce9d681fd776a24139d66a263bc2c31692)
git fetch origin feat/sep-luks-initrd-ans-config
git checkout 22674fce9d681fd776a24139d66a263bc2c31692
# Ensure CONFIG_APPLE_SEP=m, CONFIG_APPLE_SEP_FV_INTERFACE=y,
# CONFIG_APPLE_SEP_ANS_VOLUME=m, CONFIG_DM_INLINECRYPT=m, CONFIG_BLK_DEV_DM=m
# (already enabled in arch/arm64/configs/asahi.config, aurora_defconfig, aurora_dist_defconfig)

# 2. Build & install aurora-sep-luks + dracut/mkinitcpio initrd hooks
make -C tools/aurora-sep/luks CFLAGS='-O2 -Werror' aurora-sep-luks
sudo make -C tools/aurora-sep/luks install install-initrd

# 3. Runtime prerequisites for validation harness
# Fedora: sudo dnf install -y cryptsetup fio btrfs-progs python3 util-linux
# Arch:   sudo pacman -S --needed cryptsetup fio btrfs-progs python util-linux
```

*(Note: After booting the test kernel, do NOT overwrite your working production initramfs until you are ready — `--phase pkg-update` builds a temporary test initrd under `/tmp` and verifies every bundled file/module non-destructively!)*

## Step-by-Step Validation Procedure (All 4 Checklist Criteria)

Preview a phase with `--dry-run`. This creates no directories, reports, images, backups or snapshots. It can check an explicitly supplied Stage 2 setup partition, but a preview does not establish hardware readiness.

```bash
./fv-luks-validate.sh --phase preflight --dry-run --report-dir ./report
```

### Step 0 — Pre-flight & xART Baseline
```bash
sudo ./fv-luks-validate.sh --phase preflight \
  --confirm-macos-fv-off \
  --take-xart-backup /var/backups/aurora-xart \
  --report-dir ./report
```
Verify in `./report/preflight.json`:
- `apple_sep_has_keystore_only: true`
- `nvme_hw_wrapped_keys: "supported"` (ANS, from `/sys/block/nvme0n1/queue/crypto/hw_wrapped_keys`)
- `host.firmware_version` and `host.system_firmware_version` from `chosen/asahi,os-fw-version` and `chosen/asahi,system-fw-version`
- `nodes.apple_sep_ans: "present"` and `nodes.sep_attest: "present"`
- `tools.fio_ioengine: "libaio"` (detected via `grep -qw libaio`)
- Active `macsmc-hwmon` wattage channel detected (`System Total` on laptops/minis, `DC In` on Studio)

### Step 1 — Set up one volume

#### Stage 1 — File-backed software LUKS2

No partitioning or ANS key creation is needed. Confirm the existing `/var/lib/aurora-sep-keybag.bin` and either `/var/lib/aurora-sep-refkey.bin` or `/var/lib/aurora-sep-refkey-v2.bin` are readable, nonempty regular files. Missing material could cause the driver to provision a new reference key. The harness refuses to proceed without it. Local tamper and reseal tests have the same requirement.

```bash
sudo ./fv-luks-validate.sh --phase setup --mode sw-loop \
  --confirm-macos-fv-off --report-dir ./report
```

Setup exclusively creates a sparse 4096 MiB image in the state directory, formats software LUKS2, enrolls using existing SEP material and writes a Btrfs validation payload. It refuses `--device`. An optional `--loop-file` must name a new absolute path outside the state directory. Allow enough free space for the workload. The loop is detached on exit. Stage 1 requires **zero xART mutations** across the entire phase. A failed or incomplete audit stops setup.

#### Stage 2 — Hardware ANS partition

Only use this stage after reviewing the verified backup. The initial format requires a dedicated blank GPT partition with the exact, case-sensitive `PARTLABEL=fv-luks-scratch` and Linux filesystem GUID `0fc63daf-8483-4772-8e79-3d69d8477de4`. The default size range is 2–128 GiB. `--max-scratch-gib` accepts decimal integers from 1 through 4096, and the minimum stays at 2 GiB. The kit refuses mounted devices, swap, holders, unreadable probes, APFS or HFS+ magic, and **any** existing signature, including a closed LUKS volume. It never partitions the disk.

```bash
sudo ./fv-luks-validate.sh --phase setup --mode ans-partition \
  --device /dev/nvme0n1pX --i-understand-scratch-target \
  --confirm-macos-fv-off --confirm-create-ans-key --report-dir ./report
```

`--mode both` uses the same Stage 2 setup and safety gates. Only setup can create a permanent ANS key. No initial format passes `--wipe`. Reuse requires the saved target, a matching LUKS2 UUID and the same label. The Linux LUKS GUID `ca7d7ccb-63ed-4c53-861c-1742536059cc` is accepted only for this verified reuse.

**Stop and inspect a nonzero result. Never retry format to clear it.** Actual key creation can change xART. The whole-phase audit (`xart-diff-setup.json`) fails on any such change, even when key creation was authorized. `xart-diff-enrollment.json` independently checks everything after creation. If only the creation window changed, the kit keeps the prepared volume identity and records the failed audit. Inspect the snapshots and guard state before any further operation.

### Step 2 — Checklist (a): Auto-Unlock Across Reboot, Cold Start & Deep Sleep
1. **Warm Reboot:** `sudo reboot`, then after boot run:
   ```bash
   sudo ./fv-luks-validate.sh --phase verify-boot --confirm-macos-fv-off \
     --boot-kind reboot \
     --report-dir ./report
   ```
2. **Cold Start:** `sudo poweroff`, wait 10s, power on, then run:
   ```bash
   sudo ./fv-luks-validate.sh --phase verify-boot --confirm-macos-fv-off \
     --boot-kind cold-boot \
     --report-dir ./report
   ```
3. **Deep Sleep / S2Idle Survival (3 cycles by default, verifies ANS keyslot survives suspend/resume with `drop_caches` + post-sleep write + `btrfs scrub` + SHA-256 + 0 xART writes):**
   ```bash
   sudo ./fv-luks-validate.sh --phase sleep --confirm-macos-fv-off \
     --sleep-cycles 3 --sleep-seconds 15 \
     --report-dir ./report
   ```
   For Stage 2 sleep, also pass `--i-understand-scratch-target` because the test writes a temporary file. Automatic wake requires an `apple-pmu` RTC discovered in `/sys/class/rtc/rtc*/name`. If none is available, arrange operator wake and specify `--manual-wake`. Boot verification uses a read-only mount and a read-only Btrfs scrub.

### Step 3 — Checklist (b): Strict Fail-Closed Tamper Refusal + Passphrase/Recovery Fallback
1. **Local negative-policy + PIN + recovery-key check (non-destructive, runs on any boot):**
   ```bash
   sudo ./fv-luks-validate.sh --phase tamper --confirm-macos-fv-off --report-dir ./report
   ```
   *(Add `--test-latch` ONLY on a throwaway boot before rebooting to also exercise the one-way `lock-unseal` latch.)*
2. **Real modified kernel/cmdline boot check (direct-Linux measured boots):**
   Boot once with a modified kernel/cmdline (or modified Stage 2 payload), then verify `--no-fallback` fails closed with exact exit code `4` while passphrase & offline recovery key recover the volume 100% bit-exact:
   ```bash
   sudo ./fv-luks-validate.sh --phase tamper --confirm-macos-fv-off \
     --expect-tampered-boot \
     --report-dir ./report
   ```

### Step 4 — Checklist (c): Package-Manager Kernel Update Survival
Verifies non-destructive temporary initrd build (`dracut` on Fedora / `mkinitcpio` on Arch), checks bundled `aurora-sep-luks` + `64-aurora-sep-store.rules` + `blacklist apple_sep` + `apple_sep` modules, verifies `aurora-sep-userspace` coexistence, and runs live `reseal` + `--prune-stale`:
```bash
sudo ./fv-luks-validate.sh --phase pkg-update --confirm-macos-fv-off --report-dir ./report
```
If neither generator is available, the report marks the rebuild `SKIPPED` and the phase fails. After an actual distro kernel upgrade (`dnf upgrade kernel` / `pacman -Syu`), reboot and confirm:
```bash
sudo ./fv-luks-validate.sh --phase verify-boot --confirm-macos-fv-off \
  --boot-kind post-pkg-update \
  --report-dir ./report
```

### Step 5 — Throughput and system power

Each pass runs the same sequential 1 MiB and random 4 KiB read and write workloads with concurrent power and CPU sampling. The test uses a fresh fio directory and preserves the setup payload. **Bench never creates an ANS key, discards a partition or reformats the setup filesystem.** The file-backed raw and software arms include loop and backing-filesystem overhead. They cannot establish a same-partition raw NVMe comparison.

```bash
# Stage 1, raw and software loops in raw,sw,sw,raw order
sudo ./fv-luks-validate.sh --phase bench --mode sw-loop \
  --confirm-macos-fv-off --abba --report-dir ./report

# Stage 2 only, raw,ans,sw,sw,ans,raw using the recorded ANS volume
sudo ./fv-luks-validate.sh --phase bench --mode ans-partition \
  --device /dev/nvme0n1pX --i-understand-scratch-target \
  --confirm-macos-fv-off --abba --report-dir ./report
```

Without `--abba` the harness runs each arm once. Stage 1 reopens its software image. Stage 2 reopens the existing ANS mapper and uses temporary images for both comparison arms. Every benchmark requires a complete, unchanged xART diff.

### Step 6 — Generate reports and clean up

```bash
sudo ./fv-luks-validate.sh --phase report --report-dir ./report
# Review report-<hostname>.md and report-<hostname>.json in the report directory.
sudo ./fv-luks-validate.sh --phase cleanup --report-dir ./report
```

Cleanup deletes only recognized kit files, including the stored test credentials and default loop image, in a marked private state directory. It refuses unknown contents and an attached default loop image. It leaves external loop images, reports, backups, the ANS partition and permanent SEP keys in place. Preserve recovery material privately if you still need the volume.

## Notes on Measured-Boot Coverage (Direct Linux vs U-Boot Handoff)

- Check `policy_status_raw` in `preflight.json`:
  - **Direct Linux / UKI boot:** Stage 2 measures the Linux kernel/initramfs/cmdline/UKI directly (`esp-kernel` / `vmlinuz` / `uki`), so modifying Linux cmdline or kernel triggers an immediate exit-`4` mismatch and `--predict-kernel`/`--predict-initramfs` pre-seals updates cleanly.
  - **U-Boot handoff boot:** Stage 2 locks `AURMBL01` at U-Boot (the `kernel` event measures U-Boot). `aurora-sep-luks` warns explicitly and refuses ambiguous Linux kernel predictions; changes to Stage 2 / U-Boot / DTB / LocalPolicy still fail closed with exit `4`.
