# M5 Pro native graphics controls

K114s, G17S B1, 12 December 2026. Fedora 44, kernel `3d1b89eef820`, Aura `dev-b93a92cf49ae`. The [eb79e3a4eb61 overlay](https://github.com/aurora-silicon/mesa/actions/runs/48574473696) ran per process on the saved boot. The GL renderer was Apple M5 Pro, Mesa 27.0.0-devel, git-eb79e3a4eb. The native Gallium library SHA-256 started with `7afb730c8feb`. The Borealis library started with `b0d6c938e830`. No boot or installation changes. No new GPU errors, kernel denials or failed units.

## [Transform feedback followed by compute](https://github.com/aurora-silicon/mesa/issues/1584)

The native driver included [PR 2020](https://github.com/aurora-silicon/mesa/pull/2020). GL CTS 1.4.7.0 passed the isolated `KHR-GL46.compute_shader.pipeline-post-xfb` four times, once with shader diagnostics and three times with default compiler settings. In a separate process all five `KHR-GL46.compute_shader.pipeline-*` cases passed together, including the pre-VS case after post-XFB. Each post-XFB log recorded a transform-feedback draw, compute dispatch and two successful 60-byte buffer readbacks. Two separate GL timestamp queries returned 930113387886 and 930113411487 with no GL error.

The initial run with only the surface type set failed with `GL_INVALID_FRAMEBUFFER_OPERATION` and no GPU timeout. The passing runs used the explicit pbuffer configuration below.

```sh
EGL_PLATFORM=surfaceless timeout 35 ./glcts --deqp-surface-type=pbuffer \
  --deqp-gl-config-name=rgba8888d24s8ms0 --deqp-surface-width=256 \
  --deqp-surface-height=256 --deqp-visibility=hidden \
  --deqp-case=KHR-GL46.compute_shader.pipeline-post-xfb
```

## [Independent vertex shader layout](https://github.com/aurora-silicon/mesa/issues/1558#issuecomment-7644192277)

Two separately compiled Vulkan shader objects wrote Position and consecutive vec4 outputs, with no explicit Layer. The metadata came from their own exported shader binaries. No draw was submitted.

| Generic components | Default Layer | User words | Total words | Group offsets |
|---:|---:|---:|---:|---|
| 120 | 1 | 121 | 127 | 0, 4, 125, 126, 127 |
| 124 | 1 | 125 | 131 | 0, 4, 129, 130, 131 |

The second object carries a 125th user word despite a zero default layer. Correct handling of independently bound fragment consumers is still open.

[Prior board receipt](https://github.com/aurora-silicon/mesa/pull/2270#issuecomment-7644234724) · [Previous GPU notes](https://github.com/aurora-silicon/hardware-validation/blob/fe27771f5e902bd1c67b8fa8fcefbd1f35db7014/status/k114s.yml)
