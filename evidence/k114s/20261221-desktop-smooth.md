# Desktop frame pacing on the 14-inch M5 Pro MacBook Pro (K114s)

21 December 2026 (01:01-01:03 AEDT), Fedora 44, stub OS firmware 27.2. Saved default kernel `7.3.0+` at `07adaadd88ab` (image SHA-256 prefix `8797f741980601da`, same image as [the 12-18 refresh](20261218-refresh-07adaadd-b23.md)), Stage 2 `dev-8785b07e4bf4`, default arguments, `boot_id` prefix `914ec58b`. Mesa `mesa-aurora-dri-drivers 26.3.0-46.fc44.aurora`. No reboot, no package changes, no sound.

## What ran

Native GNOME (`gnome-shell 50.6-1.fc44.aurora13`, `mutter 50.6-12.fc44.aurora`) on the internal PROLED panel (`eDP-1`, 3024x1986 at 120.000 Hz with the user's saved variable-refresh mode, GDK integer scale 2) via `work/desktop-smooth/v2` (`control`, then `pointer`: Mutter RemoteDesktop relative horizontal motion over a static full-screen window, 1000 requests over 7.991 s).

Session setup: K114s sits at the GDM greeter by default. GDM automatic login was enabled for the run only and `/etc/gdm/custom.conf` was restored byte-identical afterwards (greeter back on seat0). A connected HD60 S capture input on `DP-2` was disabled for the run with a temporary (not saved) Mutter monitor configuration so that `eDP-1` was the only lit output, as the kit requires.

Live device tree and DRM plane enumeration:

- `dcp@48ae00000` (internal): `apple,iomfb-surfaces` absent, `apple,camera-indicator-surface = [3]`
- `dcp@302e00000`, `dcp@306e00000`, `dcp@392e00000`, `dcp@2b2e00000`: both properties absent
- **0 DRM cursor planes** (`0/229` active samples in control, `0/495` in pointer, `0/175` during pointer motion, 0 cursor position changes). Mutter composites the pointer in software on the primary plane.

## Measurements

Successive `iomfb_swap_complete` intervals (`>1.5` refresh periods = `>12.5 ms` at 120 Hz):

| Run / Phase | Intervals | Hz | p50 (ms) | p99 (ms) | max (ms) | Gaps >1.5p |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Control `overview0` | 24 | 104.74 | 8.336 | 37.543 | 37.543 | 1 |
| Control `overview1..3` | 29-31 each | 120.00-120.02 | 8.330-8.334 | 8.363-8.459 | 8.459 | 0, 0, 0 |
| Control `app_open` | 40 | 120.01 | 8.333 | 8.453 | 8.453 | 0 |
| Control `animation` DCP | 839 | 119.79 | 8.333 | 8.414 | 20.769 | 1 |
| Control GTK presented | 840 | 119.79 | 8.331 | 9.357 | 20.384 | 1 |
| Pointer `overview0..3` | 28-31 each | 115.88-120.01 | 8.329-8.336 | 8.397-16.640 | 16.640 | 1, 0, 0, 1 |
| Pointer `app_open` | 42 | 120.02 | 8.331 | 8.436 | 8.436 | 0 |
| Pointer `animation` DCP | 841 | 119.93 | 8.334 | 8.481 | 12.484 | 0 |
| Pointer GTK presented | 841 | 119.95 | 8.330 | 9.390 | 16.364 | 1 |
| Pointer motion DCP | 838 | 119.79 | 8.334 | 8.537 | 20.808 | 1 |

Pointer requests: 1000 in 7.991 s, largest gap 17.9 ms. The first overview transition of each run includes idle time before the animation starts.

Zero kernel messages during either run (streamed `dmesg`), `Enforcing`, 0 failed units, `next_entry` empty, same `boot_id` before and after.

## Not measured

- GPU baseline: `glmark2-wayland` is not installed on the saved K114s install and the kit does not install benchmarks.
- Hardware cursor plane: needs `#5668`/`#6801` in the default kernel.
- Native KDE, window drag.
