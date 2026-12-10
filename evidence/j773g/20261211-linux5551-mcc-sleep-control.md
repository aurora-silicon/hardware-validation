# Linux #5551 J773g dark-dock sleep control

On J773g using the `7.3.0-j773g-m4r5551` integration kit (`b18c5478`), the contributor reports that the two-plane system-level cache and four-channel power gating initialized. With the dock display disconnected and an RTX 5070 eGPU attached, one s2idle and one deep-sleep cycle passed. The GPU was usable after both cycles. The report records zero AER, EDAC or GPU warnings and no display-stays-off warning.

The contributor maps the tested runtime to PR revision `9250beaf`. The delta to reviewed head `4e7de71acc482a0d458637391f5e85354fb60bdf` changes only KUnit and CI files. This control leaves dock-lit sleep outside its scope.

[J773g hardware measurements](https://github.com/aurora-silicon/linux/pull/5551#issuecomment-7600118354) · [Tested runtime provenance](https://github.com/aurora-silicon/linux/pull/5551#issuecomment-7600128122)
