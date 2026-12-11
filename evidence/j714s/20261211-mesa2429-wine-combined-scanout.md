# J714s Xwayland scanout with Mesa and Wine changes

The draft Mesa #2429 report describes a J714s M5 Pro trial of an earlier Mesa X11 WSI patch, `05d3506925`, together with the tested Wine precursor for ValveSoftware/wine#389. The draft author reports that the three changed Mesa source files are byte-identical to draft head `9561ec36c021b4e82f242f64df28649444d75c4d`. The trial used a verified xwl3 boot and checked the loaded Vulkan, Wine and D3D12 libraries. [Author hardware report](https://github.com/aurora-silicon/mesa/pull/2429)

GTA V Enhanced ran at 2560 × 1440 on the Very High RT preset. The ABBA arms measured 78.948, 80.475, 80.912 and 79.428 FPS. The author reports a stock average of 79.188 FPS and a combined-candidate average of 80.694 FPS, an increase of 1.90%. All four captures matched, with 47 of 48 direct-scanout samples and no observed GPU faults or thermal clamp. Xwayland fragment engine time reached the profiler's reporting floor in both candidate arms.

This record covers the combined Mesa and Wine trial. The standalone exact-head J714s comparison with production Wine held fixed and the shared X11 path on a second Mac family are pending.
