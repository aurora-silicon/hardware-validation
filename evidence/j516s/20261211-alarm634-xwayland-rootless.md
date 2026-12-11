# J516s rootless Xwayland smoke on ALARM #634

The owner ran the AArch64 `xorg-xwayland-aurora-24.1.15.aurora1-1` binary from CI at `a6c2da8e92e3d0e27c1a97df59ff6c4a4c8b8f85` on the stock J516s kernel with glibc 2.43. The SHA-256 of Xwayland extracted from the published CI package matched the owner's tested binary digest.

Within the existing Plasma desktop session, the temporary rootless server started on a separate display, answered a root-window property query, and exited after the smoke test. Its X socket and lock were removed. This result covers server startup, a client request and shutdown. The direct-scanout performance comparison was performed separately on J714s.

[J516s hardware report](https://github.com/aurora-silicon/alarm-aurora/pull/634#issuecomment-7612191263) · [Exact package artifact](https://github.com/aurora-silicon/alarm-aurora/actions/runs/48702845762/artifacts/16483030860) · [J714s direct-scanout comparison](../j714s/20261211-alarm634-xwayland-scanout.md)
