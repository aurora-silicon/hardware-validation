# J813 Mesa #2407 large atomic index regression

The native same-boot comparison used Mesa head `ed14dbc9ea4ce9758c3cc1ce3542b50e7a6ab2ec` and base `1cffecb82c9e110e65f8d47afd29791dfe102619` on J813 (M5, G17G C0). Both arms used release builds with shader caching disabled, 16 KiB pages, and kernel `7.3.0-aurora-j813-mlvnr+`.

The base rejected the targeted Vulkan SSBO atomic shader during pipeline creation. The head produced 256, 256 and 512 at indices 8191, 9000 and 12000, with zero bad returns. Both arms had 638 passes and 161 unsupported across 799 32-bit atomic cases and 5,417 passes and 3,346 unsupported across 8,763 wider Vulkan cases. No CTS failures or GPU recoveries were reported.

[Exact-head J813 report](https://github.com/aurora-silicon/mesa/pull/2407#issuecomment-7609860135)
