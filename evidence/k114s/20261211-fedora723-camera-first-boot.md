# K114s first-boot camera configuration on Fedora #723

K114s tested the Fedora 44 camera-denoise RPMs built from `30fa5152e8a0aaabe145416bb6a08ddd8740e897`. Release 16 packages camera-denoise landing `3e9afc483fa1`.

After a fresh boot, before camera use, the daemon's configuration output identified `apple,k114s` on release 16. The installed release 14 comparison reported no board data. Both installed packages passed RPM verification. The owner restored signed release 14, verified the saved boot and released K114s.

Live camera framing, Desk View and the Fedora 45 package on a Mac remain separate checks.

[Exact first-boot hardware row](https://github.com/aurora-silicon/fedora-aurora/pull/723) · [Fedora 44 package artifact](https://github.com/aurora-silicon/fedora-aurora/actions/runs/48726540979/artifacts/16491569623)
