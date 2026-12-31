# Mac Studio M5 Ultra (`j775d`): what needs a person

Kernel: `7.4.0-aurora29` (`9a13b0f009c1`), the kernel for the 1 January update. Do only what you have the equipment for and skip the rest. "Doesn't work" is as useful as "works". Nothing here changes firmware, startup security or saved settings (except optional Touch ID enrolment in point 3, which includes the command to remove it again).

For each point, write down: works / doesn't work / not tried, plus the name of the device. If something fails, `journalctl -k -b` from that start helps. Remove serial numbers and addresses first.

## Start and input (about 5 minutes)
1. **`boot-kbd-usb`**: USB keyboard plugged straight into the Mac. Restart. Do the arrow keys work in the start menu? If you have a dock, once more through the dock.
2. **`input`**: keyboard and mouse or trackpad on the desktop. With a Magic Trackpad: click, scroll, two-finger gesture.
3. **`touchid-external`**: only with a Magic Keyboard with Touch ID, and only if you want to enrol a finger. Enrolling saves a print in `fprintd`/SEP; remove it afterwards with `fprintd-delete "$USER"`.

## Monitors (about 15 minutes)
4. **`hdmi-out`**: monitor on the HDMI port. Picture there? Unplug, wait 5 seconds, plug in again: does it come back?
5. **`hdmi-hfr`**: only with an 8K 60 Hz or 4K 240 Hz screen: which mode does the desktop offer, and is the picture steady?
6. **`ext-display-max`**: as many monitors at once as you have. How many show a picture, at which resolution and rate?
7. **`display-audio`**: monitor or TV with speakers, volume low first: does sound come out over HDMI or DisplayPort?
8. **`hdmi-cec`**: TV on HDMI: does `cec-ctl -d /dev/cec0 --playback` followed by `cec-ctl -d /dev/cec0 --show-topology` list it? End with `cec-ctl -d /dev/cec0 --clear` so nothing stays registered at the TV.
9. **`desktop-smooth`**: move a window around for a minute, once on each monitor. Smooth, or does it stutter?

## Ports and cards (about 10 minutes)
10. **`sdcard`**: insert a card whose contents don't matter, copy a file onto it and back, compare `sha256sum`, eject, insert again.
11. **`usb`, `usb-a`**: a stick in each port, front and back: is it recognised, and at which speed (`lsusb -t`)?
12. **`usb4-pcie`**: Thunderbolt dock or SSD: recognised, and is it still there after one light sleep? Note: a 2.5 Gb/s network port with Realtek's RTL8156B gets no link on this kernel (known and public: https://github.com/aurora-silicon/linux/issues/9338); do not record that as a new fault.
13. **`tb-display-tunnel`**: monitor on a Thunderbolt dock: picture? (Same RTL8156B dock Ethernet note as point 12: https://github.com/aurora-silicon/linux/issues/9338.)
14. **`tb5`**: only with a Thunderbolt 5 device: speed shown by `boltctl list`.
15. **`tb-p2p`**: Thunderbolt cable to a second computer: does a `thunderbolt0` network interface appear, and does a ping get through?

## Sound (about 3 minutes)
16. **`headphones`**: plug in headphones: does the output switch over by itself? Volume low, short sound, left and right. Unplug: does it switch back?
17. **`headphones-hiz`**: only with headphones of 150 ohms or more: same as above, loud enough without distortion?

**Please leave out:** the built-in speaker, deep sleep, external graphics cards, secure boot and device security. We test those on our own Macs first.
