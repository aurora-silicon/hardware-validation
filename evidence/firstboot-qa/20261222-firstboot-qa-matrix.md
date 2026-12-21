# First-boot matrix, 22 December 2026

Every image the installer's Nightly channel offers today, and the lab Macs it has started on. Each cell is a pass with the time to the login screen or setup, for the first and the second boot. A dash means not tested on that Mac.

| Payload | J316s (M1 Pro) | J413 (M2) | J473 (M2) | J615 (M3) | J713 (M4) | K114s (M5 Pro) | J700 (A18 Pro) |
|---|---|---|---|---|---|---|---|
| `arch-gnome-50648942996` | 21 / 22 s | – | 23 / 21 s | 15 / 13 s | 19 / 15 s | 16 / 14 s | 49 / 47 s |
| `arch-kde-50648933077` | 12 / 10 s | 13 / 10 s | – | 12 / 9 s | 13 / 10 s | 14 / 12 s | 24 / 152 s (fix added) |
| `arch-minimal-50648952638` | – | – | 10 / 9 s | 11 / 9 s | 16 / 10 s | 12 / 12 s | – |
| `debian-gnome-50673159439` | 25 / 22 s | 13 / 11 s | – | 14 / 12 s | 17 / 15 s | 15 / 14 s | 47 / 47 s |
| `debian-kde-50673156295` | 13 / 10 s | 11 / 10 s | 14 / 13 s | 12 / 11 s | 12 / 11 s | 13 / 14 s | – |
| `debian-minimal-50673162625` | 12 / 10 s | 11 / 10 s | 10 / 12 s | 11 / 10 s | 11 / 10 s | – | – |
| `fedora-gnome-50642176075` | 20 / 13 s | – | 17 / 16 s | 17 / 15 s | 21 / 20 s | 20 / 19 s | 50 / 45 s |
| `fedora-kde-50645910319` | 20 / 15 s | 16 / 14 s | 21 / 19 s | 17 / 15 s | 20 / 16 s | 20 / 18 s | 47 / 45 s |
| `fedora-minimal-50642178723` | 13 / 11 s | – | 15 / 11 s | 12 / 11 s | 14 / 11 s | – | – |
| `nixos-gnome-50648578450` | 25 / 23 s | – | 23 / 22 s | 17 / 13 s | 21 / 17 s | 14 / 14 s | 26 / 26 s |
| `nixos-kde-50648575663` | – | – | 11 / 9 s | 13 / 11 s | 17 / 13 s | – | 24 / 24 s |
| `nixos-minimal-50648572799` | – | – | 9 / 9 s | 10 / 10 s | 11 / 10 s | – | – |
| `omarchy-hyprland-50809462085` | 28 / 106 s | 33 / 95 s | 27 / 104 s | 26 / 92 s | 30 / 103 s | 12 / 11 s | 28 / 103 s |
| `ubuntu-gnome-50700443945` | 25 / 23 s | – | 24 / 20 s | 14 / 13 s | 20 / 16 s | 19 / 19 s | 49 / 47 s |
| `ubuntu-minimal-50700441209` | – | – | 10 / 10 s | 11 / 11 s | 12 / 11 s | – | 45 / 44 s |

**How it was tested.** The published image, started once from a file on the Mac's own disk without changing the installed system, then started a second time. A pass needs the login screen or setup, new disk IDs, a grown disk, 16K pages and no failed units, on both boots.

**Read these with care**

- **J316s** has no working screen and **J473** had no monitor on. A pass there means it started, not that a picture was seen.
- **Omarchy** second boots include about 80 seconds of extra checks on every Mac except K114s, so they are not login times.
- **MacBook Neo (J700)** starts the Fedora, Ubuntu, Debian and Arch GNOME images in 45 to 50 s, about twice as long as other Macs. Their logs show why: the microphone driver is held back because a light sensor file is missing, and the speaker service then waits up to 20 s for that microphone. [fedora-aurora#1019](https://github.com/aurora-silicon/fedora-aurora/pull/1019) removes the wait on Fedora; it is merged but not in these images. These rows cover the Neo's own screen only: with these kernels a USB-C monitor may stay dark or frozen ([linux#7304](https://github.com/aurora-silicon/linux/pull/7304)).
- **Arch KDE on J700** had the newer firmware script added (alarm-aurora#905), and its second boot includes extra checks.
- **Not covered:** a real installation through the installer app, encrypted installs, sound, sleep, and M6 Macs.

**Omarchy with the cursor fix.** `omarchy-hyprland-50809462085` replaces `50796421007`, whose kernel can freeze the screen under Hyprland on M4 Macs. On J413, J615 and J713 the desktop came up, the pointer moved, and there were no graphics faults.

**Newer Arch images.** Nightly images with kernel 7.3.0-86 were published on 22 December and are being tested now. This table covers the images before them.

**Automatic recovery on M4 Macs.** On J713 the Mac came back by itself after a restart, a crash, a watchdog timeout and a startup that hung. J616s did not come back from a hung startup ([aura#991](https://github.com/aurora-silicon/aura/issues/991)), so it is not used for unattended tests.
