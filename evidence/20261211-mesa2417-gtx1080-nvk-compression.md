# GeForce GTX 1080 NVK compression on Mesa #2417

The contributor reported running Arch x86-64 with Mesa `6a49116bc9a72b082bdf9babd413b0b683716e78` on a Lenovo Yoga with a GeForce GTX 1080 attached over USB4. The paired Nouveau 1.4.4 kernel resolves to `7a30a9f6166c2e61ab908ad49507f842fb18cc8b`, the published head of draft Linux #5614.

The contributor reported identical 1080p framebuffer SHA-256 checksums across active compression, disabled compression, and kernel fallback. The active arm recorded nine compressed mappings and the disabled and fallback arms recorded zero. Across 391 supported dedicated-allocation compression CTS cases on the active arm, all 391 passed with zero failures, warnings or kernel faults.

[Contributor's tested configuration and results](https://github.com/aurora-silicon/mesa/pull/2417) · [Paired draft kernel](https://github.com/aurora-silicon/linux/pull/5614)

## Stock kernel fallback

The contributor reran exact Mesa `6a49116bc9a72b082bdf9babd413b0b683716e78` on a GTX 1080 and unmodified Linux main `c81f3f227cbe8e176ab10d1605202776e2d61ebe` with Nouveau 1.4.4. With the stock firmware packages, this configuration used the kernel's uncompressed fallback. Zink and NVK returned identical 1080p RGBA8 framebuffer hashes when comparing the default and explicit compression-disabled modes. Both reported zero GL errors.

All 391 supported dedicated-allocation compression CTS cases passed on the stock kernel. The contributor observed zero warnings, kernel faults or oopses. This result covers the fallback independently of the active compression test above.

[Exact stock-kernel fallback report](https://github.com/aurora-silicon/mesa/pull/2417#issuecomment-7612807129)
