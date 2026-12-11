# J873g Mesa #2448 depth and stencil attachment access

The author reports testing Mesa `24049d58fd1c0b7d9bc1b9a7061408b514a222e5` on J873g (T8152, G18G B1), kernel `7.3.0-aurora-j873-ave+`. The Asahi Meson suite passed all 290 executed tests, with one skip for `hk_m5_direct_refit`. The depth and stencil separate-access group passed 54 of 81 cases, and the maintenance7 API group passed 4/4. The author reported zero failures or GPU faults. [Author results](https://github.com/aurora-silicon/mesa/pull/2448)
