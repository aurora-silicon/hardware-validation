# J313 Batch J driver lifecycle trial

Sedmio reported these trials on an M1 MacBook Air (J313, T8103) running the combined kernel `7.3.0-aurora-test+ #21`. The reports identify test commit `00fa395e2ad0` on main base `6e5bab1b5b08`, with the original device tree. The changed-file hashes in each report match all eight blobs at the five published PR heads. The combined commit is unpublished, so the identification of its blobs and the runtime measurements come from the author.

| Change | PR head | Reported result |
|---|---|---|
| [Linux #5670](https://github.com/aurora-silicon/linux/pull/5670) | `6e0cf319da7a1b0147190f57e43246ade874e0da` | Broadcom Bluetooth returned after all three PCI driver detach and reattach cycles. The controller was present after a nine-second s2idle wake. |
| [Linux #5671](https://github.com/aurora-silicon/linux/pull/5671) | `10a497631b2a17aaa6fc6d198f34ed245b0c4e07` | Five offscreen renders and the post-wake render passed. GPU detach and shutdown completed without a panic or warning. The immediate reattach hit the existing busy condition with desktop DRM clients still open. |
| [Linux #5672](https://github.com/aurora-silicon/linux/pull/5672) | `c4d695b1e847ec2b4a6e202b47a81ca4f876f2f6` | SEP bound and detached in read-only keystore mode without kernel errors or warnings. Touch ID was disabled and the host-state file was absent, so the store commit path was outside the test. |
| [Linux #5673](https://github.com/aurora-silicon/linux/pull/5673) | `b98252002aa43580d8ce599ee36df12e29f8187d` | Silent detach and reattach of the sound card, MCA and both ADMAC controllers restored the card and controls with zero playback. The following s2idle wake passed without a kernel warning. |
| [Linux #5674](https://github.com/aurora-silicon/linux/pull/5674) | `04bb1315ddd82c630e4cab8d337cb50fceee0e38` | The AES module loaded, unloaded and loaded again without kernel errors or warnings. The device was disabled in the stock device tree, so the result covers module lifecycle only. |

The author reports a clean return to the saved `7.3.0-11-1-ARCH` kernel. The individual samples cover the named operations on one combined kernel.
