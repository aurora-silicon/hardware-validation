Verdict: MERGE at 1a629367c43925d68c6c54d2ce6a800586454818

Checked: every row matches its evidence log.
- j813 gpu-neural: cooperative_matrix rev 2, and matrixmuladd f16/s8/u8 3/3 Pass.
- j813 gpu-rt-mesh: mesh_shader smoke 61/67, ray_query misc 52/52 and ray_tracing_pipeline misc 103/113, each with 0 Fail, and 0 GPU faults, on Mesa aurora-wip 3ad95d9c1dce, as cited.
- j813 center-stage: `partial`. Full-resolution 2024x2024 NV12 captures are real (5 frames, 31,088,640 B = 5 x 2024 x 2024 x 1.5, non-zero), and auto-framing / Desk View is marked not exercised.
- j813 touchid-internal: `partial`. SEP diag ready/online/attached and the fprintd device are present, and enrol/unlock is marked not done.
- The j313 ane hunk only reflows the note.
- All feature keys exist in Features.md for these boards.

Follow-ups (non-blocking): j313 speakers is `working` on 1 s of S16 silence through PipeWire (protection granted/released, bypass -EIO, 4 sense switches). Speaker precedent is mixed. j613, j813 and j873g are `working` on supervision-only evidence, while j516c is `partial` for "silent check only, no audible playback run" and the audible rows (j316c, j615, j616s) play noise and a sweep. A short noise or sweep run at low volume would put j313 with the audible rows. The j813 kernel field is a commit on a local build (7.3.0-aurora-j813-mlvnr+).
