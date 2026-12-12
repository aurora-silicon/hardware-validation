# K114s Acer DisplayPort output in GNOME Shell

On 12 December 2026 the QG270 S3 was the automatic default at the GNOME
login screen. To test a real change, I made a temporary silent null sink
the default, opened the System menu and then Sound Output, and selected
**QG270 S3 – DisplayPort**. GNOME switched the default to the exact
PipeWire node backed by the connected display PCM.

| Check | Result |
| --- | --- |
| Saved Edge kernel and Aura | 3d1b89eef820 and dev-b93a92cf49ae |
| GNOME Shell, PipeWire and WirePlumber | 50.6-1.fc44.aurora12, 1.6.11-1.fc44.aurora5 and 0.5.19-1.fc44 |
| DP-2 | Enabled, 256 EDID bytes, valid base checksum, QG270 S3 |
| Apple USB-C DisplayPort | Card 9, jack on, ELD QG270 S3, one audio descriptor |
| PipeWire product and sink description | Both QG270 S3 |
| Default before menu selection | `pw_monitor_silence` |
| Default after pressing Enter on the focused item | `alsa_output.platform-audio-controller-2.HiFi__HDMI1__sink` |

I verified visibility and keyboard focus with AT-SPI before each Enter.
The test removed the null sink, cleared the temporary configured choice
and verified that the original automatic default returned. The PCM stayed
closed. The saved kernel matched the running kernel, GRUB reported boot
success with no next entry, SELinux was enforcing and no units failed.

This tests switching in the GNOME Shell greeter. The logged-in desktop and
native HDMI still need selection checks. HDMI was disconnected here.
The [separate playback runs](20261211-pipewire-monitor-audio.log) measured
618 continuous seconds on each monitor with zero PipeWire errors and no
sampled XRUNs on 0bb278a539f2. No audio played during the selector check.
