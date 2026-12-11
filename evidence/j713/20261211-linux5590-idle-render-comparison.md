# J713 idle render-memory comparison for Linux #5590

The contributor tested `626189ddc2993890e0154bd506e7691954cda523` on top of Linux #5575 in one J713 boot using Borealis. The test measured whole-system GPU memory and rendering time.

After the first bursts, GPU memory stood 662 MiB above its starting value on the default build and 272 MiB above it on the candidate. Repeated post-idle bursts of 100 renders took 69–71 ms on the default and 76–78 ms on the candidate. Pixels matched in all reported runs, with no GPU faults or quarantined slots. The memory benefit and measured render-time cost are both part of the result.

[J713 contributor report](https://github.com/aurora-silicon/linux/pull/5590) · [Independent review](https://github.com/aurora-silicon/linux/pull/5590#pullrequestreview-6291093212)
