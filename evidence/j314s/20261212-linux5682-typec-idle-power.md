# J314s Type-C idle-power trial for Linux #5682

The author used one kernel build, `5acb8016ec0998a1521364b34dd3327609dfb2d5`, for one baseline and one patched-DTB boot. The changed crossbar driver and DTSI blobs match draft head `32ffe13b130b7416b99e073b7525585aea1f1e45`. With the three Type-C ports unplugged, all nine associated USB, PCIe and common domains read on with the baseline tree and off with the patched tree. The fourth port and the USB always-on domains stayed on.

The reported screen-off idle system power averaged 2.587 W and 2.540 W across the two boots. The patched boot completed three suspend-to-idle cycles and returned all nine domains to off after each wake. Wi-Fi returned and passed 20/20 pings after each wake, and the reporter saw no ATC, USB, genpd or dwc3 errors. Both boots logged a Wi-Fi reauthentication after wake.

The trial used a single boot per arm on J314s. Plugged-device behavior, USB-C charging, external display, deep sleep and the other affected boards await testing. [Author measurements and scope](https://github.com/aurora-silicon/linux/pull/5682)
