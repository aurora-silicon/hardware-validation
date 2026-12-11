# J714s exact Mesa #2429 Xwayland scanout comparison

The author tested candidate `9561ec36c021b4e82f242f64df28649444d75c4d` against its parent `7229875d7df3ce75eed08b51cc1fd79b5fcf3258` on J714s (M5 Pro, G17S). Both arms used one `7.3.0-m5-fast` boot, the same xwl3 and Wine `feb2fc2969`, stock D3D12 and the intended mapped Vulkan library. [J714s hardware report](https://github.com/aurora-silicon/mesa/pull/2429#issuecomment-7617540197)

At 2560 × 1440 Very High with RT in GTA V Enhanced, the Xwayland toplevel buffers switched from `APPLE_GPU_TILED_COMPRESSED` to `LINEAR`. Game-owned direct scanout rose from 0 of 48 samples to 47 of 48. Both arms observed 279 successful probes across three rotating toplevel buffers. The Vulkan children advertised a window tranche with `APPLE_INTERCHANGE` and a screen tranche with `LINEAR`. Child pixmap naming returned `BadMatch`, so the observed modifier is for the toplevel.

The five-pass mean was 80.831 FPS for the parent and 81.726 for the head, up 1.11% in this pair. Both arms produced clean frames and reported zero GPU faults, game failures or thermal clamp. The earlier [combined Mesa and Wine trial](20261211-mesa2429-wine-combined-scanout.md) used different software revisions.
