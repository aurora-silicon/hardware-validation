# J616c Linux #5687 ISP distortion readback

The author reports that their local `7.3.0-j616c-nixos` kernel on J616c cached the camera module's distortion response, returned 4,376 bytes via the sysfs attribute, and supplied a response Borealis could parse for Vulkan dewarp. This entry records the readback result and its scope.

The trial preceded the read-side synchronization change in exact PR head `ee827f864ed9b6654e9b179024bf33e0dccf5f17`. That revision awaits its own native boot. [Author measurements](https://github.com/aurora-silicon/linux/pull/5687)
