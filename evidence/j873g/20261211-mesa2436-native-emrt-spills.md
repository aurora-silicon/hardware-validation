# J873g Gen10 native eMRT spills on Mesa #2436

The author tested `4d554de2ed59d81a63701beaaa4d7f729a82c24c` on J873g (M6 Mac mini, G18G B1) with Linux `7.3.0-aurora-j873-ave+`. Its measured baseline was `96b34b34a5b48ae334ca98a0091412ae4d3be790`, the candidate's direct parent. The author reports the Asahi suite passed, including the new 2x and 4x spill fixture. [Author hardware report](https://github.com/aurora-silicon/mesa/pull/2436)

In 3,352 non-layered multisample-resolve CTS cases, passing cases rose from 2,489 to 2,732, failures fell from 297 to 54, and 566 stayed unsupported. In the separate 660-case 2x and 4x comparison, passes rose from 545 to 560, failures fell from 25 to 10, and 90 stayed unsupported. The author attributes remaining failures in both sets to RGB565 cases and reported zero regressions or GPU faults.
