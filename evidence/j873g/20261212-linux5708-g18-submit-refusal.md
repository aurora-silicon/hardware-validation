# J873g G18 submission refusal behavior on Linux #5708

The contributor tested exact Linux `4cb5732d21b59de307ae9d1826f3d9fb4d648c68` on J873g with G18G B1 and firmware 27.2. The kernel advertised the submission-refusal and sparse-tile features. The contributor verified normal asynchronous completion and error-fence behavior for a rejected submission outside the refusal class. The userspace refusal suite passed all six modes with the live kernel capability. [Exact test report](https://github.com/aurora-silicon/linux/pull/5708)

Vulkan CTS passed 8/8 API smoke cases, 12/14 synchronization smoke cases and 80/82 basic compute pipeline cases. The contributor reported that the remaining cases were existing optional-feature skips and recorded zero failures, GPU faults or recoveries. [Exact-head readiness receipt](https://github.com/aurora-silicon/linux/pull/5708#issuecomment-7632770878)
