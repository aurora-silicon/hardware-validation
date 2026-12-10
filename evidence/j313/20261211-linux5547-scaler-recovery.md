# Linux #5547 scaler recovery on J313

The contributor tested J313 (Apple M1, T8103, OS firmware 13.5) with trial kernel `7.3.0-aurora-test+ #18`, combined source `3ab7c63a68c2` and boot ID prefix `5dbb9a53`. The contributor reported that all four changed files matched Linux #5547 at `f9fb7854608931cef31afcfd0b0bba39ad151250`. The four listed source hashes agree with the PR files on GitHub. Trial provenance comes from the contributor's report. [Submitted hardware evidence](https://github.com/aurora-silicon/linux/pull/5547)

The scaler completed 20 NV12 conversions from 640×480 to 320×240 before the recovery check. The outputs had one shared SHA-256, 44.68 dB luma PSNR and 0.42 ms average latency, with zero timeouts or DART faults. The device teardown and final userspace release completed with zero recorded kernel errors. After the driver rebound, all five further conversions passed at 44.68 dB luma PSNR with zero errors.

The same boot passed GPU, s2idle and Wi-Fi smoke checks, and detected the Bluetooth controller and internal eDP panel. The hardware result covers T8103. Other scaler families remain open for live validation. [Verification and scope](https://github.com/aurora-silicon/linux/pull/5547)
