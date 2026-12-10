# J700 CTS comparison for Mesa #2381

The contributor compared Mesa base `5c2cb66c71cd` with exact candidate `91894e088064c9b41232498292a10a693a6e8e79` on J700 (G17P B1) on the same Linux `7.3.0-neo-stk1+` boot `190ee37b-4c5d-43fb-9806-7e2dd0c41eff`. Both arms ran after four deep suspend cycles and selected the same Vulkan robustness, SSBO, UBO, vertex-input and API smoke cases with shader cache disabled.

Each arm returned 140,550 passes and 21,670 unsupported from 162,220 cases. There were zero failures, changed statuses, crashes, timeouts, GPU faults or recoveries. The correctness sweep took 509 seconds on base and 525 seconds on the candidate.

[J700 contributor report](https://github.com/aurora-silicon/mesa/pull/2381#issuecomment-7602828999)
