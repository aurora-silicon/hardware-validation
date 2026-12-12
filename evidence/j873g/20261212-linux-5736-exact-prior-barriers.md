# J873g exact-prior barrier trial

The contributor booted exact Linux `801395df6505123567d3a31ef29ed5feaf8530bc` on a Mac mini M6 (J873g, G18G B1) in a guarded one-shot trial. DRM GET_PARAMS reported the exact-prior feature bit. An empty synchronization-only submission succeeded without changing the accepted command counts. Four render/compute ioctl checks rejected future VDM and CDM ordinals with EINVAL. [Author hardware report](https://github.com/aurora-silicon/linux/pull/5736)

With assert-enabled Borealis from exact Mesa #2480 `157714633b59a1b2e4e427826dbf610581d77055` and the shader cache disabled, 237 Vulkan CTS cases passed across API smoke, synchronization, graphics timestamps and basic compute. Four cases were unsupported. The contributor reported zero failures, assertions or GPU faults, cleaned the trial files and verified the saved default and render node after reboot.

## Combined trial after Linux #5734 landed

The [repeat trial](https://github.com/aurora-silicon/linux/pull/5736#issuecomment-7640520112) booted Linux `024cfcc2eedf14cb35464ea98d55663ef3b4b980` on J873g. The feature mask `0x01f139a1c0085c03` includes all four bits for exact priors (12), fragment barriers (14), ordered fragment barriers (44) and ordered partial renders (45). The empty synchronization submission succeeded. All four future-prior checks returned EINVAL.

With assert-enabled Mesa `2bf711763bcf7801f556d102b367c635b9724ad1` and the shader cache off, all 100 executed Vulkan CTS cases passed. API smoke contributed 8 passes, synchronization smoke 12 and basic compute 80. Four further cases were unsupported. The owner reported no GPU faults and restored the saved kernel. This repeat covers G18G only.
