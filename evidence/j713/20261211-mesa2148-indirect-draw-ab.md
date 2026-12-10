# J713 Vulkan and GL comparisons for Mesa #2148

The operator compared Mesa candidate `70e0ad6b39ee4102105824bff841b5294883b524` with base `c5519c9e0690` on J713 (M4 MacBook Air, G16G).

The broad comparison recorded identical outcomes for all 86,106 Vulkan and GL/GLES cases, including the same non-passing outcomes. A separate targeted comparison on the same candidate and base recorded 4,045 passes and 366 unsupported from 4,411 indirect-draw and robustness cases, with zero changed statuses, failures, crashes or device losses. A purpose-built single multi-draw crossing a 64 KiB chunk was outside the targeted test.

[Broad comparison](https://github.com/aurora-silicon/mesa/pull/2148#issuecomment-7603706703) · [Targeted indirect-draw comparison](https://github.com/aurora-silicon/mesa/pull/2148#issuecomment-7586953332)
