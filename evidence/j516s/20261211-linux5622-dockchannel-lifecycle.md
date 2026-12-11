# J516s DockChannel touchpad lifecycle on Linux #5622

The contributor tested the signed in-tree `hid-magicmouse` module built from `65a554caaae60b99c4e6538ab259157c5cd01dd3` on the stock J516s kernel `7.3.0-m9305301a4961`. The candidate module had build ID `8372356b4429768a6d06e6ac02ac7e0d20f09f1c`.

Both internal touch axes and the DockChannel driver lifecycle round passed. The contributor observed zero new kernel warnings, faults, access denials or failed units. The existing speaker-protection service failure was present in both the before and after checks. The contributor restored the original module and graphical session on the same boot and verified that both displays were enabled afterward.

[Exact J516s hardware report](https://github.com/aurora-silicon/linux/pull/5622#issuecomment-7613940345) · [Earlier J313 SPI result](../j313/20261211-linux5621-5622-5623-combined-checks.md)
