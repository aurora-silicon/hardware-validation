# J873g layered single-sample mixed-format MRT on Mesa #2434

The author tested `c5c523625094a67f3bc27cc23e06ea45499ca24e` against its direct parent `96b34b34a5b48ae334ca98a0091412ae4d3be790` on J873g (M6 Mac mini, G18G B1) with kernel `7.3.0-aurora-j873-ave+`. All five core Asahi suites passed, including the layered mixed-format background fixture. [Author hardware report](https://github.com/aurora-silicon/mesa/pull/2434)

The dynamic-rendering unused-attachments CTS shard rose from 1,484 to 2,060 passing cases out of 2,060. On the separate single-sample multiview shard, both arms had 787 passes and three unsupported cases. The author reported zero regressions and zero GPU faults across these comparisons.
