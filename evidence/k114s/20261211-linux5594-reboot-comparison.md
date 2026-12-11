# K114s Linux #5594 reboot comparison

K114s tested exact Linux `445142ae3f6a61468b6e4ea0a32ecf9639d1798a` from cloud-build artifact 16482804116. Five trial reboots had shutdown-to-journal gaps of 19, 23, 23, 23 and 23 seconds. The first four trial-to-trial reboots took 37, 41, 41 and 42 seconds wall time. Two exact base `8b06c2bae9f9` reboots had journal gaps of 142 and 141 seconds. The trial used `aurora_defconfig` and the base used the Edge config.

The final transition from the trial returned to saved `0bb278a539f2` in 43 seconds. GRUB reported success, SELinux was Enforcing and zero units failed. The current default still uses the saved kernel.

[Exact reboot comparison](https://github.com/aurora-silicon/linux/pull/5594#issuecomment-7609386520) · [Initial trial log summary](https://github.com/aurora-silicon/linux/issues/5592#issuecomment-7606163136) · [Saved-default crash report](https://github.com/aurora-silicon/linux/issues/5592#issuecomment-7606483794)
