# K114s camera-denoise #30 pre-capture configuration

Before any capture, K114s reported no sensor data. The packaged daemon's configuration check found no board profile with the installed configuration. With the proposed `boards.conf` at `f438df35d783134b35e4c77c062936b3c57ac211`, the same daemon selected `apple,k114s` from the board fallback.

The owner reported 13/13 configuration tests passing. Live framing before first capture and moving-face behavior remain to be checked.

The signed squash landing `3e9afc483fa1ca5108de7ced760a368ab85aecb8` matches all three reviewed file blobs. Desk View and live Center Stage remain partial. [Camera-denoise landing](https://github.com/aurora-silicon/camera-denoise/commit/3e9afc483fa1ca5108de7ced760a368ab85aecb8)

[Contributor configuration check](https://github.com/aurora-silicon/camera-denoise/pull/30) · [Independent review](https://github.com/aurora-silicon/camera-denoise/pull/30#pullrequestreview-6292775670)
