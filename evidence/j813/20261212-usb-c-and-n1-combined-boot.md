# J813 USB-C interrupts and N1 PCIe on a combined kernel

The contributor tested a J813 on `7.3.0-1-59-j813core-ARCH` with both device tree changes present. The reports identify the running kernel by its release string. The exact kernel commit, Aura and stub versions were not supplied. These results do not establish a boot at either current PR head.

## USB-C

The [Linux #5651 boot report](https://github.com/aurora-silicon/linux/pull/5651#issuecomment-7643343318) shows the attached controller delivering the three named interrupts. The idle port registered its three interrupts and recorded sleep and wake events. Both USB-C controllers reached runtime suspend. MagSafe continued polling and stayed active. Physical attach, negotiation, detach and resume on each port remain to be tested.

## N1

The [Linux #5653 boot report](https://github.com/aurora-silicon/linux/pull/5653#issuecomment-7644128726) confirms the live four-entry map. The PCIe root port and endpoint joined the same IOMMU group without the requester-zero translation error. The Wi-Fi interface associated at 5 GHz and the Bluetooth controller powered on.

Neither report covers J815. Existing board-wide feature ratings are unchanged.
