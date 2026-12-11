# GeForce GTX 1080 NVK compression on Mesa #2417

The contributor reported running Arch x86-64 with Mesa `6a49116bc9a72b082bdf9babd413b0b683716e78` on a Lenovo Yoga with a GeForce GTX 1080 attached over USB4. The reported kernel used Nouveau 1.4.4 at `7a30a9f6166c`. This revision has yet to be resolved in the public Aurora Linux repository.

The contributor reported identical 1080p framebuffer SHA-256 checksums across active compression, disabled compression, and kernel fallback. The active arm recorded nine compressed mappings and the disabled and fallback arms recorded zero. Across 391 supported dedicated-allocation compression CTS cases on the active arm, all 391 passed with zero failures, warnings or kernel faults.

[Contributor's tested configuration and results](https://github.com/aurora-silicon/mesa/pull/2417)
