# J773g silent amp-control verification for Linux #3385

The contributor booted J773g (M4 Mac mini) with Linux `7.3.0-j773g-main6s`, boot `87f6180c`. The production-command-line trial carried exact Linux #3385 `0824d6377dd65a3b1e270b6345ea65ac02946ed7` with Linux #5189, #5568 and #5569 on main `dc9524c6`.

In the silent check, the speaker gain ceiling matched the live device-tree configuration at boot and after s2idle. No PCM was opened and no error lines were reported. The operator repeated the check on the same boot after correcting device-tree traversal and a log expectation in the original harness.

[J773g contributor report](https://github.com/aurora-silicon/linux/pull/3385#issuecomment-7603487660)
