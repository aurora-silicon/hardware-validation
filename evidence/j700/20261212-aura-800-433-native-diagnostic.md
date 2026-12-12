# J700 firmware 27.2 native diagnostic boot with ISP heap

On a MacBook Neo (J700), firmware 27.2 booted hands-free from the installed Stage 1 into a native Stage 2 trial. The UART identifies Stage 2 `1.0.0b20-142-g42c04a54-dirty`. The owner built it from Aura #800 `42c04a545afd` with the earlier Aura #433 `a25c0ca9` camera changes. [Display work](https://github.com/aurora-silicon/aura/pull/800) [Camera work](https://github.com/aurora-silicon/aura/pull/433)

The UART recorded a nonzero ISP heap of 80 KiB. The owner reported Linux SSH, SELinux Enforcing, zero failed units and the camera enumerated as `/dev/video0`. The diagnostic device tree disabled the AVE DART nodes. Camera streaming and the default boot with AVE enabled remain open. This result applies to the combined trial build.

## Follow-up on the updated pair

The [second passive check](https://github.com/aurora-silicon/aura/pull/433#issuecomment-7640632553) applied Aura #433 `7072bc49f910` on top of #800 `eadee9ebcdda`. The combined Stage 2 trial used firmware 27.2 and EDGE Linux `e5ba1cbb1dd9` with AVE DART omitted from the diagnostic device tree.

Linux reserved an 80 KiB ISP heap. The camera driver bound and created `/dev/video0` and `/dev/media1`. SELinux was enforcing and no units failed. No frames were captured. The combined build establishes camera enumeration only.
