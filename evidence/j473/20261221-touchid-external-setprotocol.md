# 20261221-j473-touchid-external: BlueZ UHID now selects Report protocol for the Magic Keyboard

- What: root cause of the 2026-12-16 identification failure (linux#6313 at 43398ada, "stac: the keyboard did not identify itself (-110)") and a hardware check of the BlueZ fix from fedora-aurora#836.
- How: J473 (Mac mini M2), saved kernel 07adaadd (7.3.0+), Aura dev-8785b07e4bf4, bluez-5.88-1.fc45.aurora2, default input.conf (UserspaceHID, UHID backend). btmon while the bonded Magic Keyboard with Touch ID and Numeric Keypad (Bluetooth v004Cp029F) was disconnected and reconnected from bluetoothctl. No typing, no pairing, no finger.
- Result:
  - bluetoothd sends SET_PROTOCOL(Report) (`71`) on the HID control channel and the keyboard answers HANDSHAKE SUCCESSFUL (`00`) 45.5 ms later. Two input reports that arrived before the handshake were kept; the keyboard came back as UHID 0005:004C:029F with hid-apple bound.
  - The 12-16 run used stock bluez-5.88-1, which never sends SET_PROTOCOL on UHID (the Aurora package was installed on this Mac on 12-17). #6313's hid-apple-ta leaves protocol selection to userspace on UHID. The 12-09 control on the same keyboard matched: UHID gave "SET_PROTOCOL(report) failed" then the identify timeout, kernel HIDP (which sets Report protocol) gave "keyboard identified".
  - The saved kernel has no keyboard Touch ID driver (linux#6313 is still a draft), so the row stays broken. Next: identification row on a #6313 kernel with this BlueZ (no finger needed).
- State: broken (unchanged). Tainted: no.

```
bluetoothd[1398]: 2026-12-20 13:13:56.880729 | Channel: 70 len 1 [PSM 17 mode Basic (0x00)] {chan 0} | 71 q 
> 2026-12-20 13:13:56.894172 | Channel: 65 len 4 [PSM 19 mode Basic (0x00)] {chan 1} | a1 90 00 30 ...0 
> 2026-12-20 13:13:56.916664 | Channel: 65 len 4 [PSM 19 mode Basic (0x00)] {chan 1} | a1 90 00 30 ...0 
> 2026-12-20 13:13:56.926197 | Channel: 64 len 1 [PSM 17 mode Basic (0x00)] {chan 0} | 00 . 
bluetoothd[1398]: 2026-12-20 13:13:56.926800 | Channel: 74 len 3 [PSM 19 mode Basic (0x00)] {chan 1} | a2 01 00 ... 
bluetoothd[1398]: 2026-12-20 13:13:56.928999 | Channel: 70 len 2 [PSM 17 mode Basic (0x00)] {chan 0} | 41 90 A. 
> 2026-12-20 13:13:57.001929 | Channel: 64 len 4 [PSM 17 mode Basic (0x00)] {chan 0} | a1 90 00 30 ...0 
bluetoothd[1398]: 2026-12-20 13:13:57.002076 | Channel: 70 len 2 [PSM 17 mode Basic (0x00)] {chan 0} | 41 90 A. 
```
