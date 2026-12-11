# J616s and J473 saved USB data roles

Five pairs of saved-system inventories were sampled 5 to 119 seconds apart. J616s port 2 and J473 port 0 reported opposite data roles in each pair. In the two comparisons at 08:01 and 08:17 AEDT, J616s went from four roots to two and J473 from four to six. In each inventory with a controller breakdown, the local `382280000.usb` root pair was present in host role and absent in device role.

J473 remained on the same boot across those two comparisons. J616s had rebooted. J473 showed three downstream interfaces and J616s showed none in both comparisons. These inventories establish the observed role and topology changes. The same-accessory USB transfer check remains open. [J473 saved root comparison](../j473/20261212-saved-usb-root-comparison.md)
