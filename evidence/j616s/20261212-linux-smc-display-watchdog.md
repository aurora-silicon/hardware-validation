# J616s M4 Pro combined kernel trial

Linux `66bf5f6f4f5acc720dae9e29b36aa6797f961542` booted once with its own device tree and the default command line. Reading the SMC debug file returned 3,464 keys in 4.87 seconds with no read errors or new SMC messages. The key count matched the reported total.

All three display processors bound. The 3456×2234 internal panel retained the same SDR state with EDR output off across three Mutter blank and unblank cycles and a 10-second suspend-to-idle trial using rtc1. The panel reported EDR headroom of 16.0. Active EDR output was outside this check. The Apple watchdog was active. The location service was the sole failed unit during the trial.

The trial recorded no display handoff errors, kernel oops or DART faults. Watchdog coverage here is a regression check on M4 Pro. The T6050 reset path needs its own trial. After restoration the saved boot succeeded with SELinux enforcing and zero failed units.

The build combined [SMC key reporting at 64d4861af2ff](https://github.com/aurora-silicon/linux/pull/5652#issuecomment-7640467374), [vblank timing at f57b0754f8fc](https://github.com/aurora-silicon/linux/pull/5655#issuecomment-7640467725), [panel color state at cc7cc45effed](https://github.com/aurora-silicon/linux/pull/5675#issuecomment-7640468112) and [watchdog changes at a47f6106f6f9](https://github.com/aurora-silicon/linux/pull/5577#issuecomment-7640468477).
