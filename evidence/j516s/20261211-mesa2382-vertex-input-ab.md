# J516s vertex-input comparison for Mesa #2382

The operator compared exact Mesa `eceaf5816e7dc13ee81b25f2cf379edd4213b63e` with base `5c2cb66c71cd` on J516s (M3 Pro, G15S), using stock drm/asahi on Linux `7.3.0-m9305301a4961` and the shader cache disabled.

Each arm recorded 46,977 passes and 22,472 unsupported cases from the same 69,449 Vulkan CTS cases. The comparison covered vertex input, vertex-buffer robustness and additional CTS coverage. The results had no changed statuses, pipeline refusals, GPU faults or recoveries.

[J516s operator report](https://github.com/aurora-silicon/mesa/pull/2382#issuecomment-7603242376)
