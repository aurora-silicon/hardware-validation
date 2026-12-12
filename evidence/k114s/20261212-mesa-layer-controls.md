# Borealis unlinked Layer controls on M5 Pro

K114s, G17S B1, Fedora 44, kernel `3d1b89eef820`, Aura `dev-b93a92cf49ae`, 12 December 2026. This extends the [native OpenGL post-XFB passes and earlier shader controls](https://github.com/aurora-silicon/hardware-validation/blob/94796a2b683fc95db18444a4fe8aea7785503c9a/evidence/k114s/20261212-mesa-transform-feedback.md) with the same hosted [ff866e643588 arm64 runtime](https://github.com/aurora-silicon/mesa/actions/runs/48927268021).

For [Mesa 1558](https://github.com/aurora-silicon/mesa/issues/1558) I ran the [compile-only test](https://gist.github.com/RyanTheTide/07acc920c69bcfff676c7e3f4ac7d24c) with the shader cache disabled. All five SPIR-V inputs passed `spirv-val --target-env vulkan1.3`. Each vertex shader writes Position and a contiguous sequence of generic outputs. An explicit Layer writes integer 1. Each object was created independently with the fragment stage as its possible next stage. All five object exports passed layout checks.

| Generic components | Layer | User words | UVS words | Group offsets | Default zero |
|---:|---|---:|---:|---|---:|
| 120 | implicit | 121 | 127 | 0, 4, 125, 126, 127 | 1 |
| 120 | explicit | 121 | 127 | 0, 4, 125, 126, 127 | 0 |
| 123 | implicit | 124 | 130 | 0, 4, 128, 129, 130 | 1 |
| 123 | explicit | 124 | 130 | 0, 4, 128, 129, 130 | 0 |
| 124 | implicit | 125 | 131 | 0, 4, 129, 130, 131 | 1 |

Layer occupied one user component in all five objects. The 123-component pair and the 124-component case have the same written mask, `7fffffff00400000`. Their final generic output differs by one component. With 124 generic components and Position the application already declares all 128 components. The extra user word comes from the compiler.

These counts describe the compiled layout. The [earlier hardware measurements](https://github.com/aurora-silicon/mesa/issues/1558#issuecomment-7486315736) cover rasterization and discard. This run submitted no draw. There were no new kernel GPU errors or denials. Boot identity and saved default stayed unchanged with an empty next entry, enforcing SELinux and zero failed units. The temporary overlay was removed.

[Prior board receipt](https://github.com/aurora-silicon/mesa/pull/2198#issuecomment-7643284571) · [Previous GPU notes](https://github.com/aurora-silicon/hardware-validation/blob/9c4821ad4dde6bbed48461bc8e47b25d9b432072/status/k114s.yml)
