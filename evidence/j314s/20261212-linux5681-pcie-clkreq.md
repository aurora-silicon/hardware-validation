# J314s PCIe CLKREQ# trial for Linux #5681

The author used the same kernel build, `79f189d7`, for one baseline boot and one patched-DTB boot. The loaded patched tree adds `supports-clkreq` on the Wi-Fi and SDXC root ports. The author reports that both root ports and their endpoints showed enabled PCI PM and ASPM L1.1/L1.2 on the patched boot.

With the display off, the reported mean system power fell from 2.567 W to 2.229 W. Battery measurements agreed within 0.002 W on the difference. With the patch loaded, L1.2 stayed enabled across three suspend-to-idle cycles. Each Wi-Fi check returned 20/20 pings, and the reporter saw no PCIe AER errors or link-down events. The Wi-Fi connection reauthenticated after each wake within about six seconds. The baseline did not include a matching suspend run. The reported test read the L1.2 enable bits. [Author measurements and scope](https://github.com/aurora-silicon/linux/pull/5681)
