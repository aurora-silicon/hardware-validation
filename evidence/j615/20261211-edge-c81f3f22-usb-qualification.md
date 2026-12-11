# J615 USB root-hub qualification on Edge c81f3f22

On 2026-12-11 the J615 owner ran a guarded, kernel-only one-shot with Aura Stage 2 `dev-d25b81542a13` (image `828a03db2769`). The board DTB was byte-identical across the two releases. No downstream USB test device was attached.

| Boot | Kernel source | Before wake | After wake | Later sample |
| --- | --- | ---: | ---: | --- |
| Saved baseline | `923daa93ee74af792183b8fa6f88ce9ba95c8a50` | 2 | 2 | USB 2.0 and USB 3.0 root hubs |
| Candidate | `c81f3f227cbe8e176ab10d1605202776e2d61ebe` | 0 | 0 | 0 roots at 351 s uptime |
| Restored saved | `923daa93ee74af792183b8fa6f88ce9ba95c8a50` | — | — | 0 roots at 183 s uptime |

The candidate passed the panel and Wi-Fi checks, 3/3 GPU smokes, 2/2 Mesa overlay checks, a 22-second s2idle wake and the silent speaker-protection check. The owner rejected promotion on the root-hub result, restored the saved kernel and verified boot success, an empty next boot entry, an absent trial marker, SELinux enforcing and zero failed units. The root hubs were also absent after restoration, so the cause remains open. A known-good downstream device test is pending.

Lab receipt: `traces/boot/20261211-edge-promote/j615-p2025-c81f3f22`.

[Exact candidate release build](https://github.com/aurora-silicon/linux/actions/runs/48731150663) · [Exact saved release](https://github.com/aurora-silicon/linux/releases/tag/aurora-edge-20261211-0800) · [Earlier J615 host and gadget control](20261210-usb-host-m1pro-gadget-5c54ae5a.log)

## Later saved-boot inventory

On that same restored `923daa93ee74` boot, the owner again found zero USB
roots at 345 and 586 seconds. At 586 seconds, all three Type-C ports were
in device role. Boot success remained set, the next entry was empty,
SELinux was enforcing and SpeakerGuard was active.
