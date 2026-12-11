# J473 saved ANE device binding

A read-only J473 inventory on saved Linux `7.3.0-a83e69cc592b-48509991698.1-aurora-edge` found `/dev/accel/accel0` bound to `ane_t6021`. The node and sysfs both reported device number `261:0`. The runtime state was suspended, and the desktop user had read and write permissions. The collector left the device unopened. Inference and workload behavior remain untested by this inventory.
