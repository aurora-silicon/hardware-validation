# J473 Fedora 45 .2 libavcodec decode and encode A/B

J473 used saved Linux a83e69cc592b0fe3ac1d5943d602f7aff91ceb1b with firmware 27.2. The candidate process loaded only the libavcodec ELF from the signed Fedora 45 .2 libavcodec-freeworld 9.0.2-4.fc45.aurora3 AArch64 package. The package SHA-256 was `92d9f92db7a06bba2da8715409295b2c3afe3d287b641780bda965fa767cc65e` and the loaded ELF SHA-256 was `abe3d0cf18df67b7a3f1945493cff98f52db910e4ceae333ffb10819f493029c`.

- Decode and playback. FFmpeg hardware decode matched 36/36 reference frame hashes in each arm across the 4K H.264 High 10, HEVC Main 10 and VP9 Profile 2 fixtures. With audio disabled, mpv selected VA-API and exited successfully for all three fixtures in each arm.
- Encode. For 12 frames of 3840 × 2160 NV12 at 4 Mbit/s with zero B frames, hardware H.264 High and HEVC Main candidate Annex B streams each matched the installed control byte for byte. Independent decode-back matched all 24 frame MD5s and the scoped kernel journal had zero faults.

The lab removed the temporary runtime, verified the saved state and released the J473 aliases at 06:56 and 06:57 AEDT. Qualification of a normal package transaction remains with the package owner. Lab evidence is retained in `traces/codec/20261211-j473-f45-point2-follow.wSTNbZG6`. [Signed Fedora 45 .2 release](https://github.com/aurora-silicon/fedora-aurora/releases/tag/testing-f45-20261210.2)
