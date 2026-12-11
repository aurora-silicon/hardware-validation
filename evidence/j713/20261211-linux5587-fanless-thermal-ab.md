# J713 fanless thermal comparison for Linux #5587

J713 ran a matched-kernel DTB comparison at `db48226180ad8d11cf3b3a749b49338de6bf0deb` on one-shot stack `a91d79fe2d81`. The baseline used the same kernel and removed only the change's two DTB properties. The lab ran one mixed GPU and CPU load per arm.

Peak die temperature was 102.2 °C on the baseline and 102.3 °C on the candidate, with zero hot or critical trip messages on both. Mean vkmark scores in the first four runs were 7,610 and 8,514. The last six runs averaged 6,474 and 6,509. The lab counted 200 and 282 `M4 cooling` messages and 119 and 159 Apple PMP thermal messages, respectively.

The single pair does not establish the cause of the extra messages. The merge hold stays in place pending repeat evidence with comparable starting temperatures and timestamped load and thermal logs.

[Original J713 comparison](https://github.com/aurora-silicon/linux/pull/5587#issuecomment-7609204175) · [Repeat request](https://github.com/aurora-silicon/linux/pull/5587#issuecomment-7612853189) · [J773g comparison](../j773g/20261211-linux5587-soc-die-thermal.md)
