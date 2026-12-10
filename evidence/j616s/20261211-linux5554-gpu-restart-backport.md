# Linux #5554 render accounting backport on J616s

The contributor tested J616s (M4 Pro) with kernel `m4.269`, test-line commit `9ce76b9dcd2f`, which the report identifies as carrying a cherry-pick of Linux #5554 at `c5b931be0ebb4258db6dbea71f5747a0848976f3`. The test-line commit was unavailable for independent comparison through GitHub. [Submitted hardware evidence](https://github.com/aurora-silicon/linux/pull/5554)

During the concurrent Vulkan CTS workloads, recovery cleared the compositor's render-queue attribution on the reported occurrences. No restart failed the compositor's virtual memory context. The run ended after a later firmware crash following a context kill. The contributor tracks that crash separately.

The contributor reported 766 KUnit passes with one skip and 652/652 G17 host-harness checks on the submitted revision. A hardware test on the submitted revision remains open. [Verification and scope](https://github.com/aurora-silicon/linux/pull/5554)
