# Linux #5649 Bluetooth connectable advertising on J714s

The contributor tested a Boot #11 kernel on J714s (T6050, Mac17,9) with the patch reported as `7033bd3`. LE Read Supported States returned status zero and `0x000000401fffffff`; bits 21 and 38 were set and no new kernel lines were reported. [Contributor report](https://github.com/aurora-silicon/linux/pull/5649)

An earlier unpatched control successfully re-enabled connectable advertising through raw HCI after each peripheral connection and kept two phones connected together. The control demonstrates controller behavior. Native validation of PR head `7e0356ec624dc25eb8644bbbb16815883eaf628d` and of the full bluetoothd path remains pending.
