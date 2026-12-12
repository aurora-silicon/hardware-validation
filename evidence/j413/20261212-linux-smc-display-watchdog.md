# J413 M2 combined kernel trial

Linux `66bf5f6f4f5acc720dae9e29b36aa6797f961542` booted once with its own device tree and the default command line. Reading the SMC debug file returned 1,764 keys in 2.81 seconds with no read errors or new SMC messages. The key count matched the reported total.

Both display processors bound. The 2560×1664 internal panel had active scanout under Mutter. Three glmark2 runs scored 6411, 6444 and 6289. This trial covered boot and display operation.

The trial recorded no display handoff errors, kernel oops or DART faults. Watchdog coverage here is a regression check on M2. The T6050 reset path needs its own trial. After restoration the saved boot succeeded with SELinux enforcing and zero failed units.

The build combined [SMC key reporting at 64d4861af2ff](https://github.com/aurora-silicon/linux/pull/5652#issuecomment-7640467374), [vblank timing at f57b0754f8fc](https://github.com/aurora-silicon/linux/pull/5655#issuecomment-7640467725), [panel color state at cc7cc45effed](https://github.com/aurora-silicon/linux/pull/5675#issuecomment-7640468112) and [watchdog changes at a47f6106f6f9](https://github.com/aurora-silicon/linux/pull/5577#issuecomment-7640468477).
