# J873g Mesa #2452 mixed-format tile padding

The author reports testing Mesa `a19c75268502d80f5f005d3ce989f206c817bc2f` on J873g (Apple M6, G18G B1) with kernel `7.3.0-aurora-j873-ave+`. The four targeted attachment cases passed, up from zero on baseline `ba98b1b5170`. Each of the four broader renderpass attachment groups passed 413 of 700 cases. The report records zero failures and GPU faults. [Author measurements](https://github.com/aurora-silicon/mesa/pull/2452)
