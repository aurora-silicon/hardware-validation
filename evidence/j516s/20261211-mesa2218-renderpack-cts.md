# Mesa #2218 J516s render-pack comparison

On J516s (M3 Pro, G15S B1), Vulkan CTS 1.4.7.1 compared Mesa `c49c6bb21861ecbeace83e0f1e438b6d220f2582` against parent `469f330a3e5e` with the shader cache disabled. The contributor reports 368,766 cases per arm and no regressions. Both arms had 52 existing multisample attachment failures, and 18 multisample-storage cases varied in both directions. The report records zero kernel log lines.

[Exact-head A/B report](https://github.com/aurora-silicon/mesa/pull/2218#issuecomment-7542622926)
