# J473 installed GStreamer mixed AVD decode

The J473 Mac mini ran the installed media stack on its saved Linux kernel a83e69cc592b0fe3ac1d5943d602f7aff91ceb1b with firmware 27.2 on December 11. Three concurrent 4K GStreamer decodebin streams selected Apple AVD through `v4l2slh264dec`, `v4l2slh265dec`, and `v4l2slvp9dec`.

| Input | Matching visible frames | Completions in shared output window |
| --- | ---: | ---: |
| H.264 High 10 | 60/60 | 57 |
| HEVC Main 10 | 180/180 | 56 |
| VP9 Profile 2 | 180/180 | 58 |

The shared output window lasted 2.704 seconds. All decoders exited successfully and the scoped kernel journal had zero faults. The lab verified the saved kernel, Stage 2 and boot selection and released the J473 aliases at 06:42 AEDT. The test used the installed media packages and left the package state unchanged.

Lab evidence is retained in `traces/codec/20261211-j473-mixed-avd-follow.K22rZfH0/saved-triple`.
