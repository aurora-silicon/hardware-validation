# Speakerguardd #387 PCM discovery on J616s

J616s (M4 Pro, T6040) ran Linux `7.3.0-876e1144deec-48614616166.1-aurora-edge`. The operator checked exact Speakerguardd `75df3745dbcb43c5afc6586fa59a9f03b2764546` against the live ALSA inventory. The AppleJ616 card at index 1 exposed playback device 1 and speaker-sense capture device 2. Microphone, jack, HDMI and USB-C cards were refused as speaker endpoints. Configuration validation and native wiring tests passed.

The check was read-only, with no PCM stream opened or state changed. The native session suite passed 449 of 450 cases. During direct `test_provision.py` execution, the deferred-run fixture read the live ALSA inventory in place of its synthetic card. The operator recorded the failure as a test-isolation issue. [Native receipt](https://github.com/aurora-silicon/speakerguardd/pull/387#issuecomment-7635608231)
