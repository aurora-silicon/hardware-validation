Verdict: MERGE at e13f187f540b15f2278a2f8adba2dc48aef35c59

Checked:
- Each of the 17 status/j274.yml rows matches its section in evidence/j274/20261209-board-rows.log, and the states fit what was run.
  - working: tg3 1000/full with a gateway ping; nvme 64 MiB write+fsync with a sha256 match; PMU cycles and instructions on both clusters; macsmc_hwmon readings and both RTCs; JPEG encode/decode round-trip; FL1100 xHCI with both root hubs.
  - partial: ane, gpu (headless, enumeration only), hdmi-out (mode set at boot, monitor since unplugged), nvram (read-only), video (HEVC untested) and video-enc. Each says what wasn't exercised.
- Redaction: I found no MAC addresses, IPs, UUIDs, serials, SSIDs or host paths. The hostname in the uname line is `<redacted>`.
- The other deleted lines are only the regenerated rendered cells and counts. No other board's row changed.
- CI at this head: `check` passes.

Follow-ups (not blocking):
- The kernel field on all 17 rows is `7.3.0-j274-sleep+`, a local dirty build (#7, built Dec 7) with no commit. CONTRIBUTING asks for the exact kernel commit and a test of the default install. Please run `hv set` with the source commit (and the base Edge/nightly if it carries extra sleep patches). Most rows here (cpufreq, ethernet, nvme, smc, PMU) won't depend on those patches, but a reader of the board page can't tell that now.
- The rows record aura 1.0.0b20, but the log's boot chain shows Stage 2 is 1.0.0b19-ga45692f2 (b20 is Stage 1). The j313 rows record the Stage 2 version. Please record the same here, or name both stages.
- usb-a counts as working on enumeration at boot alone. A short read from a USB-A storage device would back that up.
