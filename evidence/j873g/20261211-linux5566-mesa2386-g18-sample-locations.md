# J873g G18 custom sample locations on the paired Linux and Mesa heads

The PR author reports a native CTS run on the J873g M6 Mac mini (G18G B1) with Linux `00ee821621498685c9bb041f5f23970300c53c3d` and release Mesa `e833fbbf05f50c1412fa84d2d0325aa041defa94`. `vulkaninfo` reported `VK_EXT_sample_locations` revision 1 and `variableSampleLocations = true`. The run passed all 1,969 supported sample-location cases with zero failures. The report records zero GPU faults and zero `MultisampleControl` refusals.

The supported passes comprised 1 extension case, 4 dynamic-state compute/transfer cases, 24 monolithic extended-dynamic-state cases, 390 monolithic extension cases, 366 monolithic standard-location cases, 388 cases each under fast linked libraries, pipeline libraries and unlinked SPIR-V shader objects, and 20 shader-object state cases. The other cases were reported as `NotSupported`. This is one paired release run on J873g. Assertion-enabled J873g and other G18 boards were outside its scope.

[Linux #5566 author report](https://github.com/aurora-silicon/linux/pull/5566) · [Mesa #2386 author report](https://github.com/aurora-silicon/mesa/pull/2386)
