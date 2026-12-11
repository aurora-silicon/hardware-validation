# Linux #5725 per-command input synchronization on J873g

The author booted exact Linux `477d1320799c5ccb0c5bbcea9e7da1079c3c5022` on J873g (M6, G18G B1). The DRM query advertised per-command input synchronization and left exact prior barriers disabled.

The reported Vulkan CTS groups passed 1,075 cases with zero failures or GPU faults, including 955 timeline semaphore cases. The live run also covered binary semaphores, synchronization smoke and basic compute. The author removed the trial and restored the saved default. [Author validation](https://github.com/aurora-silicon/linux/pull/5725)
