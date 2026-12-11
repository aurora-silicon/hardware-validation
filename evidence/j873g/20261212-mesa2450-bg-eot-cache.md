# J873g Mesa #2450 background and end-of-tile cache measurements

The author reports a J873g (Apple M6, T8152, G18G B1) A/B on kernel `7.3.0-aurora-j873-ave+`, with Mesa `ba98b1b5170` as the baseline and exact PR head `23aac7e6a3daccd583bdb5fcf093b91a9e58b1b3` as the candidate. Pixel checks passed for clear, recolor, load preservation, distinct view isolation, two render targets, and 4x MSAA resolve.

Across 2,000 command buffers, single-target recording time fell from 3.95 to 3.43 microseconds per pass. Across 2,000 repeated passes in one command buffer, it fell from 16.21 to 15.35 microseconds per pass. The author reports 1,731 CTS passes across the eight listed groups, with zero failures or GPU faults. [Author measurements](https://github.com/aurora-silicon/mesa/pull/2450)
