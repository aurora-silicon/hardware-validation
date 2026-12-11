# Mesa #2470 occupancy retries on J873g

The author tested exact Mesa `bae7f1e1e6a8c56b4adcddb06c542405c503db87` on J873g (M6, G18G B1). In six alternating rounds of the high-pressure fragment workload, the register count fell from 149 to 141, resident threads rose from 640 to 704, and frame time fell from 3.893 to 3.708 ms with pixel-exact output. The 64-iteration spilling compute workload remained bit-exact and measured 13.920 versus 13.914 ms.

The selected Vulkan CTS groups reported 1,861 passes with zero failures or GPU faults. They covered API smoke, loops, compute, and SSBO and UBO layouts. [Author validation](https://github.com/aurora-silicon/mesa/pull/2470)
