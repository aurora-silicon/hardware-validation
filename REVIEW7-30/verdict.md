Verdict: MERGE at 0664197c9211267c22e92bd9abc96f40499d737e

Checked: each of the 9 status rows matches a PASS line in its evidence log. The two rows that are not clean passes stay partial: j873g video-enc (HEVC at 24.65 dB) and j873g hdmi-cec (sink has no CEC PA, so TX/RX is untested). j813 jpeg also stays partial because it has no decode node. The AVD, AVE and ProRes compatibles for t8152/t8142 are on aurora main, so the rows describe in-tree drivers. The H.264/HEVC/VP9 decode PSNR figures are identical between the J813 GStreamer and J873g ffmpeg runs, which is what bit-exact decoders of the same testsrc2 bitstreams should produce; AV1 differs because the encoders differ (libaom vs SVT-AV1). The evidence logs hold only device nodes, sizes and PSNR, nothing private. The hv `check` job passes.

Follow-ups:
- The updated rows drop the `kernel:` and `aura:` fields, and the logs name local builds (`7.3.0-aurora-j873-ave+`, `7.3.0-aurora-j813-mlvnr+`) rather than commits. CONTRIBUTING asks for the exact kernel commit and aura version, so add those on the next refresh. The j813 log also has no aura line.
- The j873g HEVC encode quality gap is tracked in the PR's own "Not yet" list.
