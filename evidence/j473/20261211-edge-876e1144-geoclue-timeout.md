# J473 GeoClue timeout in the 07:01 Edge trial

The J473 Mac mini ran the guarded fleet trial `c12110701-876e1144` with Linux `876e1144deec58be2475d80f902029c0c0432b1a` and Aura Stage 2 `dev-9616d5cd02a5`. The saved baseline had no failed units. During the trial, `geoclue.service` was the sole failed unit. An independent readback reported `Result=timeout`, `ExecMainCode=2` and `ExecMainStatus=15`, with `geoclue2-2.8.2-2.fc45.aarch64` and `aurora-platform-core-44-56.fc45.noarch` installed.

Both boots had one HDMI connector and Wi-Fi disconnected. On the trial, GPU smoke passed 3/3, the Mesa overlay smoke passed 2/2 and s2idle completed one 22-second round trip. The fleet gate failed on the GeoClue unit and started the saved-state reboot at 07:09 AEDT. This single trial leaves the cause of the timeout open. The earlier board record also captures a J473 GeoClue failure on a different kernel.

Lab evidence is retained under `traces/boot/20261211-fleet-cadence/j473-c12110701-876e1144` and `traces/wifi-bt/20261211-j473-post-fix-qualification.449KGPp0`. [Exact Linux build](https://github.com/aurora-silicon/linux/actions/runs/48614616166) · [Earlier J473 GeoClue result](20261209-edge-c12090520-d781b827.log)
