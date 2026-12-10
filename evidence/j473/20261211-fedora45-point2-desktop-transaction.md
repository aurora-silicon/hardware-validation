# J473 Fedora 45 .2 desktop package transaction

The lab installed eight signed GNOME and GeoClue RPMs from Fedora 45 Testing `testing-f45-20261210.2` on the saved J473 kernel `a83e69cc592b0fe3ac1d5943d602f7aff91ceb1b`. The installed inventory matched the planned versions, including GNOME Shell aurora12, Mutter 51.1-30, Settings aurora2 and GeoClue aurora1. The lab verified and retained the signed rollback packages.

GeoClue started successfully and the settled check recorded zero timeouts and zero failed units, with SELinux Enforcing and speaker protection active. The existing GNOME session still mapped the previous Shell executable and replaced Mutter libraries. A fresh login remains necessary for a runtime check of the installed desktop binaries. The saved kernel did not change during the package transaction.

[Signed Fedora 45 Testing .2 release](https://github.com/aurora-silicon/fedora-aurora/releases/tag/testing-f45-20261210.2)
