# J700 compute provisioning for Linux #3704

The contributor tested exact Linux head `35da16ea3c67137e5d56e1db7f4d284d40092767` on J700 (G17P B1), kernel `7.3.0-neo-l3704b+`, boot `31c3df9e-7ac2-4064-b0d3-92519128aca4`, with system Mesa 26.3.0-45.

Vulkan CTS compute returned 13,936 passes and 53,617 unsupported, with zero failures from 67,553 selected cases. All 240 concurrent mixed cases, all eight API smoke cases and all 4,000 selected ray-query cases passed. The ray-query subset grew the pool twice. No uncapped workload lost a device or triggered a GPU recovery. The 120 MiB capped submit returned out of host memory as expected and the 200 MiB capped case passed. The uncapped comparison client completed in every capped trial.

[J700 contributor report](https://github.com/aurora-silicon/linux/pull/3704#issuecomment-7601014106)
