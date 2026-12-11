# J873g broadcast multisample sample-mask update on Mesa #2433

The author ran candidate `5b3d3eef6318a560b94960bbf943be34728e6b4b` against its direct parent `a9a593226a7dda71b9c543ff345aac7525c1ec7f` on J873g (M6 Mac mini, G18G B1) with Linux `7.3.0-aurora-j873-ave+`. Five native suites passed, including the new four-target broadcast sample-mask fixture at 2x and 4x. [Author hardware report](https://github.com/aurora-silicon/mesa/pull/2433)

The native comparison covered 3,362 non-layered Vulkan CTS `dEQP-VK.renderpasses.*.multisample_resolve.*` cases at 2x and 4x. The baseline reported 913 passes, 1,881 failures and 568 unsupported cases. The candidate reported 2,497 passes, 297 failures and the same 568 unsupported cases. The author observed 1,584 additional passes, zero regressions and zero GPU faults.
