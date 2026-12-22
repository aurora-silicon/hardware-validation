Verdict: MERGE at 7b27530fb3dbe54b9104aca2b10ce037d027f20d

Checked:
- j873g: perf-pmu, scaler and nfc cite linux#5317, #5276 and #5278, and all three are merged. hdmi-out cites the aura#621 comment (1920x1200, link 0x1e x4, kept across s2idle). nvram and display-audio are partial and say what wasn't exercised. Each row matches its section in evidence/j873g/20261209-wave2-rows.log.
- j813: sep (ready in 1437 ms, 12 endpoints, xART writes, trusted keys, hwrng read), camera (3 frames streamed from apple-isp), cpuidle (apple_idle residency) are working. nvram and usb are partial. Each matches evidence/j813/20261209-wave2-rows.log.
- The nfc row (working on "bound") meets the bar the repo already uses for this feature ("NFC (Stockholm, Apple Pay controller on SPMI)"): j413, j713, j616s and j615 are working on "driver enumerated".
- Redaction: I found no MAC addresses, IPs, UUIDs, serials, SSIDs or host paths in either log. The remaining deleted lines are regenerated rendered cells and counts only.
- CI at this head: `check` passes.

Follow-ups (not blocking):
- #5278's own bring-up line reads "NCI 1.0 controller ... 0 RF interfaces; parked off". So the j873g controller answers NCI init but reports no RF interface. That's worth a word in the nfc note so nobody reads ✅ as tag reading.
- The kernel fields are local builds (7.3.0-aurora-j873-ave+, 7.3.0-aurora-j813-mlvnr+), recorded by commit. That's fine, but if those commits carry anything beyond main, a note saying so would help.
- The scaler row's log line only says "conversions verified". An output check (frame size or checksum against a CPU conversion) would make it stand on its own; today it relies on #5276's row.
- cpuidle labels both state0 and state1 as "WFI"; on apple_idle, state1 is the deeper one. Cosmetic.
