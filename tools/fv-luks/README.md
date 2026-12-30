# FileVault-in-LUKS Multi-Mac Non-Destructive Validation Package

One self-contained, non-destructive validation package for verifying the full 3-layer **FileVault-in-LUKS** stack (SEP ANS `dm-inlinecrypt` hardware inline encryption + Native SEP Verified-Boot LUKS2 autounlock + initramfs/Plymouth integration) across Apple Silicon Macs (**M1 Pro, M2 mini, M3 Air, M4 Air, M4 Pro, M5 Pro**, macOS firmware `27.2`, and lab hardware).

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

- `fv-luks-validate.sh` — main non-destructive validation harness (`--dry-run` supported on every phase)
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
3. **Never touch real OS, APFS, EFI, or whole-disk devices:**
   - **Software LUKS2 + SEP Verified-Boot mode (`--mode sw-loop`):** 100% file-backed loopback test. Touches ZERO NVMe partitions.
   - **Hardware FileVault SEP ANS mode (`--mode ans-partition`):** Requires a dedicated, unmounted, non-Apple Linux scratch GPT partition on `/dev/nvme0n1` (recommended `16–32 GiB`, GUID `0fc63daf-8483-4772-8e79-3d69d8477de4`), because Linux `loop.c` has no `blk-crypto` support and `aurora-sep-luks format` refuses Apple partitions (`*-11aa-aa11-00306543ecac`) and APFS (`NXSB`) containers.
   - `fv-luks-validate.sh` enforces a 9-point safety gate (`assert_safe_scratch_device`) and requires `--i-understand-scratch-target` before any write. It hard-refuses whole disks, mounted devices, active swap, dm/LVM holders, `/`, `/boot`, `/boot/efi`, `/home`, `/var`, Apple GUIDs, EFI System Partitions, Apple/EFI labels, APFS `NXSB` / HFS+ magic, and partitions outside `[2 GiB, 128 GiB]`.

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

Always run `--dry-run` first if you want to preview every command:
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
- `nvme_hw_wrapped_keys: "1"` (for ANS mode)
- `nodes.apple_sep_ans: "present"` and `nodes.sep_attest: "present"`
- `tools.fio_ioengine: "libaio"` (detected via `grep -qw libaio`)
- Active `macsmc-hwmon` wattage channel detected (`System Total` on laptops/minis, `DC In` on Studio)

### Step 1 — Setup Non-Destructive Test Volume
Pick ONE mode:
- **Full Hardware ANS + Verified-Boot (recommended on a scratch NVMe partition `/dev/nvme0n1pX`):**
  ```bash
  sudo ./fv-luks-validate.sh --phase setup \
    --mode ans-partition \
    --device /dev/nvme0n1pX \
    --i-understand-scratch-target \
    --report-dir ./report
  ```
- **Pure Loopback SW LUKS2 + Verified-Boot (zero NVMe partitions touched):**
  ```bash
  sudo ./fv-luks-validate.sh --phase setup \
    --mode sw-loop \
    --report-dir ./report
  ```

### Step 2 — Checklist (a): Auto-Unlock Across Reboot, Cold Start & Deep Sleep
1. **Warm Reboot:** `sudo reboot`, then after boot run:
   ```bash
   sudo ./fv-luks-validate.sh --phase verify-boot \
     --boot-kind reboot \
     --report-dir ./report
   ```
2. **Cold Start:** `sudo poweroff`, wait 10s, power on, then run:
   ```bash
   sudo ./fv-luks-validate.sh --phase verify-boot \
     --boot-kind cold-boot \
     --report-dir ./report
   ```
3. **Deep Sleep / S2Idle Survival (3 cycles by default, verifies ANS keyslot survives suspend/resume with `drop_caches` + post-sleep write + `btrfs scrub` + SHA-256 + 0 xART writes):**
   ```bash
   sudo ./fv-luks-validate.sh --phase sleep \
     --sleep-cycles 3 --sleep-seconds 15 \
     --report-dir ./report
   ```
   *(Pass `--manual-wake` if `rtcwake` is unsupported on a given Mac model.)*

