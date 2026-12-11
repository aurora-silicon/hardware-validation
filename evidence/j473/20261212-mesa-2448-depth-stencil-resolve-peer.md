# Mesa #2448 depth and stencil resolve peer on J473

J473 (M2, G14G B0) ran kernel `7.3.0-a83e69cc592b-48509991698.1-aurora-edge`. The operator compared exact Mesa `ce8abbe84bb1d41c0877adc66420d3d009a29710` with control `4c4d605e5b206d0837dfe10a8d7679399ecc8335` using Fedora 45 Borealis per-process overlays. `vulkaninfo --summary` confirmed the loaded build in each arm. Both arms produced the same results with zero failures, new kernel log lines or GPU faults. [Native receipt](https://github.com/aurora-silicon/mesa/pull/2448#issuecomment-7634489214)

| Suite | Passed | Not supported |
| --- | ---: | ---: |
| Render pass depth and stencil resolve | 4,295 | 13,822 |
| Dynamic rendering depth and stencil resolve | 424 | 1,238 |
| Fragment operations | 116 | 35 |
| Maintenance7 API | 4 | 0 |
| Separate depth and stencil access | 0 | 81 |
