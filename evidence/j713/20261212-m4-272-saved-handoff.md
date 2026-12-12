# J713 on the 27.2 stub

On 12 December 2026 at 15:29 AEDT, the M4 Air ran the saved Edge entry with OS firmware 27.2. The live boot and system firmware versions in the device tree matched. The [previous validation log](20261207-hw-validate-night.log) recorded both as 27.2 with Stage 2 version `1.0.0b19`.

| Running component | Value |
|---|---|
| Linux | `7.3.0-3ab95c81a636-48483219110.1-aurora-edge` |
| Kernel commit | [3ab95c81a636](https://github.com/aurora-silicon/linux/commit/3ab95c81a63636fc7fc21614102dcdc4b285e4b7) |
| Aura Stage 2 | `dev-b93a92cf49ae` |
| SHA-256 of `/boot/efi/aura/stage2.bin` | `f25e65b0b98080323ee1c5b30d5779676f78b6d16a78c405ceeb2effc6c9741c` |
| OS firmware | `/proc/device-tree/chosen/asahi,os-fw-version` reported 27.2 |

After the preceding boot, GRUB initially showed `boot_success=0`. The flag changed to 1 without intervention. Before and after the read, the saved entry matched the running kernel, `boot_success=1` and `next_entry` was empty. There was no pending Aura trial. SELinux was enforcing and systemd reported zero failed units.

The GPU node reported `apple,g16-handoff-version` 2. The operating point table and its SRAM array both had 16 entries. The [27.2 board record](https://github.com/aurora-silicon/linux/blob/22f0a6b04d488a9b88dc14873fbe6f8b7aef5b5c/tools/aurora-fwabi/sleep-adt.json) contained every live power management offset. The running machine used 116 of 158 main offsets and 14 of 20 always-on offsets, without duplicates.

This read-only check covered the running stub and firmware handoff. It left boot settings unchanged. It did not exercise GPU workloads or suspend and resume.
