# Mesa #2218 J714s render-pack comparison

On J714s (M5 Pro, G17S B1, HAL300), kernel `7.3.0-m5-fast`, the contributor compared Mesa `c49c6bb21861ecbeace83e0f1e438b6d220f2582` with parent `469f330a3e5e` using Vulkan CTS 1.4.7.1 and the shader cache disabled.

Each arm covered 373,889 unique selected render-pass, pipeline and dynamic-rendering cases. Each had 228,386 passes, 145,503 unsupported cases, no failures, and no status differences between arms. The contributor reports zero kernel log lines.

Using the same libraries on one boot in GTA V Enhanced at 2560 × 1440 with ray tracing, the two onscreen runs per arm averaged 76.84 FPS on the parent and 77.48 FPS on the candidate. Three headless runs per arm averaged 79.80 and 79.85 FPS. The onscreen difference was similar to the spread between baseline runs. The contributor reports zero GPU faults.

[CTS measurements](https://github.com/aurora-silicon/mesa/pull/2218#issuecomment-7543540539) · [Performance measurements](https://github.com/aurora-silicon/mesa/pull/2218)
