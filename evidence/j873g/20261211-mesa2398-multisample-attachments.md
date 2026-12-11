# J873g Mesa #2398 multisample framebuffer attachments

The operator tested Mesa #2398 at `95916b7a7b616aa1364fadba9010ec7c3dd10864` in a release build with assertions and the shader cache disabled. J873g used kernel `7.3.0-aurora-j873-ave+` and boot `b96f1d63-3238-4081-9669-b22c67517af5`.

The supported framebuffer attachment groups passed 50/50 in monolithic, 49/49 in fast-linked-library, and 49/49 in pipeline-library mode. All 15 previously failing multisample cases passed. Color-write-enable passed 576/576 with zero GPU faults. These totals cover the cited Vulkan CTS groups.

[Exact-head operator report](https://github.com/aurora-silicon/mesa/pull/2398#issuecomment-7606238411)
