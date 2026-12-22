# J615 Microphone Continuity Refresh on `7.3.0-79` (2026-12-22)

- **Host:** `j615` (MacBook Air 15" M3, `apple,j615`, `T8122`, FW `27.2`)
- **Kernel & Stage 2:** `7.3.0-79.fc45.aurora.aarch64` (`5d87fa79150a`, saved default, unmodified cmdline, `boot_id=0f0f3b8e-38c3-40a2-bc7f-6b6a222a26f4`), Stage 2 `dev-8785b07e4bf4`
- **Packages:**
  - `speakerguardd-v2-1.0.0~alpha.2-0.90.20261221git8fda6b077471.fc45.aarch64`
  - `aurora-audio-4.1-34.fc45.noarch`
  - `pipewire-1.6.12-1.fc45.aurora2.aarch64`
- **Health & Safety:** SELinux `Enforcing`, `0` failed units, stock generated PipeWire graph (`sha256: f878dc9bff04ea98e2f8f1c6a489fccd4c11f68159f73945c900ad69c6a6e586`), `sgv2.hold.j615` (`node.driver=true`, `node.group=sgv2.pregrant.j615`), `sgv2-speakers` `tid=3003` `SCHED_RR/20`, `5` `data-loop` threads `RR/20`, zero audible playback (`sgv2.voicing.j615` `Volume: 0.00 [MUTED]`, `/dev/zero` only, no room audio saved).

## Continuity Result

- **Raw mic cycles (`48 kHz`):** `891` (`1024`-frame cycles only, `0` non-1024)
- **Nominal vs captured frames:** `912,384 == 912,384` (`19.008 s`, `902,056` non-zero samples)
- **Post-start zero runs >= 10 ms (`480` frames):** `0` (only initial stream-open `start=0` `66.77 ms` warmup)
- **Hold / speaker profiler cycles:** `133` / `1,207`
- **Max driver / follower xruns:** `0` / `0` across mic, hold, and speaker drivers
- **Protection transitions:** `4/4` (`Speaker protection granted` -> `withdrawn` x2 during two muted `/dev/zero` cycles)

Lab trace: `traces/perf/20261222-j615-79-mics-bench/run.log`.
