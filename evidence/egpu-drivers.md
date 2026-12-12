## Thunderbolt and USB4 eGPU drivers

These are individual Linux experiments through a JHL9480 enclosure as of 2026-12-12.
Each result names its Mac. A pass on another host or kernel does not change this board's default-install score.
A dash means the check has no verified result. KMS requires a desktop on the card's own connector.

| Card and generation | Kernel driver | Mac | Probe | KMS | GL | Vulkan | Compute or media | Physical unplug and replug | Suspend |
|---|---|---|---|---|---|---|---|---|---|
| RTX 3050 · Ampere | NVIDIA open | K114s planned | — | — | — | — | — | — | — |
| GTX 1080 · Pascal | nouveau | K114s | Pass | — | Pass | Pass | Pass, 195/195 frames | **Fail, removal oops** | — |
| GTX 1080 · Pascal | nouveau | J413 | Pass | Pass | Pass | Pass | Pass, NVK compute | Fail, hot attach | — |
| RX 7900 XTX · RDNA 3 | amdgpu | K114s | Pass | Pass | Pass | Pass | — | — | — |
| RX 7900 XTX · RDNA 3 | amdgpu | J413 | Pass | — | Pass | Pass | — | — | Mixed, 1/3 then 1/1 |
| R9 390X · Hawaii, GCN 1.1 | radeon | K114s | Pass | — | Pass | Unsupported by RADV | — | — | — |
| Arc A380 · Alchemist | i915 | K114s planned | Build unavailable on arm64 | — | — | — | — | — | — |
| Arc A380 · Alchemist | xe | K114s planned | — | — | — | — | — | — | — |

### Evidence and limits

- **K114s Pascal removal failed** on saved kernel 3d1b89eef820 with Stage 2 38d97870. The desktop had the idle GPU open, with no monitor connected to the card. Physical disconnect at 177.53 s produced BAR flush warnings and a kernel oops in `ttm_resource_free` at 178.38 s. PCI enumeration remained stale and three workers blocked. Recovery required a tether reboot. Replug was not tested on that boot.
- **K114s Pascal graphics** passed [eight Vulkan and eight GL runs at e1d509f90e42](https://github.com/aurora-silicon/linux/pull/5618#issuecomment-7643094876) and a 600-second compute workload. These were headless tests.
- **K114s Pascal media** ran on [Linux afa9a4e06042](https://github.com/aurora-silicon/linux/pull/5730) with nouveau 1.4.4 and [Mesa 2a8fcb6d3b1f](https://github.com/aurora-silicon/mesa/pull/2472). With [the PMU option](https://github.com/aurora-silicon/linux/pull/5614) enabled and locally supplied NVIDIA 580.196.11 firmware, all 90 H.264 and 105 HEVC frames matched CPU decoding. Default settings left this decoder inactive. The media, graphics and physical disconnect results came from separate boots.
- **J413 Pascal graphics** ran on [J413 at ab7aa4b6](https://github.com/aurora-silicon/linux/pull/3519#issuecomment-7362368581) with [the probe fixes](https://github.com/aurora-silicon/linux/pull/4015) and Mesa 26.3.0. GDM used the card's outputs. Direct KMS glmark2 scored 333 and vkmark 1157. NVK passed 74 basic compute cases with seven unsupported. The card needed boot attachment. Three software rebinds passed. Separately, [K114s at 5f286ac5](https://github.com/aurora-silicon/linux/pull/3592#issuecomment-7574420076) recovered the PCIe link after replug. [Surprise removal](https://github.com/aurora-silicon/linux/pull/5134) still needs a complete desktop check.
- **RDNA 3** ran on K114s with 7.3.0-k114sstack, amdgpu build 61d11b54 and Mesa 26.2.7. The HDMI capture showed GNOME and a separate Weston session running FurMark. glmark2 scored 20333 and vkmark 20910. Changing GNOME display settings also triggered a compositor crash. [J413 at cc61aed4](https://github.com/aurora-silicon/linux/pull/3625) used the 32-bit tunnel DMA window, Fedora amd-gpu-firmware 20261124 and Mesa 26.2.7. All three s2idle cycles kept the tunnel, but only one resumed GPU rendering. A [later J413 trial at 6099cdd090609](https://github.com/aurora-silicon/linux/pull/3625#issuecomment-7322408133) with matching device tree and Mesa 26.3.0-34 passed one s2idle cycle and EGL readback.
- **Hawaii** ran on [K114s with the VCE upload fix](https://github.com/aurora-silicon/linux/pull/3464) on 7.3.0-k114sstack, Mesa 26.2.7. All eight rings and eight indirect buffer tests passed, as did GLES readback. UVD and VCE initialization alone cannot establish media playback. [RADV requires amdgpu](https://docs.mesa3d.org/drivers/radv.html). The [separate CIK test](https://github.com/aurora-silicon/linux/pull/3466) used that driver.
- **Ampere** needs [matching open modules, GSP firmware and arm64 userspace](https://github.com/NVIDIA/open-gpu-kernel-modules/tree/620.85.02). **Alchemist** needs separate driver results. [i915 depends on x86](https://github.com/aurora-silicon/linux/blob/487fee35a84261beac9d04ae4e27f3a6884794d8/drivers/gpu/drm/i915/Kconfig#L2-L6). [Xe has 16 KiB host-page support](https://github.com/aurora-silicon/linux/pull/3520) and [DG2 requires opt-in](https://docs.kernel.org/next/gpu/rfc/xe.html). No hardware result for either new card yet.
- Firmware package versions for the K114s AMD and J413 Pascal runs were not recorded in the cited results. Other generations remain untested here, including Maxwell and Turing or later with nouveau, Turing, Ada and Blackwell with NVIDIA open, earlier GCN with radeon, Polaris, Vega, RDNA 2 and RDNA 4 with amdgpu, and Battlemage with xe.
