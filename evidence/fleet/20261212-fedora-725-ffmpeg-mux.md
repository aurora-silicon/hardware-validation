# H.264 and HEVC muxing on six Macs

[Board reports and test details](https://github.com/aurora-silicon/fedora-aurora/pull/725) cover focused arm64 builds from the Fedora 44 and 45 recipes at `9c0db464f6fd170a0bd43e9de68a83f9ed3b7f09`. The [independent review](https://github.com/aurora-silicon/fedora-aurora/pull/725#pullrequestreview-6309744668) reproduced the six modified source files from the source RPM patches. Signed binary packages and a default-install test remain outstanding.

## Packet checks on saved systems

Each build exercised two encoders (H.264 and HEVC), two containers (MP4 and Matroska), and three frame counts (0, 1 and 4). Nonempty cases required the expected codec, packet count and header data. Empty cases required an explicit missing-header error and zero output bytes. All 144 cases met those expectations. The probe checks packets independently of software decoding.

| Mac | Kernel revision | Stage 2 SHA-256 prefix | F44 | F45 | Probe |
| --- | --- | --- | ---: | ---: | --- |
| J473 | `a83e69cc592b` | `709609aba7dc` | 12/12 | 12/12 | Installed |
| J413 | `38bfb6b2bd37` | `966f61ce4a54` | 12/12 | 12/12 | Isolated |
| J615 | `923daa93ee74` | `ac4bd9b3b408` | 12/12 | 12/12 | Isolated |
| J713 | `3ab95c81a636` | `3c491419e1bf` | 12/12 | 12/12 | Installed |
| J316s | `8b06c2bae9f9` | `56721edc59e8` | 12/12 | 12/12 | Isolated |
| J616s | `876e1144deec` | `e4d46b627949` | 12/12 | 12/12 | Isolated |

The saved state matched before and after each run. SELinux was enforcing, no next boot was set and there were zero failed services. The isolated probe was built from the F45 sources. J413 required video group access for the test process at the greeter. Its installed OpenH264 decoder failed to initialize. J713's installed probe omitted decoded HEVC frame counts, so the test counts packets. J316s passed F44, hit the combined deadline during F45 and then passed a separate F45 run.

## J473 4K output checks

The installed build originally succeeded for MP4 and failed all three VA-API Matroska cases. On the prepared builds, both containers produced output for H.264 High, HEVC Main and HEVC Main 10. Rechecking the saved files against the installed MP4 controls gave matching coded slices and software-decoded frame hashes for all 144 frames across the two releases. All three F45 VA-API MP4 files matched the installed MP4 files byte for byte.

Direct V4L2 Matroska output matched the corresponding MP4 controls on 26 of 26 frames. The 16 empty VA-API and V4L2 jobs reported the expected missing-header error and wrote zero bytes. These results compare Linux encoder outputs across containers. They do not establish macOS parity.
