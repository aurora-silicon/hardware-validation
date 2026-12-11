# J713 Mesa #2193 descriptor-buffer control

The operator compared Mesa `16920e212e6fc310b1cf85855d272b67f24a5f3d` with base `ed8956b9e027` on J713 (G16G B0) using matched Fedora 45 release overlays and kernel `7.3.0-3ab95c81a636`. Both arms matched all 5,432 descriptor-buffer Vulkan CTS outcomes: 5,123 passed and 309 were unsupported. All 479 capture/replay cases passed. The operator reported zero GPU firmware crashes. M5 and application-level compressed image replay are separate results.

[Exact-head operator report](https://github.com/aurora-silicon/mesa/pull/2193#issuecomment-7607320072)
