# Mesa #2205 depth-load non-regression on J700

J700 (A18 Pro, G17P B1) ran Linux `7.3.0-864126f1e305-48356847381.1-aurora-edge`. The operator compared exact Mesa `b1f18368cb0f9e38da222eb63324848b75fa2958` with `4c4d605e5b206d0837dfe10a8d7679399ecc8335` using Fedora 45 Borealis per-process overlays and verified the loaded build for each arm.

Both arms passed 240 basic dynamic-rendering cases, 210 depth/stencil clear cases, 424 dynamic-rendering resolve cases and 4,295 renderpass2 resolve cases. There were 5,169 passes per arm with zero failures, warnings or GPU faults. This comparison covers the non-regression path. Active depth-clear behavior on G17C remains open. [Native receipt](https://github.com/aurora-silicon/mesa/pull/2205#issuecomment-7636121816)
