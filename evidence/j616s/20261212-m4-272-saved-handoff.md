# J616s on the 27.2 stub

On 12 December 2026 at 15:29 AEDT, the M4 Pro ran the saved Edge entry with OS firmware 27.2. The live boot and system firmware versions in the device tree matched. The [upgrade report](20261211-in-place-stub-upgrade-266-272.md) records the move from 26.6.2, Stage 1 version `1.0.0b20-104-ge0deac30`, removal of the old stub and two successful plain reboots.

| Running component | Value |
|---|---|
| Linux | `7.3.0-876e1144deec-48614616166.1-aurora-edge` |
| Kernel commit | [876e1144deec](https://github.com/aurora-silicon/linux/commit/876e1144deec58be2475d80f902029c0c0432b1a) |
| Aura Stage 2 | `dev-b93a92cf49ae` |
| OS firmware | `/proc/device-tree/chosen/asahi,os-fw-version` reported 27.2 |

Before and after the read, GRUB had `boot_success=1`, the saved entry matched the running kernel and `next_entry` was empty. There was no pending Aura trial. SELinux was enforcing and systemd reported zero failed units.

The GPU node reported `apple,t6040-handoff-version` 2. Each of the two operating point tables had 16 entries and a matching SRAM array. Both selector maps matched the 27.2 reference in all 16 slots each, with 11 active entries per map including the off state. All 13 named power management offsets in the live device tree matched the [27.2 board record](https://github.com/aurora-silicon/linux/blob/22f0a6b04d488a9b88dc14873fbe6f8b7aef5b5c/tools/aurora-fwabi/sleep-adt.json).

This read-only check covered the running stub and firmware handoff. It left boot settings unchanged. The earlier upgrade and validation runs cover display, sleep, GPU workloads and peripherals. This check did not repeat those runs.

The [previous board entry](https://github.com/aurora-silicon/hardware-validation/blob/d7dfb41b02e0f9d711462e87e7c65b00230cd91f/status/j616s.yml#L491-L501) records the earlier display, sleep, video, camera, GPU and wireless sweeps.
