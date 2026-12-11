# J604 empty SD slot and deep sleep with the Linux #1998 changes

The contributor reports testing the SD card power-down and suspend changes on J604 (M4 MacBook Pro, T8132) with `linux-aurora 7.3.0-11-1.1729` and `1.1730`. The tested packages carried the reported SD changes. This receipt records the package builds identified in the report. [Contributor hardware report](https://github.com/aurora-silicon/linux/pull/1998#issuecomment-7617522030)

The empty-slot boot powered down port 02, with 79 of 79 checks passing and zero kernel errors, inaccessible-device errors or failed units. Two consecutive firmware deep-sleep attempts resumed successfully with the reader's DART gated and radio recovery complete. The report records zero s2idle fallbacks or radio traps.

The exact `fcd6458ee7f773f0b63aba741d5d3f945f38eebd` build on stock main still needs the physical-card insertion and removal, card-present sleep, and exact empty-slot sleep rows. The package trials cover the reported empty-slot boot and deep-sleep behavior.
