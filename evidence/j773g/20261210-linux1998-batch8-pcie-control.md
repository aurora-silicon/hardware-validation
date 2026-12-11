# J773g PCIe regression control with the earlier Linux #1998 revision

The reported `7.3.0-j773g-batch8` trial on J773g (M4 Mac mini, T8132) combined nine PR revisions on `ab23532cf4db`, including Linux #1998 through `27e178b21712`. The source lists the full set of revisions. [J773g hardware report](https://github.com/aurora-silicon/linux/pull/1998#issuecomment-7572940776)

Compared with the operator's main-plus control, PCIe enumeration and PCIe boot and sleep behavior were unchanged. Wi-Fi/Bluetooth, wired Ethernet, the Thunderbolt eGPU and dock-attached NVMe were present, with zero new `pcie-apple` errors. This is a control on the combined kernel and an earlier #1998 revision. J604 SD card-detect remained outside its scope.
