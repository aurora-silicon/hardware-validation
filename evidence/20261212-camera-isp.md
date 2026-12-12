# Camera streaming and ISP events on 12 December 2026

All five saved systems and all five post-resume trials delivered every requested buffer. J316s read the module grid and acknowledged the tuning upload on its saved system, but the host never reported preparing shading during either stream. Its internal panel is disconnected. The [diagnostic change](https://github.com/aurora-silicon/linux/pull/5739) was absent from these kernels.

| Board | Saved Linux | Saved ISP version | Saved grid | Saved frames | Uploads | Shading | Trial frames | Uploads | Shading |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| J413 | 38bfb6b2bd37 | 27.2.0 | 15x15 | 20/20 | 1 | 1 | 20/20 | 1 | 1 |
| J615 | 923daa93ee74 | 27.2.0 | 15x15 | 20/20 | 1 | 1 | 20/20 | 1 | 1 |
| J713 | 3ab95c81a636 | 27.2.0 | 19x17 | 20/20 | 1 | 1 | 20/20 | 1 | 1 |
| J616s | 876e1144deec | 27.2.0 | 19x17 | 20/20 | 1 | 1 | 20/20 | 1 | 1 |
| J316s | 8b06c2bae9f9 | 13.5.0 | 15x15 | 20/20 | 1 | 0 | 20/20 | 1 | 0 |

Saved systems ran Aura `dev-b93a92cf49ae`. The shared one-boot trial ran Linux `487fee35a84261beac9d04ae4e27f3a6884794d8` and Aura `dev-4b565ff8bf5d`. Both used U-Boot `2026.07-g5c0d5fe1a222`. The trial inherited each board’s boot settings. All five returned to their saved systems.

We streamed 20 V4L2 buffers from the built-in Apple ISP to a null sink. We counted the driver’s successful tuning uploads and module colour shading preparations during each stream, then restored the two dynamic debug sites. On the saved installations, the file named in each acknowledgement matched the corresponding 27.2 reference at readback. This comparison does not establish the firmware build or the bytes used during a different boot.

A working row covers streaming. The counts cannot establish the effect on vignetting, colour or defect correction. No camera frames are included.

The [previous board records](https://github.com/aurora-silicon/hardware-validation/tree/22dca1fe274ca53a6ee4102698f6d82852049114/status) retain the earlier indicator, format, frame-rate, package and panel admission results.
