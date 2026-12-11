# 07:00 Edge fleet qualification on 2026-12-12

The 07:00 one-shot slot tested Linux `eb9e415e3b1f88b404404620753ef3b8322cf94a`, Aura Stage 2 `d25b81542a13` with the matching board device trees, and Mesa `4c4d605e5b20`. The slot ran with promotion off. [Linux Edge build](https://github.com/aurora-silicon/linux/actions/runs/48840054236)

| Board | Slot verdict | USB root hubs on saved baseline / initial trial / trial wake |
| --- | --- | --- |
| J413 | Smoke passed | 0 / 0 / 2 |
| J316s (M1 Pro) | Smoke passed | 0 / 2 / 2 |
| J615 | Smoke passed | 4 / 0 / 2 |
| J713 | Smoke passed | 2 / 2 / 2 |
| J473 | Smoke passed | 6 / 4 / 4 |
| J616s | Skipped before staging for hands-on work | Not sampled in this slot |

The J473 trial already had four root hubs before sleep, with its first port in USB device data role. Three attached USB devices remained enumerated in the observed samples. Both displays stayed connected. J473 returned to its saved kernel after the trial. A matched-role, per-port peripheral test remains pending. The table records smoke verdicts and observed USB topology. Promotion and USB acceptance are tracked by the hardware owners.

Two read-only observations on J473's saved kernel `a83e69cc` with matching command lines showed different USB topology at comparable boot uptime. The earlier boot reached six USB roots with both ports in host role by 880 seconds. The restored boot still had four roots and port 0 in USB device data role at 907 seconds, with no peer retries, discoveries, root registrations or removals over the last 300 seconds of that sample. Both topologies therefore occurred on the saved kernel. The matched-role peripheral test remains open.
