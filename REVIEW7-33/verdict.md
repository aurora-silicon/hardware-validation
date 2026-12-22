Verdict: MERGE at 5244db5a823647329a3459f62b706799c0953c7c

Checked: each of the 7 promoted rows now has evidence that closes the gap its old note named:
- j274/j313 ane: an inference run (20/20 bit-exact against a golden hash).
- j274/j313 video: HEVC added, with all three codecs bit-exact against a software decode.
- j274 video-enc: HEVC added (52 dB Y). Going to `working` without MCTF matches the other M1 rows.
- j873g video-enc: HEVC fixed by #5346, and MCTF run through #5347.
- j274 gpu: an exact-pixel GL FBO render plus a Vulkan buffer fill. That is the same level as j313's existing `working` gpu row (vkcube plus glxgears).

Both linux PRs cited for j873g are merged and are the heads I reviewed. The hv `check` job passes.

Follow-ups:
- j873g video-enc records `kernel: 4688a2296d3b` (the #5347 merge on main), but the log shows two separate PR-head builds (`-ave-hevc+` at c2a74b86 and `-mctf+` at 7cd1e13a), neither containing the other. A single run on a main build that includes both would make the kernel field exact.
- j274 still uses the local build name `7.3.0-j274-sleep+` as its kernel.
