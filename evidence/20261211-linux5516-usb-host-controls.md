# J473 and J316s USB host controls for Linux #5516

The lab used the matched-DTB one-shot build `7.3.0-gxb1211c` with main `adccbdf3` and ten open PRs, including #5516 at `bafd6026ddc40d3ec2d4b6f98d59196f6ac697b3`.

On the J473 M2 Mac mini, a 10 Gb/s USB-C SSD using UAS negotiated SuperSpeed Plus Gen 2×1 at boot and after all three s2idle wakes, with no fallback to 480 Mb/s. J316s passed boot, three s2idle cycles and three deep-sleep cycles without a USB-C device attached. Both machines returned to their normal kernels, and the owner reported zero kernel warnings or failed units.

The affected T8103 J274 still needs a USB3 boot and wake test running the exact kernel change. Device mode, DisplayPort alternate mode, hubs and docks remain outside these controls.

[Exact-head hardware report](https://github.com/aurora-silicon/linux/pull/5516#issuecomment-7601356367) · [J274 qualification request](https://github.com/aurora-silicon/linux/pull/5516#pullrequestreview-6294054974)
