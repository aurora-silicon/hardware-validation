# Linux #5718 per-queue compute allowance on J873g

The author tested exact Linux `41725f32c596d75c30b0dc046b53f172c611dc4f` on J873g (M6, T8152, G18G B1). The UAPI advertised the compute-timeout feature, and all six queue-creation checks returned the expected default or clamped allowance.

The same progressing compute job was exercised with the default and a 25-second queue allowance. The default arm reached its 10-second host watchdog and recovered. The allowance arm completed in 11.531 seconds with deterministic output and zero GPU faults or watchdog recovery. The exact candidate passed 1,944 selected Vulkan CTS cases with zero failures. [Author validation](https://github.com/aurora-silicon/linux/pull/5718)

## Repeat with exact prior barriers

The [updated trial](https://github.com/aurora-silicon/linux/pull/5718#issuecomment-7641085076) used a one-shot boot of `5f569a37d92c3429ba86c3902a32408bf4522189` on J873g. The reported feature mask `0x01f139b1c0085c03` contains the compute timeout bit (36) and barrier bits 12, 14, 44 and 45. Queue creation succeeded with a 20,000 ms compute timeout.

The assertion-enabled Borealis run with shader caching disabled passed 8 API smoke, 12 synchronization smoke and 80 basic compute pipeline cases. Four more cases were unsupported. The contributor reported no GPU faults and restored the saved kernel.

This repeat verifies advertisement, queue creation and 100 executed CTS cases. The six clamp checks and long-running dispatch above were measured on the earlier build.
