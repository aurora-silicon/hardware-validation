# Mesa #2461 loop guard, minmax and multiply-by-zero passes on J873g

The author tested Mesa `112eb19e0acf2971bfcfb0a3ddbe42ec782657c8` on J873g (M6, G18G B1). Vulkan CTS reported 6,537 passes, zero failures and zero GPU faults. The author also reported 291 unit passes with one skip. [Author validation](https://github.com/aurora-silicon/mesa/pull/2461)

Over three alternating A/B rounds, dispatch latency fell from 1.728 to 1.538 ms and the shader went from 72 to 66 instructions. The workload included signed zeros and subnormals. The A/B output matched bit for bit.
