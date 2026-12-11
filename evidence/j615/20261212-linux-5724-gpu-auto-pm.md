# Linux #5724 GPU automatic power management on J615

The lab booted Linux `34d5d39ddaca7350cd7b30802abad13df7f8776b` on J615 with its matching DTB and default command line. This is the direct parent of PR head `347b5b670fa679a63b586258ea7c722736122845`. The only intervening file change is the host stats test.

All 64 Vulkan runs, 48 OpenGL runs and ten short Vulkan clients passed. The GPU returned to its idle power state after all eight soak loops and after 12 timed fault checks. Deep sleep and wake passed, followed by a successful render. The lab reported zero GPU errors during soak and no boot or wake errors. [Lab validation](https://github.com/aurora-silicon/linux/pull/5724)
