# J873g G18 partial depth transfer for Linux #5683

The author reports a one-shot J873g (T8152, G18G B1) trial kernel at exact Linux `dc61827914a278f74e02f643bcaad3ae71f1a8fa`. The feature query exposed bit 56. With Borealis precise ZLS enabled, the 500,000-triangle depth stress test passed 1,048,576/1,048,576 pixels.

The reported CTS runs passed 4,295/18,117 renderpass2 depth/stencil resolve cases, 424/1,662 dynamic-rendering resolve cases, 54/81 separate-access cases, 116/151 fragment-operation cases, and 43/55 load/store-none suballocation cases. The author reported zero failures, regressions or GPU faults. [Author results](https://github.com/aurora-silicon/linux/pull/5683)
