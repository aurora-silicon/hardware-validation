# Linux #5609 GTX 1080 register restore control

The contributor ran a GTX 1080 eGPU on an x86 host with the same Nouveau thermal driver code as Linux `5f53ee47e0892aa73aa75240f87643a18c790e19`. The hardware build predates the rebase. The PR reports the only Nouveau change in the rebase was the non-stall interrupt update already in main.

Across three load and unload cycles, gating altered 37 of the 45 observed registers and unload restored all 45 original values. The Vulkan smoke passed in each cycle. The 10-minute compute load averaged 1,644 MHz at an 80 °C peak with zero faults. Attached-card suspend coverage remains pending.

[GTX 1080 contributor report](https://github.com/aurora-silicon/linux/pull/5609)

## Apple host controls

The lab one-shot kernel `7ec74e9b1544` used matching device trees and included #5609 at `5f53ee47e0892aa73aa75240f87643a18c790e19` with thirteen other PR heads. Current head `8fc0a99e2b5ca325c911641b1a0c27bd4e6ed006` changes test files under `tools/asahi`, and the Nouveau driver code is identical.

J473, J713 and J616s passed module load and unload, GPU smoke, and three s2idle cycles each. J616s also passed two deep-sleep cycles in this GPU smoke. There were zero oopses and zero failed units. All three machines returned to their normal kernels. No NVIDIA card was attached in these Apple host controls, so they did not exercise the gating save and restore operation. Separate J616s evidence records a CEC reopen error present on both kernel builds.

[Three-family Apple report](https://github.com/aurora-silicon/linux/pull/5609#issuecomment-7611984704) · [J616s CEC issue](https://github.com/aurora-silicon/linux/issues/5615)
