# J873g retired render stamps and compute flags on Linux #5710

The contributor tested exact Linux `b7484cb4a7425ac65d2872ddbffdc0ef187fa69b` on J873g with G18G B1. The kernel advertised retired render stamps and the compute no-query-access capability. The contributor reported 441/441 occlusion-query, 1,423/1,423 synchronization event, and 4,345/4,345 synchronization2 event CTS passes. Timestamp cases passed 255/287 and basic compute passed 80/82. The report totals 6,544 passes with zero failures, GPU faults or rejections. [Exact hardware report](https://github.com/aurora-silicon/linux/pull/5710)

Compared with the reported saved kernel, the contributor's 32-pass occlusion-query plus barrier submission benchmark went from 57.39 ms to 13.59 ms. The 32-pass set-event submission benchmark went from 69.99 ms to 20.09 ms. These timings describe the reported J873g workloads.
