# J873g Mesa #2410 multisample MRT clears

The contributor compared Mesa `fb8ab572652e` with exact head `bc4c86995c1d7caafcfafd02e8f9ecd6b9b71d5d` across 40 Vulkan CTS groups on one J873g boot of `7.3.0-aurora-j873-ave+`. Passes rose from 9,696 to 9,736, failures fell from 62 to 22, and background or packer refusals fell from 182 to 22. The owner reported zero regressions and zero GPU faults.

The dynamic-rendering local-read groups passed 73/73 for primary command buffers and 67/67 for graphics pipeline libraries. The wider run had 22 remaining failures.

[Exact-head hardware report](https://github.com/aurora-silicon/mesa/pull/2410)
