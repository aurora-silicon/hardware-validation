# J616s Mesa #2407 large atomic indices

J616s on kernel `7.3.0-m4.273` ran exact Mesa `ed14dbc9ea4ce9758c3cc1ce3542b50e7a6ab2ec`. The Vulkan check returned the expected sums and values for large constant atomic indices. The 799-case 32-bit atomic CTS list returned 638 passes and 161 unsupported cases in both arms, with zero differences. The contributor reported zero GPU recoveries.

[Contributor hardware and CTS results](https://github.com/aurora-silicon/mesa/pull/2407)
