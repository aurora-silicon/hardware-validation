# J700 GPU startup on firmware 27.2

The [Linux #5742](https://github.com/aurora-silicon/linux/pull/5742) trial used kernel `7.3.0-ngpu` at `346f9f87edf54e464494cba92e0b47b7c5a00bab` from [build 48910095464](https://github.com/aurora-silicon/cloud-build/actions/runs/48910095464). This MacBook Neo (J700, T8140) reported OS and system firmware 27.2. The temporary diagnostic device tree omitted AVE.

GPU startup failed. The primary and secondary initialization data were acknowledged at 1.938247 and 1.938484 seconds. The GPU coprocessor crashed after both acknowledgments and startup returned EIO while opening records. Vulkan enumerated only the CPU renderer llvmpipe. The smoke run provides no accelerated GPU score or stability result.

The display coprocessor also crashed and the DRM display bind failed with error −19 on this kernel. Zero failed system services did not establish functioning graphics. The [internal display pass](20261212-linux-5741-internal-display.md) applies to a separate boot. This diagnostic failure leaves the default-install ratings unchanged.
