# J873g G18 sparse tile binding on Linux #5707

The contributor tested exact Linux `037d5ccf7a490048ecab8ee318864e3de03dacc2` on J873g (G18G B1) with firmware 27.2. GET_PARAMS advertised sparse tiles. Direct VM_BIND verified bind and unbind for 16 MiB read-only zero tiles and read-write sink tiles, and rejected the corresponding bind without SINGLE_PAGE. [Exact contributor test](https://github.com/aurora-silicon/linux/pull/5707)

Vulkan CTS passed 2,394 of 2,745 sparse image binding cases, 50 of 249 sparse buffer cases and all eight API smoke cases. The contributor recorded the remaining cases as existing optional-feature skips, with zero failures, GPU faults or recoveries. [Landing and test receipt](https://github.com/aurora-silicon/linux/pull/5707#issuecomment-7632773167)
