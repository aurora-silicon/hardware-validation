# J873g G18 resource-command prior packing

The contributor tested exact Mesa `157714633b59a1b2e4e427826dbf610581d77055` on J873g (Mac mini M6, G18G B1) with kernel `7.3.0-aurora-j873-ave+` and the Mesa shader cache disabled. [Author hardware report](https://github.com/aurora-silicon/mesa/pull/2480)

The release build passed 100 executed Vulkan CTS cases across API smoke, synchronization smoke and basic compute pipelines. Four cases were unsupported. The assert build passed 20 executed API and synchronization smoke cases, with two unsupported. The four assert-enabled host suites also passed. The contributor reported zero test failures or GPU faults.

The host fixtures exercise prior packing. Native coverage of the advertised exact-prior feature awaits a G18 kernel that exposes it.

A later [J873g trial with Linux #5736](20261212-linux-5736-exact-prior-barriers.md) exercised the advertised exact-prior mode using this Mesa revision.
