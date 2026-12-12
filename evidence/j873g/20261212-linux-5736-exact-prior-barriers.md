# J873g exact-prior barrier trial

The contributor booted exact Linux `801395df6505123567d3a31ef29ed5feaf8530bc` on a Mac mini M6 (J873g, G18G B1) in a guarded one-shot trial. DRM GET_PARAMS reported the exact-prior feature bit. An empty synchronization-only submission succeeded without changing the accepted command counts. Four render/compute ioctl checks rejected future VDM and CDM ordinals with EINVAL. [Author hardware report](https://github.com/aurora-silicon/linux/pull/5736)

With assert-enabled Borealis from exact Mesa #2480 `157714633b59a1b2e4e427826dbf610581d77055` and the shader cache disabled, 237 Vulkan CTS cases passed across API smoke, synchronization, graphics timestamps and basic compute. Four cases were unsupported. The contributor reported zero failures, assertions or GPU faults, cleaned the trial files and verified the saved default and render node after reboot.
