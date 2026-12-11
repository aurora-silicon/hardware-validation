# J713 idle render-memory comparison for Linux #5590

The contributor tested `626189ddc2993890e0154bd506e7691954cda523` on top of Linux #5575 in one J713 boot using Borealis. The test measured whole-system GPU memory and rendering time.

After the first bursts, GPU memory stood 662 MiB above its starting value on the default build and 272 MiB above it on the candidate. Repeated post-idle bursts of 100 renders took 69–71 ms on the default and 76–78 ms on the candidate. Pixels matched in all reported runs, with no GPU faults or quarantined slots. The memory benefit and measured render-time cost are both part of the result.

The follow-up on the same head measured the first two frames after idle at 9.7–10.2 ms with the change and 4.6–4.8 ms on baseline. Renders 51–75 took 25–39 ms with the change and 16.6 ms on baseline. Outside the regrowth windows, both builds took 16.6 ms per 25 renders. The owner traced the delay to allocation regrowth during submit.

[J713 contributor report](https://github.com/aurora-silicon/linux/pull/5590) · [Follow-up timing](https://github.com/aurora-silicon/linux/pull/5590#issuecomment-7608001963) · [Independent review](https://github.com/aurora-silicon/linux/pull/5590#pullrequestreview-6291093212)

## Revised head

At `3ffc9360596be2ea310c8302126037aae075737d`, J713 retained 201–226 MiB above the starting level after idle, compared with 533–559 MiB on the default. The first two frames after idle took 4.7–4.8 ms against 4.6–4.8 ms. The first 25 renders took 21–28 ms against 21–24 ms. The owner reported matching pixels, zero GPU faults and no quarantined slots. The same-head follow-up passed two deep-sleep cycles. Rendered pixels still matched after wake, and idle programs continued to release memory.

[Revised-head measurements](https://github.com/aurora-silicon/linux/pull/5590) · [J713 deep-sleep follow-up](https://github.com/aurora-silicon/linux/pull/5590#issuecomment-7610802253) · [Linux landing](https://github.com/aurora-silicon/linux/commit/9f608c99abcc730f707c15ada9e59c1ad7a304ed)
