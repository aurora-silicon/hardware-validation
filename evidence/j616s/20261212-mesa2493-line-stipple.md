# J616s Vulkan line stipple results for Mesa #2493

## December 12 rerun at `92bbbaaba11b`

The [Fedora 45 A/B run](https://github.com/aurora-silicon/mesa/pull/2493#issuecomment-7645623966) compared [Mesa 92bbbaaba11b](https://github.com/aurora-silicon/mesa/commit/92bbbaaba11b8c62e11b5c5ce0e116ba7d9c9132) with [control 4c4d605e5b20](https://github.com/aurora-silicon/mesa/commit/4c4d605e5b206d0837dfe10a8d7679399ecc8335) on J616s (G16S B1), kernel `7.3.0-876e1144deec-48614616166.1-aurora-edge`. Each process selected its own Borealis build. The driver IDs matched both revisions.

Vulkan CTS 1.4.7.1 selected 216 cases with `dEQP-VK.rasterization.primitives.*stipple*`. Both builds passed 61 and reported 155 unsupported. Neither reported failures, warnings or waivers. Each run exited successfully and the kernel log stayed at 1628 lines. The totals cover the entire filter, including cases without stippling.
