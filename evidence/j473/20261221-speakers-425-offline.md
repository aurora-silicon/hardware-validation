# 20261221-j473-speakers: cause of the 12-18 grant release (offline, no sound)

- What: why the 2026-12-18 speaker row stopped with "speaker device error, grant released after 185 ms" (speakerguardd#425).
- How: J473, saved kernel 07adaadd, Aura dev-8785b07e4bf4, speakerguardd-v2 0.75 (b9a33b4c). Read-only: persistent journal of the 12-18 row boot, logind seat state now, /dev/snd ACLs. No playback, no PCM opens.
- Result:
  - On the 12-18 row boot a gdm greeter session ran alongside the user session and the row harness drove the greeter's display. At the grant PipeWire's speaker sink failed to open the speaker PCM with ENODEV, the engine stopped beating and the supervisor released after 185 ms with the PCM still closed. This matches the greeter-holds-seat0 case in speakerguardd#425. Nothing reached the amps.
  - speakerguardd#436 (merged 2026-12-20) withholds grants while the sink reports an error and closed #425. The Mac still runs 0.75 without it.
  - Now seat0 belongs to the active user session (no greeter) and the user has access to the speaker PCM and control device, so the acoustic re-row can run in the next authorized sound window.
- State: partial (unchanged until an acoustic row). Tainted: no.
