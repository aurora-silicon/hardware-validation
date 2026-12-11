# Mesa #2456 deferred-clear peer on K114s

K114s (M5 Pro, G17S B1) ran kernel `7.3.0-565bb6607ea1-48853939143.1-aurora-edge`. The operator compared exact Mesa `a364d6c4ad828f4692f2c3eed79cabc15098f0b1` with control `4c4d605e5b206d0837dfe10a8d7679399ecc8335` using Fedora 44 Borealis per-process overlays. Vulkan driver properties verified the loaded build in each arm. All three 256×256 readbacks matched bit for bit. [Native receipt](https://github.com/aurora-silicon/mesa/pull/2456#issuecomment-7635095309)

| Readback | RGBA8 hash in each arm | D32 float hash in each arm |
| --- | --- | --- |
| Whole-image clear deferral | `04101a554fab2325` | `e1f9e593d9de2325` |
| Empty clear-pass absorption | `40034329c0db2325` | `e490b507b9de2325` |
| Continuation preserves earlier draws | `f716fb45721b2325` | `6247fb7a25cf2325` |

Each arm passed 240/240 basic dynamic-rendering cases, 210/305 two-dimensional depth/stencil clear cases and 4,824/8,746 two-dimensional color clear cases. There were 5,274 passes per arm, with zero failures, warnings, new kernel log lines or GPU faults. The two additional resuming and miscellaneous selectors returned zero cases in both arms.
