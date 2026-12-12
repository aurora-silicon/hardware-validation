# M5 Pro transform feedback and compute readback

K114s, G17S B1, 12 December 2026. Fedora 44, saved kernel `3d1b89eef820`, Aura `dev-b93a92cf49ae`. The [hosted arm64 Mesa runtime](https://github.com/aurora-silicon/mesa/actions/runs/48927268021) identified [ff866e643588](https://github.com/aurora-silicon/mesa/commit/ff866e64358828cbb75165c71c051fcc4bd2b84f), the current aurora-wip tip. Artifact 16596297204 had SHA-256 `a5e16345c04e16bcc7e7846abf1eb4b09ee779dbd46c3eb922f5643e8d88af2b`. The archive and its SOURCE_COMMIT were checked before staging. Only temporary per-process paths changed.

## [Mesa 1584](https://github.com/aurora-silicon/mesa/issues/1584)

Native OpenGL 4.6, Mesa 27.0.0-devel `git-ff866e6435`, Apple M5 Pro (G17S B1). The Gallium library SHA-256 began `919a2d32d517`. Two GL timestamp queries returned 1441058748421 and 1441058775337.

The GL CTS run used surfaceless EGL, a 256 by 256 pbuffer, `--deqp-gl-config-name=rgba8888d24s8ms0` and a disabled shader cache.

| Selection | Passes | Observation |
|---|---:|---|
| `KHR-GL46.compute_shader.pipeline-post-xfb` | 4/4 | One fresh process with shader diagnostics and three fresh processes without them |
| `KHR-GL46.compute_shader.pipeline-*` | 5/5 | Compute chain, draw commands, post-FS, post-XFB and then pre-VS in one process |

The five post-XFB results all recorded the transform feedback operation, compute dispatch and both 60-byte readbacks. The subsequent pre-VS test passed in the same context sequence. No lost device, render rejection, timeout or new GPU error appeared. This checks the reported failure on the merged stack. It does not isolate which change resolved it or establish full GL46 conformance.

## [Mesa 1558](https://github.com/aurora-silicon/mesa/issues/1558)

The Borealis library SHA-256 began `3b0061302a2f`. Creating unlinked vertex shader objects with 30 and 31 vec4 outputs gave 121 and 125 user words respectively, 127 and 131 total UVS words. Both included one implicit Layer component flagged as default zero. This confirms the earlier layout on the current revision. No draw was submitted.

## [Mesa 1536](https://github.com/aurora-silicon/mesa/issues/1536)

A separate [kit check](https://gist.github.com/RyanTheTide/7036c98b484b3e5947c31b64784eefb2) used the earlier `eb79e3a4eb61` overlay. The biased and balanced modes each matched 32,768 words and left all 32,768 padding words intact. Both retained 13 preamble instructions, so this is a control only.

The test directories were removed. The boot ID and saved default remained unchanged, the next entry was empty, SELinux stayed enforcing and there were zero failed units or new kernel GPU errors or denials.

[Prior board receipt](https://github.com/aurora-silicon/hardware-validation/blob/main/evidence/k114s/20261212-mesa-native-controls.md) · [Previous GPU notes](https://github.com/aurora-silicon/hardware-validation/blob/fdb4692ba4265db5ff54cfc29649aa7755e1cbda/status/k114s.yml)
