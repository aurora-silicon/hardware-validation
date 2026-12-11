# J414s PCIe regression control with the earlier Linux #1998 driver changes

On J414s (M2 Pro, T6020) with firmware 27.2, candidate `7.3.0+ #4` carried the `pcie-apple.c` and `gpio-macsmc.c` changes from Linux #1998 at `ace53941c515` on base `9d47520eabae`. The stock J414s device tree has no `card-detect-gpios` for the reader. [J414s hardware report](https://github.com/aurora-silicon/linux/pull/1998#issuecomment-7340443317)

The SMC GPIO controller, both root ports, Wi-Fi/Bluetooth and the GL9755 reader enumerated as on the baseline. All remained present after one platform-mode s2idle PM test cycle. The report records zero failed units and zero new kernel errors. This is an earlier shared-driver control.
