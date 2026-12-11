# K114s Linux #5594 reboot comparison

K114s tested exact draft Linux `445142ae3f6a61468b6e4ea0a32ecf9639d1798a` from cloud-build artifact 16482804116. Four trial-to-trial reboots had shutdown-to-journal gaps of 19, 23, 23 and 23 seconds and wall times of 37, 41, 41 and 42 seconds. The earlier saved-default comparison recorded journal gaps of 138–143 seconds.

The final transition from the trial returned to saved `0bb278a539f2` in 43 seconds. GRUB reported success, SELinux was Enforcing and zero units failed. The current default still uses the saved kernel.

[Exact reboot comparison](https://github.com/aurora-silicon/linux/issues/5592#issuecomment-7606163136) · [Saved-default crash report](https://github.com/aurora-silicon/linux/issues/5592#issuecomment-7606483794) · [Draft Linux change](https://github.com/aurora-silicon/linux/pull/5594)
