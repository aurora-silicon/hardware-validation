# Mesa #2460 forward-merge and guarded selected-load passes on J873g

The author tested Mesa `3488c92c7c9597e73413c5732128592e7e7f819b` on J873g (M6, G18G B1). Vulkan CTS reported 1,045 passes, zero failures and zero GPU faults. The author also reported 291 unit passes with one skip. [Author validation](https://github.com/aurora-silicon/mesa/pull/2460)

Over three alternating A/B rounds, dispatch latency fell from 1.544 to 1.423 ms and the shader went from 36 to 34 instructions. The A/B output matched bit for bit.
