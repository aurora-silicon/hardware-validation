# J713 fanless thermal comparison for Linux #5587

J713 ran a matched-kernel DTB comparison at `db48226180ad8d11cf3b3a749b49338de6bf0deb` on one-shot stack `a91d79fe2d81`. The baseline used the same kernel and removed only the change's two DTB properties. The lab ran one mixed GPU and CPU load per arm.

Peak die temperature was 102.2 °C on the baseline and 102.3 °C on the candidate, with zero hot or critical trip messages on both. Mean vkmark scores in the first four runs were 7,610 and 8,514. The last six runs averaged 6,474 and 6,509. The lab counted 200 and 282 `M4 cooling` messages and 119 and 159 Apple PMP thermal messages, respectively.

The initial pair led to a request for repeat runs with comparable starting temperatures and timestamped load and thermal logs.

[Original J713 comparison](https://github.com/aurora-silicon/linux/pull/5587#issuecomment-7609204175) · [Repeat request](https://github.com/aurora-silicon/linux/pull/5587#issuecomment-7612853189) · [J773g comparison](../j773g/20261211-linux5587-soc-die-thermal.md)

## Four-run repeat

The lab then ran two five-minute mixed-load samples per DTB on the same kernel, with the baseline DTB first. Retained timing logs and temperature samples reproduced the reported counts and peaks.

| Arm | Start | Peak | Mean vkmark | M4 cooling messages | Apple PMP thermal messages |
| --- | --- | --- | --- | --- | --- |
| Baseline 1 | 39.6 °C | 101.8 °C | 7,518 | 68 | 58 |
| Baseline 2 | 51.9 °C | 102.2 °C | 7,098 | 247 | 127 |
| Candidate 1 | 42.5 °C | 102.2 °C | 7,356 | 218 | 118 |
| Candidate 2 | 51.9 °C | 102.6 °C | 7,105 | 199 | 140 |

The candidate logged more M4 cooling events in the cooler pair and fewer in the matched-start pair. Each run logged at most four M4 cooling events per minute after the first two minutes. There were zero hot or critical messages across all four runs. The owner verified the return to the saved kernel and released J713.

[Exact J713 repeat and timestamp summary](https://github.com/aurora-silicon/linux/pull/5587#issuecomment-7613756467)
