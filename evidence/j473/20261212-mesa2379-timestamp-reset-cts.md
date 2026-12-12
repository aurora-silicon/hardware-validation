# J473 Vulkan timestamp reset comparison for Mesa #2379

The Mac mini M2 (G14G) ran Mesa `f790d3487839e8b836cd9db1109d3b2c891dd8a9` and base `94bb38ede0d02210fec863e40b03949873bfb89d` on the same Fedora 45 boot with kernel `a83e69cc592b`. The test selected the Apple Vulkan driver and disabled both shader caches.

Each run recorded all 23,114 cases across query pools, pipeline timestamps, timeline semaphores and API smoke tests. Each had 23,068 passes, 46 unsupported cases, zero failures and zero GPU fault lines. Every case had the same outcome on both revisions.

[J473 comparison and driver hashes](https://github.com/aurora-silicon/mesa/pull/2379#issuecomment-7640429999)
