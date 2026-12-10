# Mesa #2375 acceleration structure capture and replay on J813

On J813 (13-inch M5 MacBook Air, G17G C0), the contributor reports testing Mesa `da7fee009f52425d6b5f2707e3c1c43dbcbaaecb` in a release build. Vulkan exposed `accelerationStructureCaptureReplay`.

All 16 GPU-built acceleration-structure capture/replay cases passed. The other 24 cases require acceleration-structure host commands or opacity micromaps. Shader binding table capture/replay passed 3/3, and the acceleration-structure operations selection passed 48 of 60 with zero failures. The Asahi suite reported 286 passes, two skips and no failures, including a passing acceleration-structure registry test. The lab reported zero GPU faults.

The hardware row covers J813. Assertion-enabled hosted checks and non-M5 hardware follow the contributor's separate validation routes. [Exact-head contributor record](https://github.com/aurora-silicon/mesa/pull/2375)
