Verdict: REQUEST_CHANGES at 4b0eb30b6de0651ec463da750d7c97b915027a6a

Failure: `status/j274.yml` sets `display-audio: working` on evidence that `aplay -D plughw:{8,9},0 ... /dev/zero` returned rc=0. That command sends zero samples, so it passes just as well when the DCP audio path accepts PCM and outputs nothing; nothing in the log shows audio reaching the sink. The repo already classifies this exact evidence as `partial`:
- j473: "completes silent 1 s 48 kHz stereo ... PCM playback (rc=0)";
- k114s: "Prior silent PCM";
- j873g, from the same author: "audible sink playback not separately verified".

Every `working` display-audio row (j316s, j413, j516s, j700, j713, j773g) has line-out capture or a multichannel run. As written, this row would be the first `working` display-audio entry with no signal at the sink. The fix is to set it to `partial` with a note like j473's, or to attach a capture of a non-zero tone.

Checked, and fine as they are:
- j274 ext-display, ext-display-max, hdmi-out and usb-pd match the DRM state, hot-plug, mode-set and typec lines in the log.
- j313 scaler is on merged 828e7479 with three exact-pixel M2M cases and no DART faults.
- j873g reboot correctly stays `partial`.
- j313 video-enc going to `working` without MCTF matches how j413, j473, j615 and j700 are recorded.

Follow-ups (non-blocking):
- j313 HEVC chroma is far below luma (U 38.7 / V 34.5 dB against Y 53.6, at 38 KB for a 2 Mbps target), while H.264 on the same source holds U/V around 54 dB. That is worth a look before the row is cited as a quality reference.
- The j274 kernel field is a local build name (`7.3.0-j274-sleep+`), not a commit.
