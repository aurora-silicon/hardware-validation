# J704 Windows boot with the Aura #761 replacement

The contributor reports a J704 M5 MacBook Pro boot with Aura #761 head `74c99aaed81e5121562c3c2d7e1f67f69964751a` in an image that also carried #757, #759 and #760. Windows 11 ARM64 build 26300 booted from internal NVMe with nine CPUs. The MTP keyboard and trackpad and both non-proxy xHCI controllers started. The system ran two minutes of CPU load, idled for ten minutes and restarted cleanly on a Windows request, with no reported bugcheck or WHEA error.

The contributor reports all seven #761 paths were byte-identical to the head in the image. The report discloses a local early-boot relocation outside those seven paths. Peripheral input during this unattended run was outside its scope. The earlier hands-on keyboard, trackpad and USB key exercises were separate launches.

[J704 contributor report](https://github.com/aurora-silicon/aura/pull/761#issuecomment-7601899164)
