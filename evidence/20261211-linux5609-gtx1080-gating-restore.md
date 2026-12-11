# Linux #5609 GTX 1080 register restore control

The contributor ran a GTX 1080 eGPU on an x86 host with the same Nouveau thermal driver code as Linux `5f53ee47e0892aa73aa75240f87643a18c790e19`. The hardware build predates the rebase. The PR reports the only Nouveau change in the rebase was the non-stall interrupt update already in main.

Across three load and unload cycles, gating altered 37 of the 45 observed registers and unload restored all 45 original values. The Vulkan smoke passed in each cycle. The 10-minute compute load averaged 1,644 MHz at an 80 °C peak with zero faults. Apple host and attached-card suspend coverage remain pending.

[GTX 1080 contributor report](https://github.com/aurora-silicon/linux/pull/5609)
