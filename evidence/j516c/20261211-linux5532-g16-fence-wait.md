# J516c Linux #5532 G16 fence-wait check

The M3 Max contributor reported exact Linux #5532 `447ee0ae7fab56dca75313e9aa2e80d107ec3bb3` on a firmware 27.2 integration kernel with #4168 and #5601. Vulkan benchmarks passed 9/9 bit-exact. The run recorded 32,726 GPU jobs with zero recoveries and zero kernel fault lines.

The reported median single-dispatch submit-and-fence round trip was 153.16 µs unpinned and 132.04 µs pinned to a performance core. Both measurements used the candidate integration kernel.

[J516c contributor hardware report](https://github.com/aurora-silicon/linux/pull/5532)
