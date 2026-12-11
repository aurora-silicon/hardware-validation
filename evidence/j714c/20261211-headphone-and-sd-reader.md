# J714c headphone and SD reader observations

- Linux #2277. A contributor reported working headphone playback with
  the J714c sound card configured as J714s. The receipt does not identify
  the booted kernel commit or DTB. [Headphone report](https://github.com/aurora-silicon/linux/pull/2277#issuecomment-7614360017)
- Linux #2291. A contributor reported that the GL9755 enumerated before
  and after deep sleep, and read a high-speed SDHC card at 23 MB/s. The
  card was locked for writes. The test used the NixOS Aurora kernel pin
  with the SD-reader change applied. The receipt does not identify the
  exact PR head. [SD reader report](https://github.com/aurora-silicon/linux/pull/2291#issuecomment-7614350151)
