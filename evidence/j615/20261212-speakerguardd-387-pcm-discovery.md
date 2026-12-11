# Speakerguardd #387 PCM discovery on J615

J615 (M3 Air, T8122) ran Linux `7.3.0-923daa93ee74-48721539396.1-aurora-edge`. The operator checked exact Speakerguardd `75df3745dbcb43c5afc6586fa59a9f03b2764546` against the live ALSA inventory. It found card 1, playback device 1 and speaker-sense capture device 2. PipeWire, WirePlumber and raw PCM exclusions used the same endpoints. A legacy self-check record without the endpoint fields required a new check. A synthetic shifted-device fixture used playback 3 and capture 4 throughout the generated rules.

The check was silent and read-only. It exercised discovery and generated configuration without opening a playback stream or changing installed state. [Native receipt](https://github.com/aurora-silicon/speakerguardd/pull/387#issuecomment-7635279254)
