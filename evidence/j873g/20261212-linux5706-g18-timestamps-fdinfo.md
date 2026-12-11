# J873g G18 hardware timestamps and DRM engine accounting

The contributor tested exact Linux `eab252c553189247817b65889cca30a43ae5e26e` on the J873g Mac mini with G18G B1 and firmware 27.2. Vulkan CTS passed 255 of 287 timestamp cases, 8 of 8 API smoke cases, 12 of 14 synchronization smoke cases and 80 of 82 basic compute pipeline cases. A four-workload rendering comparison was bit exact. The remaining cases were reported as pre-existing skips, with zero failures, GPU faults or recoveries. [Exact-head test report](https://github.com/aurora-silicon/linux/pull/5706)

DRM fdinfo engine time increased monotonically across the three measured engines. Vertex increased from 47,874 to 1,187,156 ns, fragment from 31,457 to 861,084 ns, and compute from 1,449,237 to 13,234,035 ns. The contributor reported a clean kernel log. [Exact-head readiness receipt](https://github.com/aurora-silicon/linux/pull/5706#issuecomment-7632322383)
