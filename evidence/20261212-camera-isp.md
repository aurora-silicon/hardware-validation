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

## Saved camera path and boot archive

For each saved Linux kernel listed above, we checked the installed file selected by the ISP against the mounted EFI system partition chosen for that boot. The acknowledged file matched the archive member byte for byte on all five machines, including three installations whose archives lack files for other sensors. None of the checks identified which restore image produced an older installation.

| Board | Source | Buffers | Uploads | Shading | Selected file matches archive |
| --- | --- | --- | --- | --- | --- |
| J413 | Direct V4L2 at the login screen | 20/20 | 1 | 1 | Yes |
| J615 | Aurora denoise 0.1.0-14 | 12/12 | 1 | 1 | Yes |
| J713 | Aurora denoise 0.1.0-14 | 12/12 | 1 | 1 | Yes |
| J616s | Aurora denoise 0.1.0-14 | 12/12 | 1 | 1 | Yes |
| J316s | Aurora denoise 0.1.0-12 | 12/12 | 1 | 0 | Yes |

The desktop tests selected the unique PipeWire denoise node backed by the built-in ISP. GStreamer counted complete 1920×1080 NV12 buffers at a negotiated 30 fps before discarding them. Each row restored the debug flags and left the saved kernel, default entry, enforcing mode and zero failed units intact. We did not test a separate libcamera client in these runs.

## J316s diagnostic

[Linux #5739](https://github.com/aurora-silicon/linux/pull/5739) at `0827241bf783` ran in the [combined kernel](https://github.com/aurora-silicon/cloud-build/actions/runs/48922700570) `7.3.0-m2air-03dcabfc4e86` with Aura `dev-b93a92cf49ae`. The ISP driver tree matches the pull request. With all three debug sites enabled, the driver reported one vertical coordinate rejection, zero shading preparations and one successful upload. V4L2 delivered 120 NV12 buffers in 3,952 ms from first to last. The host rejects this grid before evaluating the shading samples. The change diagnoses the missing correction and leaves the fallback unchanged.

Both motion and GPU checks passed before and after a 21-second s2idle cycle. The test restored all three debug sites, the saved kernel and the original boot files.

## Paired camera trials

The T8112 M2 Air (J413) booted the same combined kernel with ISP 27.2.0. As on the T6000 M1 Pro (J316s), three debug sites covered one 120-buffer NV12 stream to a null sink. We counted completions on the capture handle. The two rows used U-Boot `2026.07-g5c0d5fe1a222` and Aura `dev-b93a92cf49ae`.

| Board | First to last | Grid reads | Shading preparations | Skips | Uploads | Restored kernel |
| --- | --- | --- | --- | --- | --- | --- |
| J413 | 3,969 ms | 1 | 1 | 0 | 1 | 38bfb6b2bd37 |
| J316s | 3,952 ms | 1 | 0 | 1 | 1 | 8b06c2bae9f9 |

J413 also passed motion and offscreen rendering before and after s2idle. Both boots restored the saved files and debug state. These tests verify the two paths through the new message site. They leave the driver’s behaviour unchanged.

On each of the saved J316s and J615 systems we separately counted the ordering of the driver’s cached vertical coordinates at upload during a 12-buffer stream. All 14 steps increased on J615. On J316s the first 12 increased, then one decreased and the last repeated. All coordinates passed the range check. The temporary observer detached and the saved systems stayed healthy. These are checks of driver state. They cannot distinguish a response layout mismatch from bad calibration data by themselves.
