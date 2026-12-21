# First-boot matrix, 22 December 2026

Every image the installer's Nightly channel offers today, and the lab Macs it has started on. Each cell is a pass with the time to the login screen or setup, for the first and the second boot. A dash means not tested on that Mac.

| Payload | J316s (M1 Pro) | J413 (M2) | J473 (M2) | J615 (M3) | J713 (M4) | K114s (M5 Pro) | J700 (A18 Pro) |
|---|---|---|---|---|---|---|---|
| `arch-gnome-50648942996` | – | – | – | 15 / 13 s | – | – | – |
| `arch-kde-50648933077` | 12 / 10 s | 13 / 10 s | – | 12 / 9 s | 13 / 10 s | 14 / 12 s | – |
| `arch-minimal-50648952638` | – | – | – | 11 / 9 s | – | – | – |
| `debian-gnome-50673159439` | 25 / 22 s | 13 / 11 s | – | 14 / 12 s | – | – | – |
| `debian-kde-50673156295` | 13 / 10 s | 11 / 10 s | 14 / 13 s | 12 / 11 s | 12 / 11 s | 13 / 14 s | – |
| `debian-minimal-50673162625` | 12 / 10 s | 11 / 10 s | 10 / 12 s | 11 / 10 s | – | – | – |
| `fedora-gnome-50642176075` | – | – | – | 17 / 15 s | – | – | – |
| `fedora-kde-50645910319` | 20 / 15 s | 16 / 14 s | 21 / 19 s | 17 / 15 s | 20 / 16 s | 20 / 18 s | 47 / 45 s |
| `fedora-minimal-50642178723` | 13 / 11 s | – | 15 / 11 s | – | – | – | – |
| `nixos-gnome-50648578450` | 25 / 23 s | – | 23 / 22 s | – | 21 / 17 s | 14 / 14 s | – |
| `nixos-kde-50648575663` | – | – | 11 / 9 s | – | – | – | – |
| `nixos-minimal-50648572799` | – | – | – | 10 / 10 s | – | – | – |
| `omarchy-hyprland-50809462085` | 28 / 106 s | 33 / 95 s | – | 26 / 92 s | 30 / 103 s | – | – |
| `ubuntu-gnome-50700443945` | 25 / 23 s | – | see note | 14 / 13 s | – | – | – |
| `ubuntu-minimal-50700441209` | – | – | 10 / 10 s | 11 / 11 s | – | – | – |

**How it was tested.** The published image, started once from a file on the Mac's own disk without changing the installed system, then started a second time. A pass needs the login screen or setup, new disk IDs, a grown disk, 16K pages and no failed units, on both boots.

**Read these with care**

- **J316s** has no working screen. A pass there means it started, not that a picture was seen.
- **Omarchy** second boots include about 80 seconds of extra checks, so they are not login times.
- **Ubuntu GNOME on J473** reached the login screen on both boots. The row is marked "see note" because the test then used a splash check that has since been withdrawn.
- **Fedora KDE on J700** is slow (47 / 45 s) because of a wait that [fedora-aurora#1019](https://github.com/aurora-silicon/fedora-aurora/pull/1019) removes. With that fix added, the same image took 14 / 10 s.
- **Not covered:** a real installation through the installer app, encrypted installs, sound, sleep, and M6 Macs.

**Omarchy with the cursor fix.** `omarchy-hyprland-50809462085` replaces `50796421007`, whose kernel can freeze the screen under Hyprland on M4 Macs. On J413, J615 and J713 the desktop came up, the pointer moved, and there were no graphics faults.

**Automatic recovery on M4 Macs.** On J713 the Mac came back by itself after a restart, a crash, a watchdog timeout and a startup that hung. J616s did not come back from a hung startup ([aura#991](https://github.com/aurora-silicon/aura/issues/991)), so it is not used for unattended tests.
