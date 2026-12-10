# Mesa #2218 J700 render-pack comparison

On J700 (MacBook Neo, G17P B1), Vulkan CTS 1.4.7.1 compared Mesa `c49c6bb21861ecbeace83e0f1e438b6d220f2582` against parent `469f330a3e5e` with the shader cache disabled. Each arm ran 87,796 cases and recorded 45,275 passes, 42,519 unsupported cases and two failures. The two multisample-storage cases were intermittent on both arms.

[Exact-head A/B report](https://github.com/aurora-silicon/mesa/pull/2218#issuecomment-7542430390)
