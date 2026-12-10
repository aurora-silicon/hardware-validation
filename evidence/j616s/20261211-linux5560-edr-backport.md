# Linux #5560 J616s panel EDR backport comparison

The contributor reports a J616s (M4 Pro) internal-panel comparison using four backported patches on a Linux 7.3 kernel based on `1c3d01e851cb`. The author reports identical patch IDs to PR head `144ebc2ab5068db63f41fc64bc3dcd8b1e661f9d`.

With the backports and fixed-level PQ test bars, measured backlight rail power was 12.06 W before the transitions and 12.00–12.43 W after DPMS, a devices-only suspend test and a refresh-rate round trip. A separate run at a lower starting brightness measured 9.91 W before the transitions and 4.67–4.82 W after DPMS or devices-only suspend with the second patch omitted. The PR head separately had 661 passing and two skipped KUnit tests in the contributor's run. A production boot of the PR head and a real lid-suspend cycle remain open.

[Contributor measurements and scope](https://github.com/aurora-silicon/linux/pull/5560)
