# J313 silent TDM idle check for Linux #5625

The contributor used out-of-tree TAS2770 and macaudio modules built from `12bb360133dcbbe10c7326dfc608df84bf4abe97` against stock `7.3.0-11-1-ARCH`. All four PCM substreams stayed closed throughout the test.

Both amplifiers reported the expected TDM idle mode at initial bind, after a silent card rebind and after s2idle. The sampled mixer controls were unchanged. The contributor reported zero new kernel audio errors, restored the stock modules, and observed zero failed units. The J293 pulldown-variant hardware check remains open.

[Exact silent J313 hardware report](https://github.com/aurora-silicon/linux/pull/5625)
