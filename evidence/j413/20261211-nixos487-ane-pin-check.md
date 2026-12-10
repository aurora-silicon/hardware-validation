# J413 NixOS ANE firmware pin verification

The contributor reports that NixOS Aurora candidate `6605b399c45eacea09a2954e8b78527e455eb13b` built the ANE tools and ran them on J413 (M2 MacBook Air, T8112), using the in-tree ANE driver on Linux 7.3.0.

The firmware check reported a matching pin and the ANE smoke test passed all 20 calls with bit-exact results and zero errors. The contributor tested the missing-file and wrong-pin guidance separately in package tests.

[J413 hardware row and package tests](https://github.com/aurora-silicon/nixos-aurora/pull/487)
