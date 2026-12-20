# J616s: desktop-smooth and wake-on-lan status on the saved default (21 December 2026)

J616s (MacBook Pro 16-inch, M4 Pro), stub 27.2, Fedora 45, saved default kernel 7.3.0+ `07adaadd88ab`, Stage 2 `dev-8785b07e4bf4`. Everything below was read-only: no reboot, no display wake, no sound.

## desktop-smooth: hardware cursor plane

`drm_info` on the apple-drm card lists 3 Primary and 3 Overlay planes, and 0 Cursor planes. That matches the [18 December row](20261218-desktop-smooth.md), so GNOME still falls back to the software cursor.

The cursor-plane fixes are not in the saved kernel. `git merge-base --is-ancestor <commit> 07adaadd88ab` returns false for both merges:

- [linux#5668](https://github.com/aurora-silicon/linux/pull/5668): merge `901786b9e6be`, merged 18 December.
- [linux#6801](https://github.com/aurora-silicon/linux/pull/6801): merge `befc14ec1245`, merged 18 December.

The hardware cursor row waits for a fleet promotion of a kernel that contains both merges. The 120 Hz pacing results from 18 December still stand.

## wake-on-lan: deep sleep

The s2idle result from [15 December](20261215-edge-07adaadd-bsync-sweep.md) still applies on this kernel: a magic packet woke J616s in 0.45 s.

Deep sleep, which is the default `mem_sleep`, still does not wake on WoWLAN. The DT has no `apple,wowl-deep-hot-resume`. Magic-packet WoWLAN is armed by default.

The fix, [linux#6719](https://github.com/aurora-silicon/linux/pull/6719), is a draft at `a1fc8764aec2`. CI is green (8/8).

- **Earlier heads failed on hardware.** `e60cb6b1` and `f7adc8e7` cold-reset J616s at the wake from deep sleep whenever WoWLAN was armed. With WoWLAN off, deep sleep passed.
- **The current head has no row.** `a1fc8764` changes the T6041 PCIe resume (DART restart and refclk buffer) and the Wi-Fi power template. It has not run on hardware yet.
- **No module-only test is possible.** The drivers involved are built in, and the change needs the new DT properties.

The pending exact-head J616s row:

1. WoWLAN off, deep sleep ×1, plus the SD link check.
2. WoWLAN on, 20 s RTC deep sleep with no packet. It must come back without a cold reset.
3. 2/2 magic-packet wakes from deep sleep.
4. 5/5 hot-resume cycles.
5. WoWLAN off, deep sleep ×3.

Review notes: [linux#6719 comment](https://github.com/aurora-silicon/linux/pull/6719#issuecomment-7887538250).

## Other rows: no change

| Row | Status on 21 December |
|---|---|
| egpu, tb5 | Not tested. The only Thunderbolt peer attached is a host-to-host link. The EG02 TB5 dock shows as disconnected, and no external display is connected. |
| ext-display-max | Not tested. No external display is attached. |
| touchid-external | Not tested. [linux#6313](https://github.com/aurora-silicon/linux/pull/6313) (Magic Keyboard Touch ID over USB and Bluetooth) is a draft at `9006cae0f967`, CI 9/9, awaiting review. It needs the keyboard and a finger on J616s once merged. |
| mics, speakers | No capture or playback tonight. J616s runs PipeWire `1.6.11-1.aurora6` (patch 1016). The first-link quantum fix, [pipewire#6](https://github.com/aurora-silicon/pipewire/pull/6), merged on 18 December but is not packaged yet. |
| center-stage | Not tested. No camera capture tonight. |

No serials, network addresses or user identifiers are recorded here.
