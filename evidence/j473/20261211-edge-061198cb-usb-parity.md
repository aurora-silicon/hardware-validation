# J473 USB parity trial on rolling Edge 061198cb

The guarded J473 one-shot tested rolling Linux `061198cb556b7cd2b38bdc1446faddb6ff9fe4b4` with Aura `e71356c8` and the published board DTB.

| Check | Saved boot | Saved after s2idle | Trial | Trial after s2idle |
| --- | ---: | ---: | ---: | ---: |
| USB root hubs | 6 | 6 | 4 | 4 |
| Downstream USB devices | 4 | 4 | 4 | 4 |

The root-hub count failed parity. The owner reported that port 0 switched from host to device and that the UAS link remained at 10 Gb/s. GPU and Mesa smoke, HDMI, s2idle, the speaker safety check and Wi-Fi scanning passed.

The owner restored saved Linux `a83e69cc` and saved Stage 2 `8d2191a4`. All six roots were present again, with successful GRUB boot, an empty next entry, Enforcing SELinux and zero failed units. The candidate was unstaged and all J473 aliases were released.

Lab evidence is retained in `traces/boot/20261211-edge-promote/j473-p1135-061198cb`.
