# J716c consolidated Mesa performance and synchronization results

The contributor reports running a combined Borealis stack on J716c (M5 Max) containing the changes in Mesa #2377, #2378, #2379 and #2380. The same reported 1080p High Cyberpunk 2077 measurement was 67.39 FPS warm, with 55.05 FPS minimum and 83.06 FPS maximum. It produced zero single-frame visual artifacts and zero GPU faults. The #2379 report also records 19,204/19,204 passing Vulkan CTS query, timestamp and timeline cases on the consolidated stack.

This is one combined observation. The native results in the PRs do not identify a standalone build at any of the four individual heads. The #2378–#2380 reports leave standalone J716c and M1–M4 checks open. The #2377 report leaves standalone J716c coverage open.

[Mesa #2377](https://github.com/aurora-silicon/mesa/pull/2377) · [Mesa #2378](https://github.com/aurora-silicon/mesa/pull/2378) · [Mesa #2379](https://github.com/aurora-silicon/mesa/pull/2379) · [Mesa #2380](https://github.com/aurora-silicon/mesa/pull/2380)

## Additional reports using the consolidated stack

Mesa #2381, #2382, #2383, #2384 and #2385 cite the same 67.39 FPS warm default run. The #2381 and #2382 reports also describe robustness CTS coverage without per-case totals. For #2385, the contributor tested both default composited presentation and opt-in linear direct scanout on that stack and observed the expected linear selection in the opt-in arm, with no reported faults or artifacts. The individual-head native qualification remains open.

[Mesa #2381](https://github.com/aurora-silicon/mesa/pull/2381) · [Mesa #2382](https://github.com/aurora-silicon/mesa/pull/2382) · [Mesa #2383](https://github.com/aurora-silicon/mesa/pull/2383) · [Mesa #2384](https://github.com/aurora-silicon/mesa/pull/2384) · [Mesa #2385](https://github.com/aurora-silicon/mesa/pull/2385)
