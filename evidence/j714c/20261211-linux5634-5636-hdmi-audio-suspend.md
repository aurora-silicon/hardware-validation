# J714c HDMI, audio and suspend

The contributor tested J714c with Linux
`70e673f6c8125a5cbd6340017428de0786245d53`, Aura
`1.0.0b20-gfaaeed17` and the 27.2 stub. The public combined stack
contains the exact heads of Linux #5634, #5635 and #5636.

- HDMI, #5634. The Dell U2515H connected as HDMI-A-1 at 2560 × 1440
  and 60 Hz, with working hotplug. The report covers this display
  and mode.
- Audio, #5635. The contributor reported speaker playback with
  SpeakerGuard v2 active, headphone playback, and both jack and
  internal microphone input.
- Deep sleep, #5636. The contributor entered deep sleep with the lid
  closed on battery for 8 minutes 41 seconds. Opening the lid restored
  the lock screen, Wi-Fi, Bluetooth and GPU operation. Reported power
  was approximately 0.1–0.2 W.

The longer sleep result, including an 11-hour 15-minute cycle,
belongs to the earlier NixOS Aurora pin. The trial-boot receipt
issue is tracked separately.

[HDMI report](https://github.com/aurora-silicon/linux/pull/5634) ·
[Audio report](https://github.com/aurora-silicon/linux/pull/5635) ·
[Suspend report](https://github.com/aurora-silicon/linux/pull/5636) ·
[Tested stack](https://github.com/aciceri/aurora-linux/commit/70e673f6c8125a5cbd6340017428de0786245d53) ·
[Trial-boot issue](https://github.com/aurora-silicon/nixos-aurora/issues/490)
