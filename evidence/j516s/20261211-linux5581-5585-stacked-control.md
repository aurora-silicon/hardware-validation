# J516s Linux #5581 and #5585 stacked controls

The J516s operator booted `7.3.0-s3stack17`, based on Linux `8b06c2bae9f9` with Linux #5585 `d4b3ceeff9b0` and #5581 `f9363e822191`. The Vulkan and GPU smoke checks reported zero GPU faults. The machine completed 3/3 s2idle and 3/3 deep cycles with 3840×2160 HDMI active.

- Linux #5581: the synchronization group passed 24 supported cases out of 29 listed. This test covers scheduler-path and sleep smoke. The LOW-queue starvation A/B belongs to an earlier stack. [Operator report](https://github.com/aurora-silicon/linux/pull/5581#issuecomment-7606698290)
- Linux #5585: the Dell display behind the PS190 repeater stayed lit in 12/12 samples. Both base and candidate made six Type 0 authentication attempts in 60 seconds and enabled encryption zero times. This row checks the unchanged attempt behavior on this setup. The positive authentication row is on J616s. [Operator report](https://github.com/aurora-silicon/linux/pull/5585#issuecomment-7606696231)
