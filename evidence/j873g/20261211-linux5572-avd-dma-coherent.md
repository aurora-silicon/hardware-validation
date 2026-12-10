# J873g AVD frame readback with coherent DMA

The author reports a standalone J873g M6 boot at Linux `82af6b9ade9b7f66fc914d8d3b73ed451fac1765` with the AVD `dma-coherent` property present. Eight H.264, HEVC Main, VP9 and AV1 clips at 1080p30 and 4K60 matched the software reference for 900/900 NV12 frames under four 32 MiB cache-dirtying processes, and 900/900 frames at idle. The author observed zero AVD or DART faults.

In the quiet 4K60 runs, H.264 readback went from 267.70 to 312.07 fps, HEVC from 503.91 to 519.55 fps, VP9 from 120.20 to 138.62 fps, and AV1 from 264.01 to 328.18 fps. The reported 25 MiB V4L2 MMAP read increased from 8,597.8 to 10,751.9 MB/s. The scope is NV12 on J873g. P010 and the other T8152 boards remain untested by this report.

The follow-up `45839a416b96c4b44f1a6ed3c9a7b22465e93cd3` changed only the binding schema. The T8152 peripherals DTS blob is identical, and the author reports a byte-identical J873g DTB. The original measurement above used `82af6b9ade9b`.

[Linux #5572 author report](https://github.com/aurora-silicon/linux/pull/5572) · [Binding follow-up and DTB comparison](https://github.com/aurora-silicon/linux/pull/5572#issuecomment-7601129504)

The contributor subsequently posted a hardware verification at `45839a416b96c4b44f1a6ed3c9a7b22465e93cd3`. The follow-up reports the same bit-exact 900/900 frames under cache pressure and 900/900 at idle, with the same throughput figures and zero AVD or DART faults.

[J873g verification at the binding-only head](https://github.com/aurora-silicon/linux/pull/5572#issuecomment-7603472902)
