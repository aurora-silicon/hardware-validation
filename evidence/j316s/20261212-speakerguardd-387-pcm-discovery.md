# Speakerguardd #387 PCM discovery on J316S

J316S ran Linux `7.3.0-8b06c2bae9f9-48687699427.1-aurora-edge`. Exact Speakerguardd `75df3745dbcb43c5afc6586fa59a9f03b2764546` selected playback device 1 and speaker-sense capture device 2 from `AppleJ316`. The generated raw PCM and PipeWire rules used the discovered pair. A separate synthetic device pair at 7 and 9 also propagated through the configuration. The live check was silent and read-only. [Author validation](https://github.com/aurora-silicon/speakerguardd/pull/387)