### Step 3 — Checklist (b): Strict Fail-Closed Tamper Refusal + Passphrase/Recovery Fallback
1. **Local negative-policy + PIN + recovery-key check (non-destructive, runs on any boot):**
   ```bash
   sudo ./fv-luks-validate.sh --phase tamper --report-dir ./report
   ```
   *(Add `--test-latch` ONLY on a throwaway boot before rebooting to also exercise the one-way `lock-unseal` latch.)*
2. **Real modified kernel/cmdline boot check (direct-Linux measured boots):**
   Boot once with a modified kernel/cmdline (or modified Stage 2 payload), then verify `--no-fallback` fails closed with exact exit code `4` while passphrase & offline recovery key recover the volume 100% bit-exact:
   ```bash
   sudo ./fv-luks-validate.sh --phase tamper \
     --expect-tampered-boot \
     --report-dir ./report
   ```

### Step 4 — Checklist (c): Package-Manager Kernel Update Survival
Verifies non-destructive temporary initrd build (`dracut` on Fedora / `mkinitcpio` on Arch), checks bundled `aurora-sep-luks` + `64-aurora-sep-store.rules` + `blacklist apple_sep` + `apple_sep` modules, verifies `aurora-sep-userspace` coexistence, and runs live `reseal` + `--prune-stale`:
```bash
sudo ./fv-luks-validate.sh --phase pkg-update --report-dir ./report
```
After an actual distro kernel upgrade (`dnf upgrade kernel` / `pacman -Syu`), reboot and confirm:
```bash
sudo ./fv-luks-validate.sh --phase verify-boot \
  --boot-kind post-pkg-update \
  --report-dir ./report
```

### Step 5 — Checklist (d): Matched Throughput & System Power (W) vs SW LUKS2 (`aes-xts-plain64`)
Runs identical `fio` workloads (`seq_write_1m`, `seq_read_1m`, `rand_write_4k`, `rand_read_4k`) on the **EXACT same Mac, scratch NVMe partition, and Btrfs (`16K/16K/xxhash`, `compress=none`)** across **Raw NVMe**, **FileVault SEP ANS (`dm-inlinecrypt`)**, and **SW LUKS2 (`aes-xts-plain64`, 512-bit, 4K sectors)**, sampling `macsmc-hwmon` system wattage at 4 Hz + CPU% concurrently:
```bash
# Standard 3-arm run (add --abba on fanless M3/M4 Air to cancel thermal drift):
sudo ./fv-luks-validate.sh --phase bench \
  --device /dev/nvme0n1pX \
  --i-understand-scratch-target \
  --abba \
  --report-dir ./report
```

### Step 6 — Generate Final JSON & Markdown Report + Cleanup
```bash
./fv-luks-validate.sh --phase report --report-dir ./report
# Review ./report/report-<hostname>.md and ./report/report-<hostname>.json

# When finished testing on this Mac:
sudo ./fv-luks-validate.sh --phase cleanup --report-dir ./report
```

## Notes on Measured-Boot Coverage (Direct Linux vs U-Boot Handoff)

- Check `policy_status_raw` in `preflight.json`:
  - **Direct Linux / UKI boot:** Stage 2 measures the Linux kernel/initramfs/cmdline/UKI directly (`esp-kernel` / `vmlinuz` / `uki`), so modifying Linux cmdline or kernel triggers an immediate exit-`4` mismatch and `--predict-kernel`/`--predict-initramfs` pre-seals updates cleanly.
  - **U-Boot handoff boot:** Stage 2 locks `AURMBL01` at U-Boot (the `kernel` event measures U-Boot). `aurora-sep-luks` warns explicitly and refuses ambiguous Linux kernel predictions; changes to Stage 2 / U-Boot / DTB / LocalPolicy still fail closed with exit `4`.
