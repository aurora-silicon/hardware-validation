# J316s M1 Pro combined kernel trial

Linux `66bf5f6f4f5acc720dae9e29b36aa6797f961542` booted once with its own device tree and the default command line. Reading the SMC debug file returned 2,181 keys in 3.09 seconds with no read errors or new SMC messages. The key count matched the reported total.

All three display processors bound on this headless machine. Three gpubench-vk checks passed. Panel output, display power cycling and suspend were outside this result.

The trial recorded no display handoff errors, kernel oops or DART faults. Watchdog coverage here is a regression check on M1 Pro. The T6050 reset path needs its own trial. After restoration the saved boot succeeded with SELinux enforcing and zero failed units.

The build combined [SMC key reporting at 64d4861af2ff](https://github.com/aurora-silicon/linux/pull/5652#issuecomment-7640467374), [vblank timing at f57b0754f8fc](https://github.com/aurora-silicon/linux/pull/5655#issuecomment-7640467725), [panel color state at cc7cc45effed](https://github.com/aurora-silicon/linux/pull/5675#issuecomment-7640468112) and [watchdog changes at a47f6106f6f9](https://github.com/aurora-silicon/linux/pull/5577#issuecomment-7640468477).
