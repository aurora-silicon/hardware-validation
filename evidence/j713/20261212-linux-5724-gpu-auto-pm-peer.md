# Linux #5724 J713 GPU automatic power management control

The lab booted Linux `34d5d39ddaca7350cd7b30802abad13df7f8776b` on J713 with its matching DTB and default command line. This is the direct parent of PR head `347b5b670fa679a63b586258ea7c722736122845`. The only intervening file change is the host stats test.

All 64 Vulkan runs, 48 OpenGL runs and ten short Vulkan clients passed with zero reported GPU errors. Six timed fault checks and an s2idle wake passed, followed by a successful render. This is the peer control for the firmware handoff path. [Lab validation](https://github.com/aurora-silicon/linux/pull/5724)
