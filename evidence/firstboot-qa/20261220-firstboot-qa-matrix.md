# Automated First-Boot QA Sweep (2026-12-20)

- **Tooling:** [`tools/aurora-firstboot-qa`](https://github.com/aurora-silicon/aurora-platform/pull/131) (`aurora-silicon/aurora-platform#131`) and CI trigger [`aurora-silicon/aurora-distributions#122`](https://github.com/aurora-silicon/aurora-distributions/pull/122).
- **Method:** Non-invasive one-shot boots (`grub2-reboot`, saved default untouched and verified restored after every run) against an isolated 4K-sector sparse GPT disk image (`/dev/loop0`, `AURORA_ESP_PROPERTY` pinned to the disposable loop ESP), plus 16K-page `qemu-system-aarch64` VM sweeps (Boot 1, Boot 2 idempotency, `BTRFS_SUPER_FLAG_CHANGING_FSID_V2` power-cut recovery, and mid-`aurora-firstboot` hard power-cut recovery). Read-only `speakerguardd` status inspection only (zero audio played).

## VM Matrix (`qemu-system-aarch64` TCG, 16K pages)

| Profile | Payload Release | Post-#128? | Result | Boot 1 | Boot 2 | Power-cut | Kernel / Notes |
|---|---|---|---|---|---|---|---|
| `debian-kde` | `payload-debian-kde-50585831965` | `#128` injected | **PASS** | PASS (167.3s) | PASS (39.9s) | PASS (2/2) | `7.3.0-10-aurora`, 16K, 33 Plymouth frames, 0 failed units |
| `arch-kde` | `payload-arch-kde-50602697593` | **Unmodified** | **PASS** | PASS (142.3s) | PASS (33.6s) | PASS (2/2) | `7.3.0-1-80-ARCH`, 16K, 9 Plymouth frames, 0 failed units |
| `omarchy-hyprland` | `payload-omarchy-hyprland-50603483386` | **Unmodified** | **PASS** (1/2/3a) | PASS (171.7s) | PASS (31.9s) | PASS (`CHANGING_FSID_V2`, 191.4s) | `7.3.0-1-80-ARCH`, 16K, `oobe_mode=text`, 0 failed units |
| `fedora-kde` | `payload-fedora-kde-50554933888` | `#128` injected | ⚠️ TCG budget | 435s (SELinux Enforcing, 0 failed) | PASS | `CHANGING_FSID_V2` recovered | `7.3.0-75.fc44.aurora.aarch64`, 16K; TCG `dracut` exceeds 360s budget (28–31s on real Macs) |
| `nixos-kde` | `payload-nixos-kde-50570934054` | Pre-#128 (`0.1.13`) | ❌ FAIL | Initrd emergency mode | — | — | `7.3.0-eaa4888ea110`; awaiting post-#128 NixOS payload |

## Real-Mac Bare-Metal Matrix (One-Shot BLS, 16K pages)

| Board | Mac | Profile | Payload Release | Post-#128? | Result | Boot 1 | Boot 2 | Kernel / Notes |
|---|---|---|---|---|---|---|---|---|
| `j316s` | M1 Pro | `debian-minimal` | `payload-debian-minimal-50602329423` | **Unmodified** | ✅ **PASS** | PASS (17.3s) | PASS (10.0s) | `7.3.0-10-aurora`, `oobe_mode=text`, root grew, Plymouth seen, 0 failed units |
| `j413` | M2 Air | `debian-kde` | `payload-debian-kde-50602324403` | **Unmodified** | ✅ **PASS** | PASS (19.8s) | PASS (9.6s) | `7.3.0-10-aurora`, `initrd 3.22s`, Plymouth seen (5), 0 failed units |
| `j413` | M2 Air | `arch-kde` | `payload-arch-kde-50602697593` | **Unmodified** | ❌ FAIL (bug) | 19.2s (DM up) | 9.7s (DM up) | `7.3.0-1-80-ARCH`; caught `aurora-lib-guard.service` SIGTERM at `switch_root` (Boot 1 & 2) |
| `j473` | M2 mini | `debian-kde` | `payload-debian-kde-50602324403` | **Unmodified** | ✅ **PASS** | PASS (24.0s) | PASS (11.4s) | `7.3.0-10-aurora`, `initrd 7.11s`, Plymouth seen (5), 0 failed units |
| `j615` | M3 Air 15 | `arch-kde` | `payload-arch-kde-50648933077` (kernel -83, built with alarm-aurora#869) | none | ✅ **PASS** | PASS (11.7s) | PASS (9.4s) | `aurora-lib-guard` finished on both boots: #869 proven in a shipped payload |
| `j316s` | M1 Pro | `arch-kde` | `payload-arch-kde-50648933077` (kernel -83, #869) | none | ✅ **PASS** | PASS (12.4s) | PASS (9.7s) | 0 failed units |
| `j615` | M3 Air 15 | `arch-gnome` | `payload-arch-gnome-50648942996` (kernel -83, #869) | none | ✅ **PASS** | PASS (15.5s) | PASS (12.5s) | 0 failed units |
| `j615` | M3 Air 15 | `arch-minimal` | `payload-arch-minimal-50648952638` (kernel -83) | none | ✅ **PASS** | PASS (11.0s) | PASS (9.4s) | 0 failed units |
| `j316s` | M1 Pro | `nixos-gnome` | `payload-nixos-gnome-50648578450` | none | ✅ **PASS** | PASS (24.9s) | PASS (23.1s) | first NixOS hardware pass; image IDs kept (no install IDs), graphical + DM, 0 failed units |
| `j615` | M3 Air 15 | `nixos-minimal` | `payload-nixos-minimal-50648572799` | none | ✅ **PASS** | PASS (9.8s) | PASS (9.8s) | text first boot, 0 failed units (an earlier run timed out because the harness waited for an install-ids marker this payload never writes; fixed in aurora-platform#131 e20420f) |
| `j473` | M2 mini | `omarchy-hyprland` | `payload-omarchy-hyprland-50652176328` (re-pinned, carries alarm-aurora#869) | none | ✅ **PASS** | PASS (11.3s) | PASS (8.8s) | lib-guard finished on both boots, 0 failed units |
| `j316s` | M1 Pro | `omarchy-hyprland` | `payload-omarchy-hyprland-50652176328` (re-pinned) | none | ✅ **PASS** | PASS (10.2s) | PASS (9.3s) | 0 failed units |
| `j413` | M2 Air | `arch-kde` | `payload-arch-kde-50648933077` (kernel -83) | none | ✅ **PASS** | PASS (13.3s) | PASS (9.7s) | 0 failed units |
| `j473` | M2 mini | `nixos-gnome` | `payload-nixos-gnome-50648578450` | none | ✅ **PASS** | PASS (23.4s) | PASS (22.1s) | 0 failed units |
| `j316s` | M1 Pro | `fedora-kde` | `payload-fedora-kde-50645910319` | none | ✅ **PASS** | PASS (19.7s) | PASS (15.0s) | `7.3.0-78.fc45`, 0 failed units |
| `j615` | M3 Air 15 | `omarchy-hyprland` | `payload-omarchy-hyprland-50652176328` (re-pinned) | none | ✅ **PASS** | PASS (10.3s) | PASS (9.3s) | 0 failed units |
| `j615` | M3 Air 15 | `fedora-kde` | `payload-fedora-kde-50645910319` | none | ✅ **PASS** | PASS (16.9s) | PASS (14.8s) | `7.3.0-78.fc45`, 0 failed units |
| `j473` | M2 mini | `fedora-kde` | `payload-fedora-kde-50554933888` | `#128` injected | ✅ **PASS** | PASS (31.5s) | PASS (15.1s) | `7.3.0-75.fc44.aurora.aarch64`, SELinux Enforcing, 0 failed units |
| `j473` | M2 mini | `omarchy-hyprland` | `payload-omarchy-hyprland-50603483386` | **Unmodified** | ❌ FAIL (Boot 2 bug) | PASS (16.1s) | 9.6s (`oobe_ready`) | `7.3.0-1-80-ARCH`, `oobe_mode=text`, Boot 1 0 failed; Boot 2 hit `aurora-lib-guard.service` SIGTERM |
| `j473` | M2 mini | `arch-kde` | `payload-arch-kde-50581000134` | `#128` injected | ❌ FAIL (bug) | 20.2s (DM up) | 9.6s (DM up) | `7.3.0-1-80-ARCH`; caught `aurora-lib-guard.service` SIGTERM at `switch_root` (Boot 1 & 2) |
| `j615` | M3 Air 15 | `debian-kde` | `payload-debian-kde-50602324403` | **Unmodified** | ❌ FAIL (Boot 1 bug) | 18.4s (DM up) | PASS (10.5s) | `7.3.0-10-aurora`; Boot 1 caught `aurora-stage2-commit.service` `exit 32` (`umount: /run/.system-efi: target is busy`); Boot 2 0 failed |
| `j616s` | M4 Pro 16 | `fedora-kde` | `payload-fedora-kde-50554933888` | `#128` injected | ✅ **PASS** | PASS (30.0s) | PASS (15.8s) | `7.3.0-75.fc44.aurora.aarch64`, SELinux Enforcing, 0 failed units |
| `j616s` | M4 Pro 16 | `debian-kde` | `payload-debian-kde-50602324403` | **Unmodified** | ❌ FAIL (bug) | FAIL (61.5s) | FAIL (61.3s) | Early reboot before initrd attach (even with stripped `rhgb` cmdline); same payload passes on `j413`/`j473`/`j713` |
| `j616s` | M4 Pro 16 | `arch-kde` | `payload-arch-kde-50602697593` | **Unmodified** | ❌ FAIL (bug) | FAIL (66.2s) | FAIL (60.4s) | Default cmdline early reboot before initrd attach; stripped `rhgb` (no `user4k=on`, no `console=tty0 splash`) booted into initrd attach cleanly |
| `j713` | M4 Air | `debian-kde` | `payload-debian-kde-50602324403` | **Unmodified** | ✅ **PASS** | PASS (24.7s) | PASS (10.2s) | `7.3.0-10-aurora`, `initrd 3.36s`, Plymouth seen (7), 0 failed units |
| `j713` | M4 Air | `nixos-kde` | `payload-nixos-kde-50570934054` | Pre-#128 (`0.1.13`) | ❌ FAIL | Initrd hang (>540s) | — | Pre-#128 NixOS initrd hung/parked; prompted adding initrd watchdog + `emergency.service` auto-reboot to harness |
| `k114s` | M5 Pro | `fedora-kde` | `payload-fedora-kde-50554933888` | `#128` injected | ❌ FAIL (SGV2 bug) | 28.2s (DM up) | 14.8s (DM up) | `7.3.0-75.fc44.aurora.aarch64`, SELinux Enforcing; `speakerguardd-v2-provision.service` exited `2/INVALIDARGUMENT` before OOBE user creation |
| `k114s` | M5 Pro | `debian-kde` | `payload-debian-kde-50585831965` | `#128` injected | ❌ FAIL (SGV2 bug) | 19.2s (DM up) | 12.2s (DM up) | `7.3.0-10-aurora`; reproduced exact same `speakerguardd-v2-provision.service` `2/INVALIDARGUMENT` failure on M5 Pro |
| `j700` | MacBook Neo | — | — | — | ⬜ Skipped | — | — | Unplugged at 12% battery during window (below 40% battery guard) |

## Safe One-Shot Rows and Fix Verification (22:15-23:10)

After 21:37 every lab-Mac QA boot uses the self-returning safe one-shot (aurora-platform#131 `e2350fc`+). Stage 1's trial watchdog is armed on the Mac's own ESP (`aura-try`, a copy of the committed Stage 2), then `grub2-reboot` runs with `systemd.watchdog_sec=off watchdog.open_timeout=<budget+60> panic=10`, with pacing after any abnormal return. M4/M5/A18 Pro Macs (v2 watchdog) are refused until the recipe is re-proven on J713. Every boot below came back by itself: marker `spent`, Stage 2 slot unchanged, saved default and 0 failed units on the host.

| Board | Mac | Profile | Payload Release | Change under test | Result | Boot 1 | Boot 2 | Notes |
|---|---|---|---|---|---|---|---|---|
| `j473` | M2 mini | `arch-kde` | `payload-arch-kde-50602697593` | [alarm-aurora#869](https://github.com/aurora-silicon/alarm-aurora/pull/869) ordering as initrd drop-in | ✅ **PASS** | PASS (17.0s) | PASS (9.7s) | `aurora-lib-guard.service: Deactivated successfully` on both boots (unfixed: `status=15/TERM`) |
| `j615` | M3 Air 15 | `debian-kde` | `payload-debian-kde-50602324403` | [aurora-installer#705](https://github.com/aurora-silicon/aurora-installer/pull/705) hunk in the root | ✅ **PASS** | PASS (18.3s) | PASS (10.6s) | `aurora-stage2-commit.service` finished on both boots; the firmware tool no longer reuses `/run/.system-efi` |
| `j473` | M2 mini | `omarchy-hyprland` | `payload-omarchy-hyprland-50611240668` | none (newest Omarchy) | ❌ FAIL (Boot 2 bug) | PASS (16.1s) | FAIL (9.7s) | `aurora-lib-guard.service` SIGTERM, fixed by alarm-aurora#869 |
| `j413` | M2 Air | `omarchy-hyprland` | `payload-omarchy-hyprland-50611240668` | none | ❌ FAIL (Boot 2 bug) | PASS (15.5s) | FAIL (8.8s) | same `aurora-lib-guard.service` failure |
| `j316s` | M1 Pro | `debian-kde` | `payload-debian-kde-50602324403` | none | ✅ **PASS** | PASS (22.9s) | PASS (9.8s) | `7.3.0-10-aurora`, 0 failed units |
| `j316s` | M1 Pro | `arch-kde` | `payload-arch-kde-50602697593` | none | ❌ FAIL (bug) | FAIL (19.6s) | FAIL (9.7s) | `aurora-lib-guard.service` on both boots |
| `j316s` | M1 Pro | `omarchy-hyprland` | `payload-omarchy-hyprland-50611240668` | none | ❌ FAIL (bug) | FAIL (14.7s) | FAIL (9.4s) | `aurora-lib-guard.service` on both boots |
| `j615` | M3 Air 15 | `arch-kde` | `payload-arch-kde-50602697593` | none | ❌ FAIL (Boot 2 bug) | PASS (17.8s) | FAIL (9.4s) | `aurora-lib-guard.service` |
| `j615` | M3 Air 15 | `omarchy-hyprland` | `payload-omarchy-hyprland-50611240668` | none | ❌ FAIL (Boot 2 bug) | PASS (16.2s) | FAIL (9.4s) | `aurora-lib-guard.service` |
| `j615` | M3 Air 15 | `debian-kde` | `payload-debian-kde-50618658100` (newest) | none | ✅ **PASS** | PASS (18.2s) | PASS (10.7s) | 0 failed units |
| `j316s` | M1 Pro | `debian-kde` | `payload-debian-kde-50618658100` (newest) | none | ✅ **PASS** | PASS (23.0s) | PASS (10.0s) | 0 failed units |
| `j473` | M2 mini | `debian-kde` | `payload-debian-kde-50618658100` (newest) | none | ✅ **PASS** | PASS (23.0s) | PASS (10.8s) | 0 failed units |
| `j615` | M3 Air 15 | `debian-gnome` | `payload-debian-gnome-50618660187` (newest) | none | ✅ **PASS** | PASS (19.8s) | PASS (12.5s) | 0 failed units |
| `j316s` | M1 Pro | `debian-minimal` | `payload-debian-minimal-50618662264` (newest) | none | ✅ **PASS** | PASS (17.2s) | PASS (9.9s) | 0 failed units |
| `j473` | M2 mini | `arch-kde` | `payload-arch-kde-50632422832` (kernel -82) | none | ❌ FAIL (Boot 2 bug) | PASS (11.0s) | FAIL (9.7s) | `aurora-lib-guard.service` (payload predates alarm-aurora#869) |
| `j615` | M3 Air 15 | `arch-kde` | `payload-arch-kde-50632422832` (kernel -82) | alarm-aurora#869 as initrd drop-in | ✅ **PASS** | PASS (11.8s) | PASS (9.5s) | lib-guard finished on both boots |
| `j316s` | M1 Pro | `arch-gnome` | `payload-arch-gnome-50632430828` (kernel -82) | none | ❌ FAIL (bug) | FAIL (24.5s) | FAIL (22.0s) | `aurora-lib-guard.service` on both boots (payload predates alarm-aurora#869, merged 01:45) |
| `j413` | M2 Air | `debian-kde` | `payload-debian-kde-50618658100` (newest) | none | ✅ **PASS** | PASS (19.6s) | PASS (9.7s) | 0 failed units |
| `j473` | M2 mini | `fedora-kde` | `payload-fedora-kde-50645910319` (first post-#128 Fedora KDE) | none | ✅ **PASS** | PASS (16.1s) | PASS (17.5s) | `7.3.0-78.fc45`, SELinux Enforcing, 0 failed units |
| `j413` | M2 Air | `fedora-kde` | `payload-fedora-kde-50645910319` | none | ✅ **PASS** | PASS (16.4s) | PASS (14.3s) | `7.3.0-78.fc45`, 0 failed units |
| `j473` | M2 mini | `fedora-minimal` | `payload-fedora-minimal-50642178723` (first post-#128 Fedora) | none | ✅ **PASS** | PASS (14.8s) | PASS (11.3s) | `7.3.0-78.fc45`, SELinux Enforcing, 0 failed units |
| `j615` | M3 Air 15 | `fedora-gnome` | `payload-fedora-gnome-50642176075` | none | ✅ **PASS** | PASS (17.0s) | PASS (15.2s) | `7.3.0-78.fc45`, 0 failed units |
| `j316s` | M1 Pro | `fedora-minimal` | `payload-fedora-minimal-50642178723` | none | ✅ **PASS** | PASS (12.8s) | PASS (10.6s) | `7.3.0-78.fc45`, 0 failed units |

VM leg on `payload-fedora-kde-50645910319`: boot 1 148.6s and boot 2 115.2s graphical with 0 failed units, power cuts 2/2 recovered; flagged only because no splash animation was captured (the QEMU screen stayed one solid colour, while plymouthd ran). Open question: VM display quirk or a real splash issue; the lab-Mac rows pass.

VM leg on `payload-nixos-kde-50570934054` (NixOS, no install IDs): ✅ **PASS** on the fixed harness (boot 1 68.0s, boot 2 64.0s, mid-firstboot power cut recovered; the FSID power cut does not apply to a payload whose first boot keeps the image IDs). The J713 21:07 emergency on this payload came from the QA harness formatting a new ESP serial (fixed in aurora-platform#131 via #135), not from the image.

VM leg on `payload-debian-gnome-50618660187`: ✅ **PASS** (boot 1 262.7s, boot 2 126.8s, both power cuts recovered).

VM leg (QEMU TCG, 16K) on `payload-debian-kde-50618658100`: ✅ **PASS**. Boot 1 281.6s, boot 2 66.1s, and both power cuts recovered (during CHANGING_FSID_V2: 461.1s; mid-firstboot: 190.0s). Two earlier attempts were inconclusive because build-host load (130-200) pushed the guest past the device timeout and the budget.


## Root Causes and Fixes

1. `speakerguardd-v2-provision.service` before OOBE (K114s): owned by [speakerguardd#451](https://github.com/aurora-silicon/speakerguardd/pull/451), with distro PRs debian-aurora#252, fedora-aurora#975, alarm-aurora#868 and nixos-aurora#673.
2. `aurora-lib-guard.service` SIGTERM (FIXED and proven in the rebuilt ALARM and Omarchy payloads): it is in `initrd.target.wants`, but with `DefaultDependencies=no` the target adds no `After=`, so `initrd-cleanup.service` isolates to switch-root while the guard still runs. Fix: [alarm-aurora#869](https://github.com/aurora-silicon/alarm-aurora/pull/869) (`Before=initrd.target initrd-cleanup.service`), verified on J473.
3. `aurora-stage2-commit.service` exit 32: on boot 1 `aurora-wifi-firmware` reused update-aura's transient `/run/.system-efi` mount and kept it busy. Fix: [aurora-installer#705](https://github.com/aurora-silicon/aurora-installer/pull/705) (never reuse that mount; use its own), verified on J615.
Coverage gaps (M4/M5/A18 Pro until the J713 re-proof, Neo checks, M6, Fedora/NixOS post-#128 payloads) are tracked in [aurora-platform#133](https://github.com/aurora-silicon/aurora-platform/issues/133), which adoption receipts cite for their `known-gap` records.

4. J616s early reset: still open. J616s stays off one-shots until the safe one-shot is re-proven on J713, which is unreachable and needs a power cycle.

## Real Bugs Caught by First-Boot QA

1. **`speakerguardd-v2-provision.service` fails (`status=2/INVALIDARGUMENT`) before OOBE user creation on v2-only Macs (`k114s` M5 Pro):**
   - Reproduced across both Fedora KDE and Debian KDE on `k114s`. `speakerguardd-v2-provision.service` runs automatically, compiles `params.bin` (229 KB) and `mic.bin.new` (35 KB) from macOS `26B8125`, then exits `2` because zero regular users exist yet prior to `plasma-setup` OOBE, leaving `systemctl is-system-running` in `degraded` on Boot 1 and Boot 2 (`speakerguardd-v2-seat.path` stays active waiting for seat login).
   - Dual-interface Macs (`j316s`, `j413`, `j473`, `j616s`, `j713`) skip `speakerguardd-v2` cleanly via `exec-condition` until `aurora-speaker-upgrade.service` switches `/var/lib/aurora-speaker-upgrade/interface` to `v2`.
2. **`aurora-lib-guard.service` SIGTERM timing race at `switch_root` on Arch-based distros (`arch-kde`, `omarchy-hyprland`):**
   - Zero failures in slow QEMU TCG VM, but killed with `status=15/TERM` by `initrd-cleanup.service` on fast Apple Silicon NVMe (`j473`, `j413`) across both `arch-kde` (Boot 1 & 2) and `omarchy-hyprland` (Boot 2), leaving a failed systemd unit.
3. **`aurora-stage2-commit.service` Boot 1 busy-umount race on `j615` (M3 Air 15):**
   - On `j615` × unmodified post-#128 `debian-kde`, Boot 1 failed `aurora-stage2-commit.service` (`exit 32`: `umount: /run/.system-efi: target is busy`) on `/dev/nvme0n1p4`; Boot 2 passed with 0 failed units.
4. **Early boot failure on `j616s` (M4 Pro 16, `t6041`) for `debian-kde` and default-cmdline `arch-kde`:**
   - `j616s` × `fedora-kde` passes cleanly (30.0s / 15.8s), and the exact same unmodified `debian-kde-50602324403` passes on `j413`, `j473`, and `j713`.
   - Controlled A/B one-shot tests on `j616s` showed `arch-kde` boots into initrd when `user4k=on` and `console=tty0 splash` are stripped (`rhgb`), while `debian-kde` (`7.3.0-10-aurora`) still reboots at ~47s before initrd attach even with the stripped `rhgb` cmdline. Needs serial / m1n1-proxy capture on `j616s`.
