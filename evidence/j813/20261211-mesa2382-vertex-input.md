# J813 vertex input verification for Mesa #2382

The contributor reports a standalone release build of Mesa `eceaf5816e7dc13ee81b25f2cf379edd4213b63e` on J813 (M5 MacBook Air, G17G C0), running kernel `7.3.0-aurora-j813-avd+`.

All 26,800 supported Vulkan CTS cases passed across API smoke, vertex-access robustness, robustness2 vertex binding and both monolithic and fast-linked pipeline vertex-input groups. The selection also recorded 264 unsupported cases. All 287 executed Asahi tests passed and one was skipped. The contributor reported zero GPU faults.

[J813 contributor report](https://github.com/aurora-silicon/mesa/pull/2382#issuecomment-7602446857)
