# J713 Mesa #2401 callable shader control

J713 ran Fedora 45 release overlays for exact Mesa `5bb8a42080de8c91f351f9d6af98bf3de04a7789` and base `1cffecb82c9e` on kernel `7.3.0-3ab95c81a636`. The 3,137-case Vulkan ray-tracing sweep returned 2,237 passes and 900 unsupported cases in each arm, with zero differences and zero GPU firmware crashes.

The release builds do not exercise the debug assertion. The J700 row remains separate.

[J713 same-head comparison](https://github.com/aurora-silicon/mesa/pull/2401#issuecomment-7608609668)
