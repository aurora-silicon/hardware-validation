# J316s Linux #5493 module control

J316s one-shot booted stacked kernel `7.3.0-gxb1211e` at `a91d79fe2d81`, which included exact #5493 `0402e8bbfefe2c3f99cbd76a93a89bb327958254`. The owner reported clean Nouveau load and unload, three successful s2idle and two successful deep-sleep cycles. Vulkan compute after sleep and an NVMe write and direct-read check passed. There were zero kernel oops, warnings or failed units.

The Mac had no NVIDIA GPU attached.

[Apple-family module and sleep controls](https://github.com/aurora-silicon/linux/pull/5493#issuecomment-7608624675)
