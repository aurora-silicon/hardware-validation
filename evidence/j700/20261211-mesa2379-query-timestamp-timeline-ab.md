# J700 CTS comparison for Mesa #2379

The contributor ran a J700 (G17P B1) Vulkan CTS comparison of the candidate `c94302350a7e381a49ba73f290e0d26cf274aa01` against its parent `6968f3bfcf89` (Mesa #2378). Both arms used `deqp-vk` 1.4.7.1 with shader cache disabled on Linux `7.3.0-neo-stk1+`, boot `190ee37b-4c5d-43fb-9806-7e2dd0c41eff`. The shared kernel kit stacked Linux #5554, #5547, #5558, #5550, #5563 and #5565 on `b60eced5cbdf`.

The selection covered 23,106 query-pool, pipeline timestamp and timeline semaphore cases. Each arm passed 23,086 with 20 unsupported. No case changed status, and neither arm recorded a failure, crash or timeout. Kernel logs recorded zero GPU faults, recoveries and firmware crashes during the two runs. The result applies to this candidate and base pair.

[J700 contributor report](https://github.com/aurora-silicon/mesa/pull/2379#issuecomment-7602122580)
