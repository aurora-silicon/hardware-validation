# Mesa #2163 shader compilation and fragment pipeline cache on J616s

The PR author measured Mesa `29a314e3118236dbb920d82bc57bbae93d0ac0f2` on a J616s MacBook Pro (M4 Pro, kernel 7.3.0-m4.267). Across three interleaved rounds of five real compute shaders, total compilation time fell from 77,559 to 75,999 ms. Peak VmHWM fell from 1,273.5 to 1,215.0 MB, and end-of-run RSS fell from 1,123.6 to 699.0 MB. These figures cover the four changes together.

Across 16 depth, stencil, and alpha-to-coverage variants of a fragment shader without discard, median pipeline creation fell from 4.67 to 2.60 ms over three rounds. The Vulkan pipeline cache fell from 53,004 to 28,300 bytes. The author reported 529 passing Asahi and Vulkan tests, three skipped and zero failures, including the fragment cache fixture. Gallium texture tests passed 3/3 and dEQP-GLES3 passed 392/392, with zero GPU recoveries. [Reported measurements and methodology](https://github.com/aurora-silicon/mesa/pull/2163)

The measurements apply to `29a314e31182`. The subsequent `1278e671f1cf` report covers portable host tests. Native measurements at that revised head are pending.
