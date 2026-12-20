# Board standardization Wall of Shame

Pick a checkbox, follow the source at the pinned revision, then check the board’s validation evidence. Scores count cleanup sites. See the validation pages for hardware support.

Sources are [Linux `d40edc878e72ff0e2903bd1e63ce23784cc09180`](https://github.com/aurora-silicon/linux/tree/d40edc878e72ff0e2903bd1e63ce23784cc09180) and [Aura `1ff10058ea81b740d5f5f9b2563bf6006294b47e`](https://github.com/aurora-silicon/aura/tree/1ff10058ea81b740d5f5f9b2563bf6006294b47e). See [scope and regeneration](docs/board-audit.md).

Follow the J713 cleanup. [Find the radio by its PCIe mapping](https://github.com/aurora-silicon/linux/commit/bc931ac277) and [MTP by its IOMMU link](https://github.com/aurora-silicon/linux/commit/1e248a479b). Keep stream, IRQ, ownership and firmware checks. [Leave palm policy to the classifier](https://github.com/aurora-silicon/linux/commit/13c62a0270f6) and keep physical units in DT.

## Ranked cleanup queue

**Outside DT · 135** board-specific code targets. **Device tree · 21** inconsistencies including disabled devices. [Burn-down history](wall_of_shame_history.json)

| Board | SoC | Total | DT | Kernel quirks | Aura | Disabled |
|---|---|---:|---:|---:|---:|---:|
| [J613](#j613) | T8122 | 40 | 1 | 23 | 16 | 0 |
| [J615](#j615) | T8122 | 9 | 1 | 4 | 4 | 0 |
| [J713](#j713) | T8132 | 9 | 2 | 4 | 3 | 0 |
| [J700](#j700) | T8140 | 8 | 0 | 6 | 2 | 0 |
| [J714S](#j714s) | T6050 | 7 | 0 | 7 | 0 | 0 |
| [J873G](#j873g) | T8152 | 7 | 2 | 0 | 5 | 0 |
| [J514S](#j514s) | T6030 | 6 | 0 | 1 | 5 | 0 |
| [J604](#j604) | T8132 | 5 | 2 | 2 | 1 | 0 |
| [J715](#j715) | T8132 | 5 | 2 | 2 | 1 | 0 |
| [J516C](#j516c) | T6031 | 4 | 0 | 2 | 2 | 0 |
| [J516S](#j516s) | T6030 | 4 | 0 | 2 | 2 | 0 |
| [J614S](#j614s) | T6040 | 4 | 0 | 0 | 4 | 0 |
| [J775C](#j775c) | T6050 | 4 | 4 | 0 | 0 | 0 |
| [J474S](#j474s) | T6020 | 3 | 0 | 0 | 3 | 0 |
| [J475C](#j475c) | T6021 | 3 | 0 | 0 | 3 | 0 |
| [J514C](#j514c) | T6031 | 3 | 0 | 2 | 1 | 0 |
| [J704](#j704) | T8142 | 3 | 1 | 2 | 0 | 0 |
| [J813](#j813) | T8142 | 3 | 1 | 0 | 2 | 0 |
| [J274](#j274) | T8103 | 2 | 0 | 0 | 2 | 0 |
| [J375C](#j375c) | T6001 | 2 | 0 | 0 | 2 | 0 |
| [J575C](#j575c) | T6041 | 2 | 0 | 1 | 1 | 0 |
| [J623](#j623) | T8132 | 2 | 0 | 2 | 0 | 0 |
| [J624](#j624) | T8132 | 2 | 0 | 2 | 0 | 0 |
| [J716S](#j716s) | T6050 | 2 | 0 | 2 | 0 | 0 |
| [J773G](#j773g) | T8132 | 2 | 0 | 2 | 0 | 0 |
| [J804](#j804) | T8152 | 2 | 2 | 0 | 0 | 0 |
| [J180D](#j180d) | T6022 | 1 | 0 | 0 | 1 | 0 |
| [J293](#j293) | T8103 | 1 | 0 | 0 | 1 | 0 |
| [J473](#j473) | T8112 | 1 | 0 | 0 | 1 | 0 |
| [J475D](#j475d) | T6022 | 1 | 0 | 0 | 1 | 0 |
| [J493](#j493) | T8112 | 1 | 0 | 0 | 1 | 0 |
| [J575D](#j575d) | T6032 | 1 | 0 | 0 | 1 | 0 |
| [J614C](#j614c) | T6041 | 1 | 0 | 0 | 1 | 0 |
| [J616C](#j616c) | T6041 | 1 | 0 | 0 | 1 | 0 |
| [J714C](#j714c) | T6050 | 1 | 0 | 0 | 1 | 0 |
| [J716C](#j716c) | T6050 | 1 | 0 | 1 | 0 | 0 |
| [J773S](#j773s) | T6040 | 1 | 0 | 0 | 0 | 1 |
| [J815](#j815) | T8142 | 1 | 1 | 0 | 0 | 0 |
| [J833CT](#j833ct) | T8152 | 1 | 1 | 0 | 0 | 0 |
| [J273A](#j273a) | T8027 | 0 | 0 | 0 | 0 | 0 |
| [J313](#j313) | T8103 | 0 | 0 | 0 | 0 | 0 |
| [J314C](#j314c) | T6001 | 0 | 0 | 0 | 0 | 0 |
| [J314S](#j314s) | T6000 | 0 | 0 | 0 | 0 | 0 |
| [J316C](#j316c) | T6001 | 0 | 0 | 0 | 0 | 0 |
| [J316S](#j316s) | T6000 | 0 | 0 | 0 | 0 | 0 |
| [J375D](#j375d) | T6002 | 0 | 0 | 0 | 0 | 0 |
| [J413](#j413) | T8112 | 0 | 0 | 0 | 0 | 0 |
| [J414C](#j414c) | T6021 | 0 | 0 | 0 | 0 | 0 |
| [J414S](#j414s) | T6020 | 0 | 0 | 0 | 0 | 0 |
| [J415](#j415) | T8112 | 0 | 0 | 0 | 0 | 0 |
| [J416C](#j416c) | T6021 | 0 | 0 | 0 | 0 | 0 |
| [J416S](#j416s) | T6020 | 0 | 0 | 0 | 0 | 0 |
| [J433](#j433) | T8122 | 0 | 0 | 0 | 0 | 0 |
| [J434](#j434) | T8122 | 0 | 0 | 0 | 0 | 0 |
| [J456](#j456) | T8103 | 0 | 0 | 0 | 0 | 0 |
| [J457](#j457) | T8103 | 0 | 0 | 0 | 0 | 0 |
| [J504](#j504) | T8122 | 0 | 0 | 0 | 0 | 0 |
| [J514M](#j514m) | T6034 | 0 | 0 | 0 | 0 | 0 |
| [J516M](#j516m) | T6034 | 0 | 0 | 0 | 0 | 0 |
| [J616S](#j616s) | T6040 | 0 | 0 | 0 | 0 | 0 |
| [J775D](#j775d) | T6050 | 0 | 0 | 0 | 0 | 0 |
| [J873S](#j873s) | T6050 | 0 | 0 | 0 | 0 | 0 |
| [K114C](#k114c) | T6050 | 0 | 0 | 0 | 0 | 0 |
| [K114S](#k114s) | T6050 | 0 | 0 | 0 | 0 | 0 |
| [K116C](#k116c) | T6050 | 0 | 0 | 0 | 0 | 0 |
| [K116S](#k116s) | T6050 | 0 | 0 | 0 | 0 | 0 |

## Checklists

One point per board, file and repair target. Line numbers after the first link are additional sites in the same file. Shared TODOs, uncertain matches and loader checks are outside the score. Zero means no scored match in this scan. See coverage on each board.

### J613

[Hardware and validation](Boards/j613.md) · LCD (IPS) · 1080p FaceTime HD · 4 speakers · compare J433

- [ ] **Aura** [`aura:src/kboot.c:6617`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/kboot.c#L6617) (also 7263) — Board ID gate or table. Match the device capability or firmware interface. Test both sides of the gate.
- [ ] **Aura** [`aura:src/kboot.c:6601`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/kboot.c#L6601) — Board-specific binding `apple,j613-25g83-dcpext-boot-state`. Use a capability binding with legacy read support.
- [ ] **Aura** [`aura:src/kboot.c:6605`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/kboot.c#L6605) (also 7003) — Board-specific binding `apple,j613-25g83-dcpext-handoff`. Use a capability binding with legacy read support.
- [ ] **Aura** [`aura:src/kboot.c:6612`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/kboot.c#L6612) (also 7188) — Board-specific binding `apple,j613-25g83-mapping-handoff`. Use a capability binding with legacy read support.
- [ ] **Aura** [`aura:src/kboot_display_handoff.c:381`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/kboot_display_handoff.c#L381) — Board ID gate or table. Match the DCP route and firmware profile. Test takeover and fallback.
- [ ] **Aura** [`aura:src/kboot_display_handoff.c:2572`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/kboot_display_handoff.c#L2572) — Board-specific binding `apple,j613-25g83-display-clock-adt`. Use a capability binding with legacy read support.
- [ ] **Aura** [`aura:src/kboot_display_handoff.c:391`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/kboot_display_handoff.c#L391) — Board-specific binding `apple,j613-25g83-mapping-handoff`. Use a capability binding with legacy read support.
- [ ] **Aura** [`aura:src/kboot_display_handoff.c:408`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/kboot_display_handoff.c#L408) — Board-specific binding `apple,j613-25g83-profile`. Use a capability binding with legacy read support.
- [ ] **Aura** [`aura:src/kboot_gpu.c:3163`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/kboot_gpu.c#L3163) — Board ID gate or table. Select by GPU ID and firmware power profile. Check unsupported variants still fail closed.
- [ ] **Aura** [`aura:src/kboot_gpu.c:5602`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/kboot_gpu.c#L5602) — Board-specific binding `apple,j613-25g83-profile`. Use a capability binding with legacy read support.
- [ ] **Aura** [`aura:src/kboot_gpu.c:2457`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/kboot_gpu.c#L2457) — Board-specific binding `apple,j613-gpu-power-model`. Use a capability binding with legacy read support.
- [ ] **Aura** [`aura:src/kboot_gpu26.c:785`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/kboot_gpu26.c#L785) — Board-specific binding `apple,j613-25g83-gpu-handoff`. Use a capability binding with legacy read support.
- [ ] **Aura** [`aura:src/kboot_gpu26.c:751`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/kboot_gpu26.c#L751) — Board-specific binding `apple,j613-25g83-profile`. Use a capability binding with legacy read support.
- [ ] **Aura** [`aura:src/payload_profile.h:24`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/payload_profile.h#L24) — Board ID gate or table. Validate the handoff record format and DCP firmware before activating the profile.
- [ ] **Aura** [`aura:src/payload_profile.h:21`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/payload_profile.h#L21) — Board-specific binding `apple,j613-25g83-profile`. Use a capability binding with legacy read support.
- [ ] **Aura** [`aura:src/t8122_25g83.h:15`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/t8122_25g83.h#L15) — Board ID gate or table. Validate the handoff record format and DCP firmware before activating the profile.
- [ ] **DT** [`linux:arch/arm64/boot/dts/apple/t8122-j613-dcp-25g83.dtsi:13`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8122-j613-dcp-25g83.dtsi#L13) — `dcp` uses `apple,j613-25g83-profile`. Describe the required capability in a shared binding and keep old DTBs working.
- [ ] **Kernel** [`linux:drivers/gpu/drm/apple/dcp.c:8834`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/apple/dcp.c#L8834) — Board ID gate or table. Match the DCP route and firmware profile. Test takeover and fallback.
- [ ] **Kernel** [`linux:drivers/gpu/drm/apple/dcp.c:8835`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/apple/dcp.c#L8835) — Board-specific binding `apple,j613-25g83-dcpext-handoff`. Use a capability binding with legacy read support.
- [ ] **Kernel** [`linux:drivers/gpu/drm/apple/dcp.c:9143`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/apple/dcp.c#L9143) (also 9148) — Board-specific binding `apple,j613-25g83-profile`. Use a capability binding with legacy read support.
- [ ] **Kernel** [`linux:drivers/gpu/drm/apple/iomfb_v26_6.c:133`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/apple/iomfb_v26_6.c#L133) — Board ID gate or table. Match the DCP route and firmware profile. Test takeover and fallback.
- [ ] **Kernel** [`linux:drivers/gpu/drm/apple/iomfb_v26_6.c:135`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/apple/iomfb_v26_6.c#L135) (also 146) — Board-specific binding `apple,j613-25g83-mapping-handoff`. Use a capability binding with legacy read support.
- [ ] **Kernel** [`linux:drivers/gpu/drm/apple/iomfb_v26_6.c:721`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/apple/iomfb_v26_6.c#L721) (also 722) — Board-specific binding `apple,j613-25g83-profile`. Use a capability binding with legacy read support.
- [ ] **Kernel** [`linux:drivers/gpu/drm/apple/j613-25g83.h:12`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/apple/j613-25g83.h#L12) — Board-specific binding `apple,j613-25g83-mapping-handoff`. Use a capability binding with legacy read support.
- [ ] **Kernel** [`linux:drivers/gpu/drm/apple/j613_dcp_activate.c:39`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/apple/j613_dcp_activate.c#L39) (also 358, 497) — Board ID gate or table. Match the DCP route and firmware profile. Test takeover and fallback.
- [ ] **Kernel** [`linux:drivers/gpu/drm/apple/j613_dcp_activate.c:381`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/apple/j613_dcp_activate.c#L381) (also 382) — Board-specific binding `apple,j613-25g83-dcpext-boot-state`. Use a capability binding with legacy read support.
- [ ] **Kernel** [`linux:drivers/gpu/drm/apple/j613_dcp_activate.c:377`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/apple/j613_dcp_activate.c#L377) — Board-specific binding `apple,j613-25g83-dcpext-handoff`. Use a capability binding with legacy read support.
- [ ] **Kernel** [`linux:drivers/gpu/drm/apple/j613_dcp_activate.c:532`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/apple/j613_dcp_activate.c#L532) (also 533) — Board-specific binding `apple,j613-25g83-display-clock-adt`. Use a capability binding with legacy read support.
- [ ] **Kernel** [`linux:drivers/gpu/drm/apple/j613_dcp_activate.c:292`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/apple/j613_dcp_activate.c#L292) (also 402) — Board-specific binding `apple,j613-25g83-pmp-report`. Use a capability binding with legacy read support.
- [ ] **Kernel** [`linux:drivers/gpu/drm/apple/j613_dcp_activate.c:512`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/apple/j613_dcp_activate.c#L512) (also 523, 524) — Board-specific binding `apple,j613-25g83-profile`. Use a capability binding with legacy read support.
- [ ] **Kernel** [`linux:drivers/gpu/drm/asahi/m3/m3_thermal_policy.rs:18`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/asahi/m3/m3_thermal_policy.rs#L18) — Board ID gate or table. Select by GPU ID and firmware power profile. Check unsupported variants still fail closed.
- [ ] **Kernel** [`linux:drivers/gpu/drm/asahi/m3/t8122_admission.rs:72`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/asahi/m3/t8122_admission.rs#L72) — Board ID gate or table. Select by GPU ID and firmware power profile. Check unsupported variants still fail closed.
- [ ] **Kernel** [`linux:drivers/hwmon/apple-pmp-j613-hwmon.c:233`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/hwmon/apple-pmp-j613-hwmon.c#L233) — Board ID gate or table. Select the provider by advertised keys and power domains. Verify limits on a sibling.
- [ ] **Kernel** [`linux:drivers/pmdomain/apple/pmp-report.c:1313`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/pmdomain/apple/pmp-report.c#L1313) — Board ID gate or table. Select the provider by advertised keys and power domains. Verify limits on a sibling.
- [ ] **Kernel** [`linux:drivers/pmdomain/apple/pmp-report.c:1038`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/pmdomain/apple/pmp-report.c#L1038) (also 1308, 1314) — Board-specific binding `apple,j613-25g83-pmp-report`. Use a capability binding with legacy read support.
- [ ] **Kernel** [`linux:drivers/soc/apple/display-gate.c:4506`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/soc/apple/display-gate.c#L4506) — Board ID gate or table. Match the DCP route and firmware profile. Test takeover and fallback.
- [ ] **Kernel** [`linux:drivers/soc/apple/display-gate.c:4508`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/soc/apple/display-gate.c#L4508) — Board-specific binding `apple,j613-25g83-profile`. Use a capability binding with legacy read support.
- [ ] **Kernel** [`linux:drivers/soc/apple/j613-display.c:60`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/soc/apple/j613-display.c#L60) (also 74, 84, 99, 140) — Board ID gate or table. Match the DCP route and firmware profile. Test takeover and fallback.
- [ ] **Kernel** [`linux:drivers/soc/apple/j613-display.c:102`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/soc/apple/j613-display.c#L102) (also 151) — Board-specific binding `apple,j613-25g83-profile`. Use a capability binding with legacy read support.
- [ ] **Kernel** [`linux:drivers/soc/apple/profile.rs:1184`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/soc/apple/profile.rs#L1184) — Board ID gate or table. Match the device capability or firmware interface. Test both sides of the gate.

<details><summary>Unscored evidence to verify</summary>

- **Shared** [`linux:arch/arm64/boot/dts/apple/t8122-pmgr.dtsi:212`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8122-pmgr.dtsi#L212) (also 257) — `apple,always-on; /* TODO: figure out if we can enable PM here` — verify against the hardware and replace the provisional setting.
- **Shared** [`linux:arch/arm64/boot/dts/apple/t8122.dtsi:668`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8122.dtsi#L668) — `TODO: figure out the clocking properly, there may` — verify against the hardware and replace the provisional setting.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8122-dcp.dtsi:123`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8122-dcp.dtsi#L123) — `dcp` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8122-dcp.dtsi:38`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8122-dcp.dtsi#L38) — `display` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8122-gpu.dtsi:60`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8122-gpu.dtsi#L60) — `gpu` disabled. Check live status and gpu handoff before enabling providers.
- **Verify** [`linux:drivers/gpu/drm/apple/dcp-internal.h:2670`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/apple/dcp-internal.h#L2670) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`linux:drivers/gpu/drm/apple/iomfb_v26_6.c:748`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/apple/iomfb_v26_6.c#L748) (also 1053, 1055, 1058) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`linux:drivers/gpu/drm/apple/j613-25g83.h:21`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/apple/j613-25g83.h#L21) (also 32) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`linux:drivers/gpu/drm/apple/j613_dcp_activate.c:94`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/apple/j613_dcp_activate.c#L94) (also 111, 369, 371, 379, 499, 503, 525, 526, 527, 535, 551, 559, 565) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`linux:drivers/gpu/drm/asahi/m3/t8122_admission.rs:60`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/asahi/m3/t8122_admission.rs#L60) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`linux:drivers/soc/apple/j613-display.c:34`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/soc/apple/j613-display.c#L34) (also 64, 109, 111, 113, 118, 125, 143, 144) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`linux:drivers/soc/apple/sep.rs:1462`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/soc/apple/sep.rs#L1462) (also 1515, 1527) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`linux:drivers/usb/typec/tipd/core.c:3679`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/usb/typec/tipd/core.c#L3679) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`aura:src/kboot_gpu.c:3211`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/kboot_gpu.c#L3211) — Aura board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`aura:src/payload_profile.h:26`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/payload_profile.h#L26) — Aura board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`aura:src/t8122_25g83.h:17`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/t8122_25g83.h#L17) (also 19) — Aura board-named branch. Confirm it tests a capability before renaming.

</details>

### J615

[Hardware and validation](Boards/j615.md) · LCD (IPS) · 1080p FaceTime HD · 6 speakers, force-cancelling woofers · compare J433

- [ ] **Aura** [`aura:src/kboot_display_handoff.c:381`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/kboot_display_handoff.c#L381) — Board ID gate or table. Match the DCP route and firmware profile. Test takeover and fallback.
- [ ] **Aura** [`aura:src/kboot_gpu26.c:762`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/kboot_gpu26.c#L762) (also 767) — Board ID gate or table. Select by GPU ID and firmware power profile. Check unsupported variants still fail closed.
- [ ] **Aura** [`aura:src/payload_profile.h:25`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/payload_profile.h#L25) — Board ID gate or table. Validate the handoff record format and DCP firmware before activating the profile.
- [ ] **Aura** [`aura:src/t8122_25g83.h:16`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/t8122_25g83.h#L16) — Board ID gate or table. Validate the handoff record format and DCP firmware before activating the profile.
- [ ] **DT** [`linux:arch/arm64/boot/dts/apple/t8122-j613-dcp-25g83.dtsi:13`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8122-j613-dcp-25g83.dtsi#L13) — `dcp` uses `apple,j613-25g83-profile`. Describe the required capability in a shared binding and keep old DTBs working.
- [ ] **Kernel** [`linux:drivers/gpu/drm/apple/iomfb_v26_6.c:144`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/apple/iomfb_v26_6.c#L144) — Board ID gate or table. Match the DCP route and firmware profile. Test takeover and fallback.
- [ ] **Kernel** [`linux:drivers/gpu/drm/apple/j613_dcp_activate.c:40`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/apple/j613_dcp_activate.c#L40) (also 497, 601) — Board ID gate or table. Match the DCP route and firmware profile. Test takeover and fallback.
- [ ] **Kernel** [`linux:drivers/gpu/drm/asahi/m3/m3_thermal_policy.rs:18`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/asahi/m3/m3_thermal_policy.rs#L18) — Board ID gate or table. Select by GPU ID and firmware power profile. Check unsupported variants still fail closed.
- [ ] **Kernel** [`linux:drivers/soc/apple/display-gate.c:4506`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/soc/apple/display-gate.c#L4506) — Board ID gate or table. Match the DCP route and firmware profile. Test takeover and fallback.

<details><summary>Unscored evidence to verify</summary>

- **Shared** [`linux:arch/arm64/boot/dts/apple/t8122-pmgr.dtsi:212`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8122-pmgr.dtsi#L212) (also 257) — `apple,always-on; /* TODO: figure out if we can enable PM here` — verify against the hardware and replace the provisional setting.
- **Shared** [`linux:arch/arm64/boot/dts/apple/t8122.dtsi:668`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8122.dtsi#L668) — `TODO: figure out the clocking properly, there may` — verify against the hardware and replace the provisional setting.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8122-dcp.dtsi:123`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8122-dcp.dtsi#L123) — `dcp` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8122-dcp.dtsi:38`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8122-dcp.dtsi#L38) — `display` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8122-gpu.dtsi:60`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8122-gpu.dtsi#L60) — `gpu` disabled. Check live status and gpu handoff before enabling providers.
- **Verify** [`linux:drivers/gpu/drm/apple/j613-25g83.h:21`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/apple/j613-25g83.h#L21) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`linux:drivers/gpu/drm/apple/j613_dcp_activate.c:37`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/apple/j613_dcp_activate.c#L37) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`aura:src/payload_profile.h:26`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/payload_profile.h#L26) — Aura board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`aura:src/t8122_25g83.h:17`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/t8122_25g83.h#L17) — Aura board-named branch. Confirm it tests a capability before renaming.

</details>

### J713

[Hardware and validation](Boards/j713.md) · LCD (IPS) · 12MP Center Stage · 4 speakers · reference

- [ ] **Aura** [`aura:src/kboot.c:10248`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/kboot.c#L10248) (also 10260) — Board-specific binding `apple,j713-inherited-mappings`. Use a capability binding with legacy read support.
- [ ] **Aura** [`aura:src/kboot.c:10254`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/kboot.c#L10254) — Board-specific binding `apple,j713-native-scanout`. Use a capability binding with legacy read support.
- [ ] **Aura** [`aura:src/pcie_fdt.c:24`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/pcie_fdt.c#L24) — Board ID gate or table. Follow the host and endpoint mappings. Preserve stream and reset checks.
- [ ] **DT** [`linux:arch/arm64/boot/dts/apple/t8132-laptop.dtsi:92`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132-laptop.dtsi#L92) — `dcp` uses `apple,j713-native-piodma`. Describe the required capability in a shared binding and keep old DTBs working.
- [ ] **DT** [`linux:arch/arm64/boot/dts/apple/t8132-laptop.dtsi:93`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132-laptop.dtsi#L93) — `dcp` uses `apple,j713-native-scanout`. Describe the required capability in a shared binding and keep old DTBs working.
- [ ] **Kernel** [`linux:drivers/gpio/gpio-macsmc.c:551`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpio/gpio-macsmc.c#L551) — Board ID gate or table. Use SMC output templates and retain the fallback only for older DTBs.
- [ ] **Kernel** [`linux:drivers/gpu/drm/apple/iomfb_m4.c:883`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/apple/iomfb_m4.c#L883) — Board-specific binding `apple,j713-inherited-mappings`. Use a capability binding with legacy read support.
- [ ] **Kernel** [`linux:drivers/iommu/apple-dart-dcp-format.h:161`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/iommu/apple-dart-dcp-format.h#L161) — Board ID gate or table. Validate the retained DART mappings and provider links instead of enumerating target types.
- [ ] **Kernel** [`linux:drivers/iommu/apple-dart-dcp.h:816`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/iommu/apple-dart-dcp.h#L816) — Board-specific binding `apple,j713-inherited-mappings`. Use a capability binding with legacy read support.

<details><summary>Unscored evidence to verify</summary>

- **Shared** [`linux:arch/arm64/boot/dts/apple/t8132-pmgr.dtsi:202`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132-pmgr.dtsi#L202) (also 214) — `apple,always-on; /* TODO: figure out if we can enable PM here` — verify against the hardware and replace the provisional setting.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8132-dcp.dtsi:25`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132-dcp.dtsi#L25) — `display` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8132.dtsi:1412`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132.dtsi#L1412) — `isp` disabled. Check live status and camera handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8132.dtsi:487`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132.dtsi#L487) — `nvme` disabled. Check live status and nvme handoff before enabling providers.
- **Verify** [`linux:drivers/gpu/drm/apple/iomfb_m4.c:441`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/apple/iomfb_m4.c#L441) (also 446, 3263) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`linux:drivers/iommu/apple-dart-dcp.h:820`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/iommu/apple-dart-dcp.h#L820) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`linux:drivers/iommu/apple-dart.c:717`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/iommu/apple-dart.c#L717) (also 5178, 7768, 7797, 7936, 7939, 8071, 8696, 10802) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`linux:drivers/soc/apple/pmp-display.c:225`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/soc/apple/pmp-display.c#L225) (also 241, 243, 250, 258, 270, 322, 517, 523, 529, 535, 541, 547, 553) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`aura:src/dapf.c:915`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/dapf.c#L915) — Aura board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`aura:src/kboot.c:7121`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/kboot.c#L7121) (also 7125, 9456, 10490, 10673, 13801, 16871, 17029, 17036) — Aura board-named branch. Confirm it tests a capability before renaming.

</details>

### J700

[Hardware and validation](Boards/j700.md) · LCD (IPS) · 1080p FaceTime HD · 2 speakers (stereo)

- [ ] **Aura** [`aura:src/kboot.c:13927`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/kboot.c#L13927) — Board ID gate or table. Match the device capability or firmware interface. Test both sides of the gate.
- [ ] **Aura** [`aura:src/kboot_atc.c:725`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/kboot_atc.c#L725) (also 1190, 1271) — Board ID gate or table. Select the port by PHY and controller links. Verify attach and sleep on a sibling.
- [ ] **Kernel** [`linux:drivers/bluetooth/mt7932_bt_pcie.c:1527`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/bluetooth/mt7932_bt_pcie.c#L1527) — Board ID gate or table. Match the Bluetooth transport and PCIe function. Check probe, reset and resume.
- [ ] **Kernel** [`linux:drivers/gpio/gpio-macsmc.c:572`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpio/gpio-macsmc.c#L572) — Board ID gate or table. Use SMC output templates and retain the fallback only for older DTBs.
- [ ] **Kernel** [`linux:drivers/gpu/drm/apple/iomfb_h17p.c:487`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/apple/iomfb_h17p.c#L487) — Board ID gate or table. Match the DCP route and firmware profile. Test takeover and fallback.
- [ ] **Kernel** [`linux:drivers/hid/hid-magicmouse.c:3362`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/hid/hid-magicmouse.c#L3362) — Board-specific binding `apple,j700-multitouch`. Use a capability binding with legacy read support.
- [ ] **Kernel** [`linux:drivers/power/supply/macsmc-power.c:1443`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/power/supply/macsmc-power.c#L1443) (also 1500) — Board ID gate or table. Select the provider by advertised keys and power domains. Verify limits on a sibling.
- [ ] **Kernel** [`linux:drivers/soc/apple/dt.rs:494`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/soc/apple/dt.rs#L494) — Board ID gate or table. Match the device capability or firmware interface. Test both sides of the gate.

<details><summary>Unscored evidence to verify</summary>

- **Verify** [`linux:arch/arm64/boot/dts/apple/t8140.dtsi:1749`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8140.dtsi#L1749) — `dcp` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:drivers/gpio/gpio-macsmc.c:137`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpio/gpio-macsmc.c#L137) (also 138, 139, 225, 268, 269, 316, 320, 375) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`linux:drivers/gpu/drm/apple/dptxep.c:1300`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/apple/dptxep.c#L1300) (also 1334, 1425, 1427, 1433) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`linux:drivers/gpu/drm/aurora/chip.rs:1537`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/aurora/chip.rs#L1537) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`linux:drivers/phy/apple/atc-j700-dp.h:192`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/phy/apple/atc-j700-dp.h#L192) (also 494) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`linux:drivers/phy/apple/atc.c:2641`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/phy/apple/atc.c#L2641) (also 2728, 2759, 2823) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`linux:drivers/soc/apple/dt.rs:489`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/soc/apple/dt.rs#L489) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`aura:src/kboot.c:16720`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/kboot.c#L16720) — Aura board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`aura:src/kboot_atc.c:609`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/kboot_atc.c#L609) (also 689, 740, 744, 749, 752, 755, 758, 771, 785, 788, 789, 793) — Aura board-named branch. Confirm it tests a capability before renaming.

</details>

### J714S

[Hardware and validation](Boards/j714s.md) · mini-LED (Liquid Retina XDR) · 12MP Center Stage · 6 speakers · compare K114S

- [ ] **Kernel** [`linux:drivers/pci/controller/pcie-apple-cio.c:232`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/pci/controller/pcie-apple-cio.c#L232) (also 244) — Board ID gate or table. Select the port by PHY and controller links. Verify attach and sleep on a sibling.
- [ ] **Kernel** [`linux:drivers/phy/apple/atc-t6050-dp.c:1800`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/phy/apple/atc-t6050-dp.c#L1800) — Board ID gate or table. Select the port by PHY and controller links. Verify attach and sleep on a sibling.
- [ ] **Kernel** [`linux:drivers/soc/apple/clpc.c:4454`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/soc/apple/clpc.c#L4454) — Board ID gate or table. Select the provider by advertised keys and power domains. Verify limits on a sibling.
- [ ] **Kernel** [`linux:drivers/soc/apple/sleep-t6050.h:5283`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/soc/apple/sleep-t6050.h#L5283) — Board ID gate or table. Match the device capability or firmware interface. Test both sides of the gate.
- [ ] **Kernel** [`linux:drivers/thunderbolt/apple.c:4038`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/thunderbolt/apple.c#L4038) — Board ID gate or table. Select the port by PHY and controller links. Verify attach and sleep on a sibling.
- [ ] **Kernel** [`linux:drivers/thunderbolt/tb-cio-sleep.c:405`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/thunderbolt/tb-cio-sleep.c#L405) — Board ID gate or table. Select the port by PHY and controller links. Verify attach and sleep on a sibling.
- [ ] **Kernel** [`linux:drivers/usb/dwc3/dwc3-apple.c:669`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/usb/dwc3/dwc3-apple.c#L669) — Board ID gate or table. Select the port by PHY and controller links. Verify attach and sleep on a sibling.

<details><summary>Unscored evidence to verify</summary>

- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-atc0.dtsi:124`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-atc0.dtsi#L124) — `usb_drd0` disabled. Check live status and usb handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-dieX.dtsi:184`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-dieX.dtsi#L184) — `dcpext0` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-isp.dtsi:43`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-isp.dtsi#L43) — `isp0` disabled. Check live status and camera handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-j714s-display.dtsi:153`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-j714s-display.dtsi#L153) — Check `dcpext0.phys` against k114s (t6050-atc3-hdmi.dtsi:79). Preserve verified routing and trims.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-j714s-j716s-gpu.dtsi:30`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-j714s-j716s-gpu.dtsi#L30) — `display` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-j714s.dts:304`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-j714s.dts#L304) — Check whether disabled `usb_drd3` has a populated port and a loader handoff.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-peripherals.dtsi:2692`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-peripherals.dtsi#L2692) — `dcp` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-peripherals.dtsi:2833`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-peripherals.dtsi#L2833) — `dcpext1` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-peripherals.dtsi:3461`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-peripherals.dtsi#L3461) — `sgx` disabled. Check live status and gpu handoff before enabling providers.
- **Verify** [`linux:drivers/gpu/drm/apple/afk.c:2230`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/apple/afk.c#L2230) (also 2959) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`linux:drivers/gpu/drm/apple/dcp.c:2211`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/apple/dcp.c#L2211) (also 7192, 11397, 11430) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`linux:drivers/gpu/drm/apple/iomfb_template.c:5239`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/apple/iomfb_template.c#L5239) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`linux:drivers/gpu/drm/apple/iomfb_v27.c:735`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/apple/iomfb_v27.c#L735) — Kernel board-named branch. Confirm it tests a capability before renaming.

</details>

### J873G

[Hardware and validation](Boards/j873g.md) · 1 speaker · compare J804

- [ ] **Aura** [`aura:src/dcp/atc_phy.c:364`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/dcp/atc_phy.c#L364) (also 455) — Board ID gate or table. Match the DCP route and firmware profile. Test takeover and fallback.
- [ ] **Aura** [`aura:src/display.c:1118`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/display.c#L1118) — Board ID gate or table. Match the DCP route and firmware profile. Test takeover and fallback.
- [ ] **Aura** [`aura:src/kboot_gpu_t8152.c:148`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/kboot_gpu_t8152.c#L148) — Numeric board gate. Select by GPU ID and firmware power profile. Check unsupported variants still fail closed.
- [ ] **Aura** [`aura:src/usb_cdc.c:22`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/usb_cdc.c#L22) — Numeric board gate. Select the port by PHY and controller links. Verify attach and sleep on a sibling.
- [ ] **Aura** [`aura:src/usb_t8152.c:145`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/usb_t8152.c#L145) — Numeric board gate. Select the port by PHY and controller links. Verify attach and sleep on a sibling.
- [ ] **DT** [`linux:arch/arm64/boot/dts/apple/t8152-j873-n1.dtsi:43`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8152-j873-n1.dtsi#L43) — Identical `pcie` properties at `t8152-j804.dts:1094`. Share the common definition and diff both DTBs.
- [ ] **DT** [`linux:arch/arm64/boot/dts/apple/t8152-j873g.dts:22`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8152-j873g.dts#L22) — `/` uses `aurora,minimal-boot`. Specify the RAM and CPU park handoff explicitly before retiring minimal boot.

<details><summary>Unscored evidence to verify</summary>

- **Verify** [`linux:arch/arm64/boot/dts/apple/t8152-j804.dts:12`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8152-j804.dts#L12) — Other T8152 peers include `t8152.dtsi`. Check for duplicated SoC resources.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8152-j873g.dts:596`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8152-j873g.dts#L596) — Check `avd.power-domains` against j804 (t8152-peripherals.dtsi:589). Preserve verified routing and trims.

</details>

### J514S

[Hardware and validation](Boards/j514s.md) · mini-LED (Liquid Retina XDR) · 1080p FaceTime HD · 6 speakers, force-cancelling woofers · compare J516S

- [ ] **Aura** [`aura:src/kboot.c:436`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/kboot.c#L436) (also 9767, 11426) — Board ID gate or table. Match the device capability or firmware interface. Test both sides of the gate.
- [ ] **Aura** [`aura:src/kboot.c:9736`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/kboot.c#L9736) (also 9747) — Board-specific binding `apple,j514s-inherited-mappings`. Use a capability binding with legacy read support.
- [ ] **Aura** [`aura:src/kboot.c:9824`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/kboot.c#L9824) (also 11431) — Board-specific binding `apple,j514s-native-piodma`. Use a capability binding with legacy read support.
- [ ] **Aura** [`aura:src/kboot.c:9743`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/kboot.c#L9743) — Board-specific binding `apple,j514s-native-scanout`. Use a capability binding with legacy read support.
- [ ] **Aura** [`aura:src/kboot_display_handoff.c:299`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/kboot_display_handoff.c#L299) — Board ID gate or table. Match the DCP route and firmware profile. Test takeover and fallback.
- [ ] **Kernel** [`linux:drivers/gpu/drm/asahi/m3/m3_thermal_policy.rs:16`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/asahi/m3/m3_thermal_policy.rs#L16) — Board ID gate or table. Select by GPU ID and firmware power profile. Check unsupported variants still fail closed.

<details><summary>Unscored evidence to verify</summary>

- **Shared** [`linux:arch/arm64/boot/dts/apple/t6030.dtsi:737`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6030.dtsi#L737) — `TODO: figure out the clocking properly, there may` — verify against the hardware and replace the provisional setting.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6030-dcp.dtsi:98`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6030-dcp.dtsi#L98) — `dcp` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6030-dcp.dtsi:301`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6030-dcp.dtsi#L301) — `dcpext1` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6030-dcp.dtsi:31`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6030-dcp.dtsi#L31) — `display` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6030-gpu.dtsi:146`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6030-gpu.dtsi#L146) — `gpu` disabled. Check live status and gpu handoff before enabling providers.

</details>

### J604

[Hardware and validation](Boards/j604.md) · mini-LED (Liquid Retina XDR) · 12MP Center Stage · 6 speakers · compare J713

- [ ] **Aura** [`aura:src/pcie_fdt.c:26`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/pcie_fdt.c#L26) — Board ID gate or table. Follow the host and endpoint mappings. Preserve stream and reset checks.
- [ ] **DT** [`linux:arch/arm64/boot/dts/apple/t8132-laptop.dtsi:92`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132-laptop.dtsi#L92) — `dcp` uses `apple,j713-native-piodma`. Describe the required capability in a shared binding and keep old DTBs working.
- [ ] **DT** [`linux:arch/arm64/boot/dts/apple/t8132-laptop.dtsi:93`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132-laptop.dtsi#L93) — `dcp` uses `apple,j713-native-scanout`. Describe the required capability in a shared binding and keep old DTBs working.
- [ ] **Kernel** [`linux:drivers/gpio/gpio-macsmc.c:551`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpio/gpio-macsmc.c#L551) — Board ID gate or table. Use SMC output templates and retain the fallback only for older DTBs.
- [ ] **Kernel** [`linux:drivers/iommu/apple-dart-dcp-format.h:163`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/iommu/apple-dart-dcp-format.h#L163) — Board ID gate or table. Validate the retained DART mappings and provider links instead of enumerating target types.

<details><summary>Unscored evidence to verify</summary>

- **Shared** [`linux:arch/arm64/boot/dts/apple/t8132-pmgr.dtsi:202`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132-pmgr.dtsi#L202) (also 214) — `apple,always-on; /* TODO: figure out if we can enable PM here` — verify against the hardware and replace the provisional setting.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8132-apcie-port2.dtsi:50`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132-apcie-port2.dtsi#L50) — Check `pcie0.reg` against j713 (t8132.dtsi:1464). Preserve verified routing and trims.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8132-dcp.dtsi:25`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132-dcp.dtsi#L25) — `display` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8132-dcpext.dtsi:66`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132-dcpext.dtsi#L66) — Check `dcpext0.apple,pmp-report` against j713 (t8132-j713.dts:225). Preserve verified routing and trims.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8132-dcpext.dtsi:148`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132-dcpext.dtsi#L148) — Check `dcpext1.apple,pmp-report` against j713 (t8132-j713.dts:229). Preserve verified routing and trims.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8132-j604.dts:634`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132-j604.dts#L634) — Check `dcpext0.phys` against j713 (t8132-j713-j715.dtsi:169). Preserve verified routing and trims.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8132-j604.dts:699`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132-j604.dts#L699) — Check `dcpext1.phys` against j713 (t8132-j713-j715.dtsi:224). Preserve verified routing and trims.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8132.dtsi:1412`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132.dtsi#L1412) — `isp` disabled. Check live status and camera handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8132.dtsi:487`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132.dtsi#L487) — `nvme` disabled. Check live status and nvme handoff before enabling providers.

</details>

### J715

[Hardware and validation](Boards/j715.md) · LCD (IPS) · 12MP Center Stage · 6 speakers · compare J713

- [ ] **Aura** [`aura:src/pcie_fdt.c:25`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/pcie_fdt.c#L25) — Board ID gate or table. Follow the host and endpoint mappings. Preserve stream and reset checks.
- [ ] **DT** [`linux:arch/arm64/boot/dts/apple/t8132-laptop.dtsi:92`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132-laptop.dtsi#L92) — `dcp` uses `apple,j713-native-piodma`. Describe the required capability in a shared binding and keep old DTBs working.
- [ ] **DT** [`linux:arch/arm64/boot/dts/apple/t8132-laptop.dtsi:93`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132-laptop.dtsi#L93) — `dcp` uses `apple,j713-native-scanout`. Describe the required capability in a shared binding and keep old DTBs working.
- [ ] **Kernel** [`linux:drivers/gpio/gpio-macsmc.c:551`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpio/gpio-macsmc.c#L551) — Board ID gate or table. Use SMC output templates and retain the fallback only for older DTBs.
- [ ] **Kernel** [`linux:drivers/iommu/apple-dart-dcp-format.h:162`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/iommu/apple-dart-dcp-format.h#L162) — Board ID gate or table. Validate the retained DART mappings and provider links instead of enumerating target types.

<details><summary>Unscored evidence to verify</summary>

- **Shared** [`linux:arch/arm64/boot/dts/apple/t8132-pmgr.dtsi:202`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132-pmgr.dtsi#L202) (also 214) — `apple,always-on; /* TODO: figure out if we can enable PM here` — verify against the hardware and replace the provisional setting.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8132-dcp.dtsi:25`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132-dcp.dtsi#L25) — `display` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8132-dcpext.dtsi:66`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132-dcpext.dtsi#L66) — Check `dcpext0.apple,pmp-report` against j713 (t8132-j713.dts:225). Preserve verified routing and trims.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8132-dcpext.dtsi:148`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132-dcpext.dtsi#L148) — Check `dcpext1.apple,pmp-report` against j713 (t8132-j713.dts:229). Preserve verified routing and trims.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8132.dtsi:1412`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132.dtsi#L1412) — `isp` disabled. Check live status and camera handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8132.dtsi:487`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132.dtsi#L487) — `nvme` disabled. Check live status and nvme handoff before enabling providers.

</details>

### J516C

[Hardware and validation](Boards/j516c.md) · mini-LED (Liquid Retina XDR) · 1080p FaceTime HD · 6 speakers, force-cancelling woofers · compare J514C

- [ ] **Aura** [`aura:src/kboot.c:438`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/kboot.c#L438) — Board ID gate or table. Match the device capability or firmware interface. Test both sides of the gate.
- [ ] **Aura** [`aura:src/kboot_t6031.c:18`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/kboot_t6031.c#L18) — Board ID gate or table. Match the device capability or firmware interface. Test both sides of the gate.
- [ ] **Kernel** [`linux:drivers/media/platform/apple/ave/ave-fw.c:506`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/media/platform/apple/ave/ave-fw.c#L506) — Board ID gate or table. Match the device capability or firmware interface. Test both sides of the gate.
- [ ] **Kernel** [`linux:drivers/soc/apple/clpc.c:3932`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/soc/apple/clpc.c#L3932) — Board ID gate or table. Select the provider by advertised keys and power domains. Verify limits on a sibling.

<details><summary>Unscored evidence to verify</summary>

- **Shared** [`linux:arch/arm64/boot/dts/apple/t6031-die0.dtsi:789`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6031-die0.dtsi#L789) — `TODO: figure out the clocking properly, there may` — verify against the hardware and replace the provisional setting.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6031-dcp.dtsi:116`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6031-dcp.dtsi#L116) — `dcp` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6031-dcp.dtsi:34`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6031-dcp.dtsi#L34) — `display` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6031-dieX.dtsi:275`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6031-dieX.dtsi#L275) — `dcpext0` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6031-dieX.dtsi:384`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6031-dieX.dtsi#L384) — `dcpext1` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6031-gpu.dtsi:104`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6031-gpu.dtsi#L104) — `gpu` disabled. Check live status and gpu handoff before enabling providers.
- **Verify** [`linux:drivers/soc/apple/clpc.c:3687`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/soc/apple/clpc.c#L3687) — Kernel board-named branch. Confirm it tests a capability before renaming.

</details>

### J516S

[Hardware and validation](Boards/j516s.md) · mini-LED (Liquid Retina XDR) · 1080p FaceTime HD · 6 speakers, force-cancelling woofers · reference

- [ ] **Aura** [`aura:src/kboot.c:436`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/kboot.c#L436) — Board ID gate or table. Match the device capability or firmware interface. Test both sides of the gate.
- [ ] **Aura** [`aura:src/kboot_display_handoff.c:299`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/kboot_display_handoff.c#L299) — Board ID gate or table. Match the DCP route and firmware profile. Test takeover and fallback.
- [ ] **Kernel** [`linux:drivers/gpu/drm/asahi/m3/m3_thermal_policy.rs:16`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/asahi/m3/m3_thermal_policy.rs#L16) — Board ID gate or table. Select by GPU ID and firmware power profile. Check unsupported variants still fail closed.
- [ ] **Kernel** [`linux:drivers/soc/apple/display-gate.c:265`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/soc/apple/display-gate.c#L265) — Board ID gate or table. Match the DCP route and firmware profile. Test takeover and fallback.

<details><summary>Unscored evidence to verify</summary>

- **Shared** [`linux:arch/arm64/boot/dts/apple/t6030.dtsi:737`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6030.dtsi#L737) — `TODO: figure out the clocking properly, there may` — verify against the hardware and replace the provisional setting.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6030-dcp.dtsi:98`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6030-dcp.dtsi#L98) — `dcp` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6030-dcp.dtsi:301`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6030-dcp.dtsi#L301) — `dcpext1` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6030-dcp.dtsi:31`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6030-dcp.dtsi#L31) — `display` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6030-gpu.dtsi:146`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6030-gpu.dtsi#L146) — `gpu` disabled. Check live status and gpu handoff before enabling providers.
- **Verify** [`linux:drivers/gpu/drm/apple/afk.c:2948`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/apple/afk.c#L2948) (also 2978, 2990, 3590) — Kernel board-named branch. Confirm it tests a capability before renaming.

</details>

### J614S

[Hardware and validation](Boards/j614s.md) · mini-LED (Liquid Retina XDR) · 12MP Center Stage · 6 speakers · compare J616S

- [ ] **Aura** [`aura:src/dapf.c:606`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/dapf.c#L606) — Board ID gate or table. Select the consumer by its DART and validated filter ranges. Preserve firmware ownership.
- [ ] **Aura** [`aura:src/display.c:1376`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/display.c#L1376) — Board ID gate or table. Match the DCP route and firmware profile. Test takeover and fallback.
- [ ] **Aura** [`aura:src/kboot.c:13546`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/kboot.c#L13546) (also 13547, 16670, 16671, 17091, 17092) — Board ID gate or table. Match the device capability or firmware interface. Test both sides of the gate.
- [ ] **Aura** [`aura:src/kboot_atc.c:1787`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/kboot_atc.c#L1787) (also 1788) — Board ID gate or table. Select the port by PHY and controller links. Verify attach and sleep on a sibling.

<details><summary>Unscored evidence to verify</summary>

- **Verify** [`linux:arch/arm64/boot/dts/apple/t6040-j614s-extdisp-hdmi.dtsi:94`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6040-j614s-extdisp-hdmi.dtsi#L94) — Check whether disabled `dcpext2` has a populated port and a loader handoff.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6040-j614s.dts:78`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6040-j614s.dts#L78) — `isp` disabled. Check live status and camera handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t604x-extdisp.dtsi:28`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t604x-extdisp.dtsi#L28) — `dcpext0` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t604x-extdisp.dtsi:64`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t604x-extdisp.dtsi#L64) — `dcpext1` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t604x.dtsi:727`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t604x.dtsi#L727) — `dcp` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t604x.dtsi:444`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t604x.dtsi#L444) — `display` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`aura:src/dapf.c:614`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/dapf.c#L614) (also 619, 960, 962) — Aura board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`aura:src/kboot_atc.c:1323`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/kboot_atc.c#L1323) (also 1353, 1428, 1447, 1750) — Aura board-named branch. Confirm it tests a capability before renaming.

</details>

### J775C

[Hardware and validation](Boards/j775c.md) · 1 speaker · compare K114C

- [ ] **DT** [`linux:arch/arm64/boot/dts/apple/t6050-j775c.dts:3459`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-j775c.dts#L3459) — Identical `avd` properties at `t6050-peripherals.dtsi:51`. Share the common definition and diff both DTBs.
- [ ] **DT** [`linux:arch/arm64/boot/dts/apple/t6050-j775c.dts:926`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-j775c.dts#L926) — Identical `nvme` properties at `t6050-die0.dtsi:184`. Share the common definition and diff both DTBs.
- [ ] **DT** [`linux:arch/arm64/boot/dts/apple/t6050-j775c.dts:820`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-j775c.dts#L820) — Identical `smc` properties at `t6050-die0.dtsi:92`. Share the common definition and diff both DTBs.
- [ ] **DT** [`linux:arch/arm64/boot/dts/apple/t6050-j775c.dts:22`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-j775c.dts#L22) — No base SoC include. Extract common blocks incrementally, preserving installed loader paths and resource names.

<details><summary>Unscored evidence to verify</summary>

- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-j775c.dts:1119`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-j775c.dts#L1119) — Check `dcpext0.phys` against k114c (t6050-atc3-hdmi.dtsi:79). Preserve verified routing and trims.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-j775c.dts:6226`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-j775c.dts#L6226) — Check `pcie0.reg` against k114c (t6050-k114-k116.dtsi:175). Preserve verified routing and trims.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-j775c.dts:3567`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-j775c.dts#L3567) — Check `usb_drd0.phys` against k114c (t6050-atc0.dtsi:111). Preserve verified routing and trims.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-j775c.dts:1124`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-j775c.dts#L1124) — `dcpext0` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-j775c.dts:3650`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-j775c.dts#L3650) — `dcpext1` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-j775c.dts:5827`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-j775c.dts#L5827) — `gpu` disabled. Check live status and gpu handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-k114c.dts:38`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-k114c.dts#L38) — Other T6050 peers include `t6050-peripherals.dtsi`. Check for duplicated SoC resources.

</details>

### J474S

[Hardware and validation](Boards/j474s.md) · 1 speaker · compare J414S

- [ ] **Aura** [`aura:rust/src/adt.rs:495`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/rust/src/adt.rs#L495) — Board ID gate or table. Intern GPU quirk capabilities without reserving model names. Test repeated host replacement.
- [ ] **Aura** [`aura:rust/src/gpu/initdata.rs:857`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/rust/src/gpu/initdata.rs#L857) — Board ID gate or table. Select by GPU ID and firmware power profile. Check unsupported variants still fail closed.
- [ ] **Aura** [`aura:src/display.c:435`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/display.c#L435) — Board ID gate or table. Match the DCP route and firmware profile. Test takeover and fallback.

<details><summary>Unscored evidence to verify</summary>

- **Shared** [`linux:arch/arm64/boot/dts/apple/t602x-common.dtsi:604`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t602x-common.dtsi#L604) — `clock-frequency = <257142848>; /* TODO: check` — verify against the hardware and replace the provisional setting.
- **Shared** [`linux:arch/arm64/boot/dts/apple/t602x-die0.dtsi:1031`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t602x-die0.dtsi#L1031) — `TODO: figure out the clocking properly, there may` — verify against the hardware and replace the provisional setting.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6020-j474s.dts:119`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6020-j474s.dts#L119) — Check `dcpext0.phys` against j414s (t602x-j414-j416.dtsi:107). Preserve verified routing and trims.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t602x-j474-j475.dtsi:98`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t602x-j474-j475.dtsi#L98) — Check `dcpext1.phys` against j414s (t602x-j414-j416.dtsi:191). Preserve verified routing and trims.

</details>

### J475C

[Hardware and validation](Boards/j475c.md) · 1 speaker · compare J414C

- [ ] **Aura** [`aura:rust/src/adt.rs:497`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/rust/src/adt.rs#L497) — Board ID gate or table. Intern GPU quirk capabilities without reserving model names. Test repeated host replacement.
- [ ] **Aura** [`aura:rust/src/gpu/initdata.rs:700`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/rust/src/gpu/initdata.rs#L700) — Board ID gate or table. Select by GPU ID and firmware power profile. Check unsupported variants still fail closed.
- [ ] **Aura** [`aura:src/display.c:435`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/display.c#L435) — Board ID gate or table. Match the DCP route and firmware profile. Test takeover and fallback.

<details><summary>Unscored evidence to verify</summary>

- **Shared** [`linux:arch/arm64/boot/dts/apple/t602x-common.dtsi:604`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t602x-common.dtsi#L604) — `clock-frequency = <257142848>; /* TODO: check` — verify against the hardware and replace the provisional setting.
- **Shared** [`linux:arch/arm64/boot/dts/apple/t602x-die0.dtsi:1031`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t602x-die0.dtsi#L1031) — `TODO: figure out the clocking properly, there may` — verify against the hardware and replace the provisional setting.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6021-j475c.dts:115`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6021-j475c.dts#L115) — Check `dcpext0.phys` against j414c (t602x-j414-j416.dtsi:107). Preserve verified routing and trims.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t602x-j474-j475.dtsi:98`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t602x-j474-j475.dtsi#L98) — Check `dcpext1.phys` against j414c (t602x-j414-j416.dtsi:191). Preserve verified routing and trims.

</details>

### J514C

[Hardware and validation](Boards/j514c.md) · mini-LED (Liquid Retina XDR) · 1080p FaceTime HD · 6 speakers, force-cancelling woofers · reference

- [ ] **Aura** [`aura:src/kboot_t6031.c:17`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/kboot_t6031.c#L17) — Board ID gate or table. Match the device capability or firmware interface. Test both sides of the gate.
- [ ] **Kernel** [`linux:drivers/media/platform/apple/ave/ave-fw.c:505`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/media/platform/apple/ave/ave-fw.c#L505) — Board ID gate or table. Match the device capability or firmware interface. Test both sides of the gate.
- [ ] **Kernel** [`linux:drivers/soc/apple/clpc.c:3931`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/soc/apple/clpc.c#L3931) — Board ID gate or table. Select the provider by advertised keys and power domains. Verify limits on a sibling.

<details><summary>Unscored evidence to verify</summary>

- **Shared** [`linux:arch/arm64/boot/dts/apple/t6031-die0.dtsi:789`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6031-die0.dtsi#L789) — `TODO: figure out the clocking properly, there may` — verify against the hardware and replace the provisional setting.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6031-dcp.dtsi:116`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6031-dcp.dtsi#L116) — `dcp` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6031-dcp.dtsi:34`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6031-dcp.dtsi#L34) — `display` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6031-dieX.dtsi:275`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6031-dieX.dtsi#L275) — `dcpext0` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6031-dieX.dtsi:384`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6031-dieX.dtsi#L384) — `dcpext1` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6031-gpu.dtsi:104`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6031-gpu.dtsi#L104) — `gpu` disabled. Check live status and gpu handoff before enabling providers.
- **Verify** [`linux:drivers/soc/apple/clpc.c:3685`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/soc/apple/clpc.c#L3685) (also 3686) — Kernel board-named branch. Confirm it tests a capability before renaming.

</details>

### J704

[Hardware and validation](Boards/j704.md) · mini-LED (Liquid Retina XDR) · 12MP Center Stage · 6 speakers · reference

- [ ] **DT** [`linux:arch/arm64/boot/dts/apple/t8142-j704-peripherals.dtsi:193`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8142-j704-peripherals.dtsi#L193) — Identical `smc` properties at `t8142-j813-j815.dtsi:305`. Share the common definition and diff both DTBs.
- [ ] **Kernel** [`linux:drivers/gpu/drm/asahi/hw/t8142.rs:145`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/asahi/hw/t8142.rs#L145) — Board ID gate or table. Select by GPU ID and firmware power profile. Check unsupported variants still fail closed.
- [ ] **Kernel** [`linux:drivers/gpu/drm/aurora/driver.rs:473`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/aurora/driver.rs#L473) — Board ID gate or table. Select by GPU ID and firmware power profile. Check unsupported variants still fail closed.

<details><summary>Unscored evidence to verify</summary>

- **Verify** [`linux:arch/arm64/boot/dts/apple/t8142-display.dtsi:80`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8142-display.dtsi#L80) — `dcp` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8142-j704-hdmi.dtsi:230`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8142-j704-hdmi.dtsi#L230) — `dcpext1` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8142-j704-usbc-display.dtsi:123`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8142-j704-usbc-display.dtsi#L123) — `dcpext0` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:drivers/gpu/drm/asahi/hw/t8142.rs:146`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/asahi/hw/t8142.rs#L146) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`linux:drivers/gpu/drm/aurora/chip.rs:1539`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/aurora/chip.rs#L1539) (also 3181) — Kernel board-named branch. Confirm it tests a capability before renaming.

</details>

### J813

[Hardware and validation](Boards/j813.md) · LCD (IPS) · 12MP Center Stage · 4 speakers · compare J704

- [ ] **Aura** [`aura:src/usb.c:1051`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/usb.c#L1051) — Numeric board gate. Select the port by PHY and controller links. Verify attach and sleep on a sibling.
- [ ] **Aura** [`aura:src/usb_cdc.c:22`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/usb_cdc.c#L22) — Numeric board gate. Select the port by PHY and controller links. Verify attach and sleep on a sibling.
- [ ] **DT** [`linux:arch/arm64/boot/dts/apple/t8142-j813-j815.dtsi:305`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8142-j813-j815.dtsi#L305) — Identical `smc` properties at `t8142-j704-peripherals.dtsi:193`. Share the common definition and diff both DTBs.

<details><summary>Unscored evidence to verify</summary>

- **Verify** [`linux:arch/arm64/boot/dts/apple/t8142-display.dtsi:80`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8142-display.dtsi#L80) — `dcp` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8142-j813-dcpext.dtsi:82`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8142-j813-dcpext.dtsi#L82) — Check `dcpext0.phys` against j704 (t8142-j704-usbc-display.dtsi:117). Preserve verified routing and trims.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8142-j813-dcpext.dtsi:150`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8142-j813-dcpext.dtsi#L150) — Check `dcpext1.phys` against j704 (t8142-j704-hdmi.dtsi:223). Preserve verified routing and trims.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8142-j813-dcpext.dtsi:87`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8142-j813-dcpext.dtsi#L87) — `dcpext0` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8142-j813-dcpext.dtsi:155`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8142-j813-dcpext.dtsi#L155) — `dcpext1` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8142-nvme.dtsi:92`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8142-nvme.dtsi#L92) — Check `nvme.reg` against j704 (t8142-j704.dts:379). Preserve verified routing and trims.
- **Verify** [`linux:drivers/gpu/drm/asahi/g17/buffer.rs:718`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/asahi/g17/buffer.rs#L718) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`linux:drivers/gpu/drm/asahi/g17/fw/m5/compute.rs:43`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/asahi/g17/fw/m5/compute.rs#L43) (also 79, 85, 118, 171) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`linux:drivers/gpu/drm/asahi/g17/fw/m5/initdata.rs:4332`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/asahi/g17/fw/m5/initdata.rs#L4332) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`linux:drivers/gpu/drm/asahi/g17/fw/m5/pool.rs:45`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/asahi/g17/fw/m5/pool.rs#L45) (also 125, 396, 405) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`linux:drivers/gpu/drm/asahi/g17/fw/m5/render_registers.rs:465`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/asahi/g17/fw/m5/render_registers.rs#L465) (also 471, 474, 503, 536, 667, 672) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`linux:drivers/gpu/drm/asahi/g17/initdata.rs:491`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/asahi/g17/initdata.rs#L491) (also 673) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`linux:drivers/gpu/drm/asahi/g17/mod.rs:2979`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/asahi/g17/mod.rs#L2979) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`linux:drivers/gpu/drm/asahi/g17/queue/compute.rs:3637`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/asahi/g17/queue/compute.rs#L3637) (also 3649, 3810, 3900) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`linux:drivers/gpu/drm/asahi/g17/queue/render.rs:964`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/asahi/g17/queue/render.rs#L964) (also 1228, 1229, 1267, 1294, 1361, 1449, 1497) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`linux:drivers/gpu/drm/asahi/g17/queue/render/publication.rs:71`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/asahi/g17/queue/render/publication.rs#L71) (also 118, 124) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`linux:drivers/gpu/drm/asahi/g17/runtime/render.rs:972`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/asahi/g17/runtime/render.rs#L972) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`linux:drivers/gpu/drm/asahi/g17/runtime/render/pools.rs:170`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/asahi/g17/runtime/render/pools.rs#L170) (also 363) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`linux:drivers/gpu/drm/asahi/regs.rs:737`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/asahi/regs.rs#L737) (also 750, 771, 781, 795) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`linux:drivers/gpu/drm/aurora/abi.rs:375`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/aurora/abi.rs#L375) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`linux:drivers/gpu/drm/aurora/chip.rs:1538`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/aurora/chip.rs#L1538) (also 1835) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`linux:drivers/gpu/drm/aurora/cmd.rs:454`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/aurora/cmd.rs#L454) (also 468, 625, 630, 632, 723, 736, 3307, 3311, 3401, 3436, 3520, 3609, 3766) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`linux:drivers/gpu/drm/aurora/driver.rs:535`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/aurora/driver.rs#L535) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`linux:drivers/gpu/drm/aurora/fw.rs:358`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/aurora/fw.rs#L358) (also 2588, 2602, 5308, 5816, 5835, 5910, 5971, 7313, 7584, 7664, 7866, 7940, 8504, 8545) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`linux:drivers/gpu/drm/aurora/initdata.rs:1123`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/aurora/initdata.rs#L1123) (also 1127, 1230, 1250, 1267, 1517, 1520, 1527, 1534, 1542, 1549, 1556, 1563, 1570, 1578, 1579, 1584, 1690, 1697, 1816, 1831) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`linux:drivers/gpu/drm/aurora/queue.rs:981`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/aurora/queue.rs#L981) (also 2371, 2451, 2470, 2500, 2526, 2629, 3952, 7119, 7581, 7604, 7636, 8251, 8287, 8346, 8369, 8385, 8396, 8436, 8457, 9006, 9007, 9051, 9311, 9384, 9431, 9541) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`linux:drivers/gpu/drm/aurora/resources.rs:780`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/aurora/resources.rs#L780) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`linux:drivers/gpu/drm/aurora/template.rs:391`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/aurora/template.rs#L391) (also 432) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`linux:drivers/mfd/macsmc.c:2259`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/mfd/macsmc.c#L2259) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`aura:src/j813_n1.c:128`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/j813_n1.c#L128) (also 154, 155, 156, 159, 167, 173, 177, 182, 187, 192, 198, 201, 219, 225, 228, 238, 239, 245, 246, 251, 281) — Aura board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`aura:src/kboot.c:16839`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/kboot.c#L16839) — Aura board-named branch. Confirm it tests a capability before renaming.

</details>

### J274

[Hardware and validation](Boards/j274.md) · 1 speaker · compare J313

- [ ] **Aura** [`aura:rust/src/adt.rs:494`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/rust/src/adt.rs#L494) — Board ID gate or table. Intern GPU quirk capabilities without reserving model names. Test repeated host replacement.
- [ ] **Aura** [`aura:rust/src/gpu/initdata.rs:855`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/rust/src/gpu/initdata.rs#L855) — Board ID gate or table. Select by GPU ID and firmware power profile. Check unsupported variants still fail closed.

<details><summary>Unscored evidence to verify</summary>

- **Shared** [`linux:arch/arm64/boot/dts/apple/t8103.dtsi:976`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8103.dtsi#L976) — `TODO: figure out the clocking properly, there may` — verify against the hardware and replace the provisional setting.
- **Shared** [`linux:arch/arm64/boot/dts/apple/t8103.dtsi:1019`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8103.dtsi#L1019) — `resets = <&ps_sio>; /* TODO: verify reset does something` — verify against the hardware and replace the provisional setting.

</details>

### J375C

[Hardware and validation](Boards/j375c.md) · 1 speaker · compare J314C

- [ ] **Aura** [`aura:rust/src/adt.rs:496`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/rust/src/adt.rs#L496) — Board ID gate or table. Intern GPU quirk capabilities without reserving model names. Test repeated host replacement.
- [ ] **Aura** [`aura:rust/src/gpu/initdata.rs:700`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/rust/src/gpu/initdata.rs#L700) — Board ID gate or table. Select by GPU ID and firmware power profile. Check unsupported variants still fail closed.

<details><summary>Unscored evidence to verify</summary>

- **Shared** [`linux:arch/arm64/boot/dts/apple/t600x-die0.dtsi:962`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t600x-die0.dtsi#L962) — `TODO: figure out the clocking properly, there may` — verify against the hardware and replace the provisional setting.
- **Shared** [`linux:arch/arm64/boot/dts/apple/t600x-dieX.dtsi:387`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t600x-dieX.dtsi#L387) — `resets = <&DIE_NODE(ps_sio)>; /* TODO: verify reset does something` — verify against the hardware and replace the provisional setting.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6001-j375c-peripherals.dtsi:27`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6001-j375c-peripherals.dtsi#L27) — Check `dcpext0.phys` against j314c (t600x-j314-j316.dtsi:135). Preserve verified routing and trims.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t600x-dieX.dtsi:132`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t600x-dieX.dtsi#L132) — `dcpext0` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t600x-j375.dtsi:112`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t600x-j375.dtsi#L112) — Check `dcpext1.phys` against j314c (t600x-j314-j316.dtsi:232). Preserve verified routing and trims.

</details>

### J575C

[Hardware and validation](Boards/j575c.md) · 1 speaker · compare J614C

- [ ] **Aura** [`aura:src/display.c:1372`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/display.c#L1372) — Board ID gate or table. Match the DCP route and firmware profile. Test takeover and fallback.
- [ ] **Kernel** [`linux:drivers/soc/apple/display-gate.c:3921`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/soc/apple/display-gate.c#L3921) (also 3923, 3925) — Board ID gate or table. Match the DCP route and firmware profile. Test takeover and fallback.

<details><summary>Unscored evidence to verify</summary>

- **Verify** [`linux:arch/arm64/boot/dts/apple/t6041-j575c-usbc-dcpext2.dtsi:83`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6041-j575c-usbc-dcpext2.dtsi#L83) — Check whether disabled `dcpext2` has a populated port and a loader handoff.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6041-j575c-usbc-dcpext3.dtsi:84`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6041-j575c-usbc-dcpext3.dtsi#L84) — Check whether disabled `dcpext3` has a populated port and a loader handoff.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6041-j575c-usbc.dtsi:54`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6041-j575c-usbc.dtsi#L54) — Check `dcpext1.phys` against j614c (t6041-j616c-usbc.dtsi:49). Preserve verified routing and trims.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t604x-extdisp.dtsi:28`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t604x-extdisp.dtsi#L28) — `dcpext0` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t604x-extdisp.dtsi:64`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t604x-extdisp.dtsi#L64) — `dcpext1` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t604x-j575-j773-hdmi.dtsi:103`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t604x-j575-j773-hdmi.dtsi#L103) — Check `dcpext0.phys` against j614c (t6041-j616c-hdmi.dtsi:55). Preserve verified routing and trims.
- **Verify** [`linux:drivers/soc/apple/display-gate.c:3922`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/soc/apple/display-gate.c#L3922) (also 3924, 3926) — Kernel board-named branch. Confirm it tests a capability before renaming.

</details>

### J623

[Hardware and validation](Boards/j623.md) · LCD (IPS) · 12MP Center Stage · 6 speakers · compare J713

- [ ] **Kernel** [`linux:drivers/gpio/gpio-macsmc.c:551`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpio/gpio-macsmc.c#L551) — Board ID gate or table. Use SMC output templates and retain the fallback only for older DTBs.
- [ ] **Kernel** [`linux:drivers/iommu/apple-dart-dcp-format.h:164`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/iommu/apple-dart-dcp-format.h#L164) — Board ID gate or table. Validate the retained DART mappings and provider links instead of enumerating target types.

<details><summary>Unscored evidence to verify</summary>

- **Shared** [`linux:arch/arm64/boot/dts/apple/t8132-pmgr.dtsi:202`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132-pmgr.dtsi#L202) (also 214) — `apple,always-on; /* TODO: figure out if we can enable PM here` — verify against the hardware and replace the provisional setting.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8132-apcie-port2.dtsi:50`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132-apcie-port2.dtsi#L50) — Check `pcie0.reg` against j713 (t8132.dtsi:1464). Preserve verified routing and trims.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8132-dcp.dtsi:99`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132-dcp.dtsi#L99) — `dcp` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8132-dcp.dtsi:25`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132-dcp.dtsi#L25) — `display` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8132-dcpext.dtsi:66`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132-dcpext.dtsi#L66) — Check `dcpext0.apple,pmp-report` against j713 (t8132-j713.dts:225). Preserve verified routing and trims.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8132-dcpext.dtsi:148`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132-dcpext.dtsi#L148) — Check `dcpext1.apple,pmp-report` against j713 (t8132-j713.dts:229). Preserve verified routing and trims.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8132-dcpext.dtsi:87`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132-dcpext.dtsi#L87) — `dcpext0` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8132-dcpext.dtsi:169`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132-dcpext.dtsi#L169) — `dcpext1` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8132.dtsi:1412`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132.dtsi#L1412) — `isp` disabled. Check live status and camera handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8132.dtsi:487`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132.dtsi#L487) — `nvme` disabled. Check live status and nvme handoff before enabling providers.

</details>

### J624

[Hardware and validation](Boards/j624.md) · LCD (IPS) · 12MP Center Stage · 6 speakers · compare J713

- [ ] **Kernel** [`linux:drivers/gpio/gpio-macsmc.c:552`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpio/gpio-macsmc.c#L552) — Board ID gate or table. Use SMC output templates and retain the fallback only for older DTBs.
- [ ] **Kernel** [`linux:drivers/iommu/apple-dart-dcp-format.h:165`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/iommu/apple-dart-dcp-format.h#L165) — Board ID gate or table. Validate the retained DART mappings and provider links instead of enumerating target types.

<details><summary>Unscored evidence to verify</summary>

- **Shared** [`linux:arch/arm64/boot/dts/apple/t8132-pmgr.dtsi:202`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132-pmgr.dtsi#L202) (also 214) — `apple,always-on; /* TODO: figure out if we can enable PM here` — verify against the hardware and replace the provisional setting.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8132-apcie-port2.dtsi:50`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132-apcie-port2.dtsi#L50) — Check `pcie0.reg` against j713 (t8132.dtsi:1464). Preserve verified routing and trims.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8132-dcp.dtsi:99`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132-dcp.dtsi#L99) — `dcp` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8132-dcp.dtsi:25`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132-dcp.dtsi#L25) — `display` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8132-dcpext.dtsi:66`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132-dcpext.dtsi#L66) — Check `dcpext0.apple,pmp-report` against j713 (t8132-j713.dts:225). Preserve verified routing and trims.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8132-dcpext.dtsi:148`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132-dcpext.dtsi#L148) — Check `dcpext1.apple,pmp-report` against j713 (t8132-j713.dts:229). Preserve verified routing and trims.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8132-dcpext.dtsi:87`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132-dcpext.dtsi#L87) — `dcpext0` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8132-dcpext.dtsi:169`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132-dcpext.dtsi#L169) — `dcpext1` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8132-j624.dts:323`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132-j624.dts#L323) — Check `dcpext0.phys` against j713 (t8132-j713-j715.dtsi:169). Preserve verified routing and trims.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8132.dtsi:1412`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132.dtsi#L1412) — `isp` disabled. Check live status and camera handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8132.dtsi:487`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132.dtsi#L487) — `nvme` disabled. Check live status and nvme handoff before enabling providers.

</details>

### J716S

[Hardware and validation](Boards/j716s.md) · mini-LED (Liquid Retina XDR) · 12MP Center Stage · 6 speakers · compare K114S

- [ ] **Kernel** [`linux:drivers/gpio/gpio-macsmc.c:552`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpio/gpio-macsmc.c#L552) — Board ID gate or table. Use SMC output templates and retain the fallback only for older DTBs.
- [ ] **Kernel** [`linux:drivers/input/misc/macsmc-input.c:344`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/input/misc/macsmc-input.c#L344) — Board ID gate or table. Use the report format and device capabilities. Replay normal and unsupported input.

<details><summary>Unscored evidence to verify</summary>

- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-dieX.dtsi:184`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-dieX.dtsi#L184) — `dcpext0` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-isp.dtsi:43`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-isp.dtsi#L43) — `isp0` disabled. Check live status and camera handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-j714s-j716s-gpu.dtsi:30`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-j714s-j716s-gpu.dtsi#L30) — `display` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-j716s.dts:96`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-j716s.dts#L96) — Check `pcie0.reg` against k114s (t6050-k114-k116.dtsi:175). Preserve verified routing and trims.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-peripherals.dtsi:3458`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-peripherals.dtsi#L3458) — Check `sgx.power-domains` against k114s (t6050-k114s.dts:164). Preserve verified routing and trims.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-peripherals.dtsi:2692`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-peripherals.dtsi#L2692) — `dcp` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-peripherals.dtsi:2833`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-peripherals.dtsi#L2833) — `dcpext1` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-peripherals.dtsi:3461`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-peripherals.dtsi#L3461) — `sgx` disabled. Check live status and gpu handoff before enabling providers.

</details>

### J773G

[Hardware and validation](Boards/j773g.md) · 1 speaker · compare J713

- [ ] **Kernel** [`linux:drivers/gpio/gpio-macsmc.c:552`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpio/gpio-macsmc.c#L552) — Board ID gate or table. Use SMC output templates and retain the fallback only for older DTBs.
- [ ] **Kernel** [`linux:drivers/iommu/apple-dart-dcp-format.h:166`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/iommu/apple-dart-dcp-format.h#L166) — Board ID gate or table. Validate the retained DART mappings and provider links instead of enumerating target types.

<details><summary>Unscored evidence to verify</summary>

- **Shared** [`linux:arch/arm64/boot/dts/apple/t8132-pmgr.dtsi:202`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132-pmgr.dtsi#L202) (also 214) — `apple,always-on; /* TODO: figure out if we can enable PM here` — verify against the hardware and replace the provisional setting.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8132-apcie-port2.dtsi:50`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132-apcie-port2.dtsi#L50) — Check `pcie0.reg` against j713 (t8132.dtsi:1464). Preserve verified routing and trims.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8132-dcpext.dtsi:87`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132-dcpext.dtsi#L87) — `dcpext0` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8132-dcpext.dtsi:169`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132-dcpext.dtsi#L169) — `dcpext1` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8132-j773g.dts:286`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132-j773g.dts#L286) — Check `dcpext0.phys` against j713 (t8132-j713-j715.dtsi:169). Preserve verified routing and trims.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8132-j773g.dts:335`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132-j773g.dts#L335) — Check `dcpext1.phys` against j713 (t8132-j713-j715.dtsi:224). Preserve verified routing and trims.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8132.dtsi:487`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8132.dtsi#L487) — `nvme` disabled. Check live status and nvme handoff before enabling providers.

</details>

### J804

[Hardware and validation](Boards/j804.md) · mini-LED (Liquid Retina XDR) · 12MP Center Stage · 6 speakers · reference

- [ ] **DT** [`linux:arch/arm64/boot/dts/apple/t8152-j804.dts:1094`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8152-j804.dts#L1094) — Identical `pcie` properties at `t8152-j873-n1.dtsi:43`. Share the common definition and diff both DTBs.
- [ ] **DT** [`linux:arch/arm64/boot/dts/apple/t8152.dtsi:11`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8152.dtsi#L11) — `/` uses `aurora,minimal-boot`. Specify the RAM and CPU park handoff explicitly before retiring minimal boot.

<details><summary>Unscored evidence to verify</summary>

- **Verify** [`linux:arch/arm64/boot/dts/apple/t8152-j804.dts:1231`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8152-j804.dts#L1231) — `dcp` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8152-j804.dts:47`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8152-j804.dts#L47) — `display` disabled. Check live status and display handoff before enabling providers.

</details>

### J180D

[Hardware and validation](Boards/j180d.md) · 1 speaker · compare J475D

- [ ] **Aura** [`aura:src/display.c:437`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/display.c#L437) (also 1323) — Board ID gate or table. Match the DCP route and firmware profile. Test takeover and fallback.

<details><summary>Unscored evidence to verify</summary>

- **Shared** [`linux:arch/arm64/boot/dts/apple/t602x-common.dtsi:604`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t602x-common.dtsi#L604) — `clock-frequency = <257142848>; /* TODO: check` — verify against the hardware and replace the provisional setting.
- **Shared** [`linux:arch/arm64/boot/dts/apple/t602x-die0.dtsi:1031`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t602x-die0.dtsi#L1031) — `TODO: figure out the clocking properly, there may` — verify against the hardware and replace the provisional setting.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6022-j180d.dts:158`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6022-j180d.dts#L158) — Check `dcpext0.phys` against j475d (t6022-j475d.dts:82). Preserve verified routing and trims.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t602x-die0.dtsi:1184`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t602x-die0.dtsi#L1184) — No matching `pcie0` label. Check alternate bindings before sharing j475d's provider.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t602x-dieX.dtsi:297`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t602x-dieX.dtsi#L297) — `dcpext1` disabled. Check live status and ext-display handoff before enabling providers.

</details>

### J293

[Hardware and validation](Boards/j293.md) · LCD (IPS) · 720p FaceTime HD · 2 speakers (stereo) · compare J313

- [ ] **Aura** [`aura:src/kboot.c:3297`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/kboot.c#L3297) — Resolve the Touch Bar through its SPI and ADT links instead of selecting a model path.

<details><summary>Unscored evidence to verify</summary>

- **Shared** [`linux:arch/arm64/boot/dts/apple/t8103.dtsi:976`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8103.dtsi#L976) — `TODO: figure out the clocking properly, there may` — verify against the hardware and replace the provisional setting.
- **Shared** [`linux:arch/arm64/boot/dts/apple/t8103.dtsi:1019`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8103.dtsi#L1019) — `resets = <&ps_sio>; /* TODO: verify reset does something` — verify against the hardware and replace the provisional setting.

</details>

### J473

[Hardware and validation](Boards/j473.md) · 1 speaker · compare J413

- [ ] **Aura** [`aura:src/display.c:433`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/display.c#L433) — Board ID gate or table. Match the DCP route and firmware profile. Test takeover and fallback.

<details><summary>Unscored evidence to verify</summary>

- **Shared** [`linux:arch/arm64/boot/dts/apple/t8112.dtsi:1484`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8112.dtsi#L1484) — `TODO: 1 more CLKREQs` — verify against the hardware and replace the provisional setting.
- **Shared** [`linux:arch/arm64/boot/dts/apple/t8112.dtsi:2818`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8112.dtsi#L2818) — `TODO: GPIO unknown` — verify against the hardware and replace the provisional setting.
- **Shared** [`linux:arch/arm64/boot/dts/apple/t8112.dtsi:1021`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8112.dtsi#L1021) — `TODO: figure out the clocking properly, there may` — verify against the hardware and replace the provisional setting.
- **Shared** [`linux:arch/arm64/boot/dts/apple/t8112.dtsi:1064`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8112.dtsi#L1064) — `resets = <&ps_sio>; /* TODO: verify reset does something` — verify against the hardware and replace the provisional setting.

</details>

### J475D

[Hardware and validation](Boards/j475d.md) · 1 speaker · reference

- [ ] **Aura** [`aura:src/display.c:437`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/display.c#L437) (also 1323) — Board ID gate or table. Match the DCP route and firmware profile. Test takeover and fallback.

<details><summary>Unscored evidence to verify</summary>

- **Shared** [`linux:arch/arm64/boot/dts/apple/t602x-common.dtsi:604`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t602x-common.dtsi#L604) — `clock-frequency = <257142848>; /* TODO: check` — verify against the hardware and replace the provisional setting.
- **Shared** [`linux:arch/arm64/boot/dts/apple/t602x-die0.dtsi:1031`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t602x-die0.dtsi#L1031) — `TODO: figure out the clocking properly, there may` — verify against the hardware and replace the provisional setting.

</details>

### J493

[Hardware and validation](Boards/j493.md) · LCD (IPS) · 720p FaceTime HD · 2 speakers (stereo) · compare J413

- [ ] **Aura** [`aura:src/kboot.c:3299`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/kboot.c#L3299) — Resolve the Touch Bar through its SPI and ADT links instead of selecting a model path.

<details><summary>Unscored evidence to verify</summary>

- **Shared** [`linux:arch/arm64/boot/dts/apple/t8112.dtsi:1484`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8112.dtsi#L1484) — `TODO: 1 more CLKREQs` — verify against the hardware and replace the provisional setting.
- **Shared** [`linux:arch/arm64/boot/dts/apple/t8112.dtsi:2818`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8112.dtsi#L2818) — `TODO: GPIO unknown` — verify against the hardware and replace the provisional setting.
- **Shared** [`linux:arch/arm64/boot/dts/apple/t8112.dtsi:1021`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8112.dtsi#L1021) — `TODO: figure out the clocking properly, there may` — verify against the hardware and replace the provisional setting.
- **Shared** [`linux:arch/arm64/boot/dts/apple/t8112.dtsi:1064`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8112.dtsi#L1064) — `resets = <&ps_sio>; /* TODO: verify reset does something` — verify against the hardware and replace the provisional setting.

</details>

### J575D

[Hardware and validation](Boards/j575d.md) · 1 speaker

- [ ] **Aura** [`aura:src/kboot_t6031.c:40`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/kboot_t6031.c#L40) — Board ID gate or table. Match the device capability or firmware interface. Test both sides of the gate.

<details><summary>Unscored evidence to verify</summary>

- **Shared** [`linux:arch/arm64/boot/dts/apple/t6031-die0.dtsi:789`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6031-die0.dtsi#L789) — `TODO: figure out the clocking properly, there may` — verify against the hardware and replace the provisional setting.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6031-dieX.dtsi:275`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6031-dieX.dtsi#L275) — `dcpext0` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6031-dieX.dtsi:384`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6031-dieX.dtsi#L384) — `dcpext1` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6032-gpu.dtsi:102`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6032-gpu.dtsi#L102) — `gpu` disabled. Check live status and gpu handoff before enabling providers.

</details>

### J614C

[Hardware and validation](Boards/j614c.md) · mini-LED (Liquid Retina XDR) · 12MP Center Stage · 6 speakers · reference

- [ ] **Aura** [`aura:src/kboot_atc.c:1724`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/kboot_atc.c#L1724) (also 1725) — Board ID gate or table. Select the port by PHY and controller links. Verify attach and sleep on a sibling.

<details><summary>Unscored evidence to verify</summary>

- **Verify** [`linux:arch/arm64/boot/dts/apple/t6041-j616c-usbc-dcpext2.dtsi:81`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6041-j616c-usbc-dcpext2.dtsi#L81) — Check whether disabled `dcpext2` has a populated port and a loader handoff.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6041-j616c-usbc-dcpext3.dtsi:81`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6041-j616c-usbc-dcpext3.dtsi#L81) — Check whether disabled `dcpext3` has a populated port and a loader handoff.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t604x-extdisp.dtsi:28`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t604x-extdisp.dtsi#L28) — `dcpext0` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t604x-extdisp.dtsi:64`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t604x-extdisp.dtsi#L64) — `dcpext1` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t604x.dtsi:727`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t604x.dtsi#L727) — `dcp` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t604x.dtsi:444`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t604x.dtsi#L444) — `display` disabled. Check live status and display handoff before enabling providers.

</details>

### J616C

[Hardware and validation](Boards/j616c.md) · mini-LED (Liquid Retina XDR) · 12MP Center Stage · 6 speakers · compare J614C

- [ ] **Aura** [`aura:src/kboot_atc.c:1726`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/kboot_atc.c#L1726) (also 1727) — Board ID gate or table. Select the port by PHY and controller links. Verify attach and sleep on a sibling.

<details><summary>Unscored evidence to verify</summary>

- **Verify** [`linux:arch/arm64/boot/dts/apple/t6041-j616c-usbc-dcpext2.dtsi:81`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6041-j616c-usbc-dcpext2.dtsi#L81) — Check whether disabled `dcpext2` has a populated port and a loader handoff.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6041-j616c-usbc-dcpext3.dtsi:81`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6041-j616c-usbc-dcpext3.dtsi#L81) — Check whether disabled `dcpext3` has a populated port and a loader handoff.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t604x-extdisp.dtsi:28`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t604x-extdisp.dtsi#L28) — `dcpext0` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t604x-extdisp.dtsi:64`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t604x-extdisp.dtsi#L64) — `dcpext1` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t604x.dtsi:727`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t604x.dtsi#L727) — `dcp` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t604x.dtsi:444`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t604x.dtsi#L444) — `display` disabled. Check live status and display handoff before enabling providers.

</details>

### J714C

[Hardware and validation](Boards/j714c.md) · mini-LED (Liquid Retina XDR) · 12MP Center Stage · 6 speakers · compare K114C

- [ ] **Aura** [`aura:src/usb.c:178`](https://github.com/aurora-silicon/aura/blob/1ff10058ea81b740d5f5f9b2563bf6006294b47e/src/usb.c#L178) — Board ID gate or table. Select the port by PHY and controller links. Verify attach and sleep on a sibling.

<details><summary>Unscored evidence to verify</summary>

- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-dieX.dtsi:184`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-dieX.dtsi#L184) — `dcpext0` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-gpu-g17c.dtsi:323`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-gpu-g17c.dtsi#L323) — `gpu` disabled. Check live status and gpu handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-isp.dtsi:43`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-isp.dtsi#L43) — `isp0` disabled. Check live status and camera handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-j714c.dts:48`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-j714c.dts#L48) — `display` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-peripherals.dtsi:2692`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-peripherals.dtsi#L2692) — `dcp` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-peripherals.dtsi:2833`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-peripherals.dtsi#L2833) — `dcpext1` disabled. Check live status and ext-display handoff before enabling providers.

</details>

### J716C

[Hardware and validation](Boards/j716c.md) · mini-LED (Liquid Retina XDR) · 12MP Center Stage · 6 speakers · compare K114C

- [ ] **Kernel** [`linux:drivers/soc/apple/sleep-t6050.h:5419`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/soc/apple/sleep-t6050.h#L5419) — Board ID gate or table. Match the device capability or firmware interface. Test both sides of the gate.

<details><summary>Unscored evidence to verify</summary>

- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-gpu-g17c.dtsi:323`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-gpu-g17c.dtsi#L323) — `gpu` disabled. Check live status and gpu handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-isp.dtsi:43`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-isp.dtsi#L43) — `isp0` disabled. Check live status and camera handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-j716c-gpu-panel.dtsi:30`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-j716c-gpu-panel.dtsi#L30) — `display` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-j716c-left-usb4.dtsi:1193`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-j716c-left-usb4.dtsi#L1193) — Check `dcpext0.phys` against k114c (t6050-atc3-hdmi.dtsi:79). Preserve verified routing and trims.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-j716c.dts:198`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-j716c.dts#L198) — Check whether disabled `usb_drd3` has a populated port and a loader handoff.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-peripherals.dtsi:2692`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-peripherals.dtsi#L2692) — `dcp` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:drivers/gpu/drm/aurora/chip.rs:1535`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/aurora/chip.rs#L1535) — Kernel board-named branch. Confirm it tests a capability before renaming.
- **Verify** [`linux:drivers/soc/apple/sleep-t6050.h:5364`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/soc/apple/sleep-t6050.h#L5364) (also 5453) — Kernel board-named branch. Confirm it tests a capability before renaming.

</details>

### J773S

[Hardware and validation](Boards/j773s.md) · 1 speaker · compare J616S

- [ ] **Disabled** [`linux:arch/arm64/boot/dts/apple/t6040-j773s.dts:121`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6040-j773s.dts#L121) — Speaker card held off. Require a validated protection profile and working sense path. Keep muted until then.

<details><summary>Unscored evidence to verify</summary>

- **Verify** [`linux:arch/arm64/boot/dts/apple/t6040-j773s-usbc-dcpext2.dtsi:85`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6040-j773s-usbc-dcpext2.dtsi#L85) — Check whether disabled `dcpext2` has a populated port and a loader handoff.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6040-j773s.dts:171`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6040-j773s.dts#L171) — Check `smc.reg` against j616s (t604x.dtsi:1240). Preserve verified routing and trims.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t604x-extdisp.dtsi:28`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t604x-extdisp.dtsi#L28) — `dcpext0` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t604x-extdisp.dtsi:64`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t604x-extdisp.dtsi#L64) — `dcpext1` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t604x-j575-j773-hdmi.dtsi:103`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t604x-j575-j773-hdmi.dtsi#L103) — Check `dcpext0.phys` against j616s (t6040-j616s-extdisp-usbc.dtsi:54). Preserve verified routing and trims.

</details>

### J815

[Hardware and validation](Boards/j815.md) · LCD (IPS) · 12MP Center Stage · 6 speakers · compare J704

- [ ] **DT** [`linux:arch/arm64/boot/dts/apple/t8142-j813-j815.dtsi:305`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8142-j813-j815.dtsi#L305) — Identical `smc` properties at `t8142-j704-peripherals.dtsi:193`. Share the common definition and diff both DTBs.

<details><summary>Unscored evidence to verify</summary>

- **Verify** [`linux:arch/arm64/boot/dts/apple/t8142-display.dtsi:80`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8142-display.dtsi#L80) — `dcp` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8142-j813-dcpext.dtsi:56`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8142-j813-dcpext.dtsi#L56) — Check `dcpext0.apple,pmp-report` against j704 (t8142-j704-usbc-display.dtsi:104). Preserve verified routing and trims.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8142-j813-dcpext.dtsi:82`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8142-j813-dcpext.dtsi#L82) — Check `dcpext0.phys` against j704 (t8142-j704-usbc-display.dtsi:117). Preserve verified routing and trims.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8142-j813-dcpext.dtsi:124`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8142-j813-dcpext.dtsi#L124) — Check `dcpext1.apple,pmp-report` against j704 (t8142-j704-hdmi.dtsi:205). Preserve verified routing and trims.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8142-j813-dcpext.dtsi:150`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8142-j813-dcpext.dtsi#L150) — Check `dcpext1.phys` against j704 (t8142-j704-hdmi.dtsi:223). Preserve verified routing and trims.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8142-j813-dcpext.dtsi:87`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8142-j813-dcpext.dtsi#L87) — `dcpext0` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8142-j813-dcpext.dtsi:155`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8142-j813-dcpext.dtsi#L155) — `dcpext1` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8142-nvme.dtsi:92`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8142-nvme.dtsi#L92) — Check `nvme.reg` against j704 (t8142-j704.dts:379). Preserve verified routing and trims.

</details>

### J833CT

[Hardware and validation](Boards/j833ct.md) · LCD (IPS) · 12MP Center Stage · 6 speakers · compare J804

- [ ] **DT** [`linux:arch/arm64/boot/dts/apple/t8152.dtsi:11`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8152.dtsi#L11) — `/` uses `aurora,minimal-boot`. Specify the RAM and CPU park handoff explicitly before retiring minimal boot.

<details><summary>Unscored evidence to verify</summary>

- **Verify** [`linux:arch/arm64/boot/dts/apple/t8152-j804.dts:1203`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8152-j804.dts#L1203) — No matching `dcp` label. Check alternate bindings before sharing j804's provider.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8152-j804.dts:43`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8152-j804.dts#L43) — No matching `display` label. Check alternate bindings before sharing j804's provider.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8152-j804.dts:1094`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8152-j804.dts#L1094) — No matching `pcie` label. Check alternate bindings before sharing j804's provider.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8152-j873-gpu.dtsi:94`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8152-j873-gpu.dtsi#L94) — No matching `gpu` label. Check alternate bindings before sharing j804's provider.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8152-j873-nvme.dtsi:31`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8152-j873-nvme.dtsi#L31) — No matching `nvme` label. Check alternate bindings before sharing j804's provider.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8152-peripherals.dtsi:592`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8152-peripherals.dtsi#L592) — `avd` disabled. Check live status and video handoff before enabling providers.

</details>

### J273A

[Hardware and validation](Boards/j273a.md) · **No primary DTS found**

No scored matches.

### J313

[Hardware and validation](Boards/j313.md) · LCD (IPS) · 720p FaceTime HD · 2 speakers (stereo) · reference

No scored matches.

<details><summary>Unscored evidence to verify</summary>

- **Shared** [`linux:arch/arm64/boot/dts/apple/t8103.dtsi:976`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8103.dtsi#L976) — `TODO: figure out the clocking properly, there may` — verify against the hardware and replace the provisional setting.
- **Shared** [`linux:arch/arm64/boot/dts/apple/t8103.dtsi:1019`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8103.dtsi#L1019) — `resets = <&ps_sio>; /* TODO: verify reset does something` — verify against the hardware and replace the provisional setting.

</details>

### J314C

[Hardware and validation](Boards/j314c.md) · mini-LED (Liquid Retina XDR) · 1080p FaceTime HD · 6 speakers, force-cancelling woofers · reference

No scored matches.

<details><summary>Unscored evidence to verify</summary>

- **Shared** [`linux:arch/arm64/boot/dts/apple/t600x-die0.dtsi:962`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t600x-die0.dtsi#L962) — `TODO: figure out the clocking properly, there may` — verify against the hardware and replace the provisional setting.
- **Shared** [`linux:arch/arm64/boot/dts/apple/t600x-dieX.dtsi:387`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t600x-dieX.dtsi#L387) — `resets = <&DIE_NODE(ps_sio)>; /* TODO: verify reset does something` — verify against the hardware and replace the provisional setting.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t600x-dieX.dtsi:132`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t600x-dieX.dtsi#L132) — `dcpext0` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:drivers/soc/apple/sleep.c:13075`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/soc/apple/sleep.c#L13075) (also 13119, 13123) — Kernel board-named branch. Confirm it tests a capability before renaming.

</details>

### J314S

[Hardware and validation](Boards/j314s.md) · mini-LED (Liquid Retina XDR) · 1080p FaceTime HD · 6 speakers, force-cancelling woofers · reference

No scored matches.

<details><summary>Unscored evidence to verify</summary>

- **Shared** [`linux:arch/arm64/boot/dts/apple/t600x-die0.dtsi:962`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t600x-die0.dtsi#L962) — `TODO: figure out the clocking properly, there may` — verify against the hardware and replace the provisional setting.
- **Shared** [`linux:arch/arm64/boot/dts/apple/t600x-dieX.dtsi:387`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t600x-dieX.dtsi#L387) — `resets = <&DIE_NODE(ps_sio)>; /* TODO: verify reset does something` — verify against the hardware and replace the provisional setting.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t600x-dieX.dtsi:132`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t600x-dieX.dtsi#L132) — `dcpext0` disabled. Check live status and ext-display handoff before enabling providers.

</details>

### J316C

[Hardware and validation](Boards/j316c.md) · mini-LED (Liquid Retina XDR) · 1080p FaceTime HD · 6 speakers, force-cancelling woofers · compare J314C

No scored matches.

<details><summary>Unscored evidence to verify</summary>

- **Shared** [`linux:arch/arm64/boot/dts/apple/t600x-die0.dtsi:962`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t600x-die0.dtsi#L962) — `TODO: figure out the clocking properly, there may` — verify against the hardware and replace the provisional setting.
- **Shared** [`linux:arch/arm64/boot/dts/apple/t600x-dieX.dtsi:387`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t600x-dieX.dtsi#L387) — `resets = <&DIE_NODE(ps_sio)>; /* TODO: verify reset does something` — verify against the hardware and replace the provisional setting.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t600x-dieX.dtsi:132`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t600x-dieX.dtsi#L132) — `dcpext0` disabled. Check live status and ext-display handoff before enabling providers.

</details>

### J316S

[Hardware and validation](Boards/j316s.md) · mini-LED (Liquid Retina XDR) · 1080p FaceTime HD · 6 speakers, force-cancelling woofers · compare J314S

No scored matches.

<details><summary>Unscored evidence to verify</summary>

- **Shared** [`linux:arch/arm64/boot/dts/apple/t600x-die0.dtsi:962`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t600x-die0.dtsi#L962) — `TODO: figure out the clocking properly, there may` — verify against the hardware and replace the provisional setting.
- **Shared** [`linux:arch/arm64/boot/dts/apple/t600x-dieX.dtsi:387`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t600x-dieX.dtsi#L387) — `resets = <&DIE_NODE(ps_sio)>; /* TODO: verify reset does something` — verify against the hardware and replace the provisional setting.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t600x-dieX.dtsi:132`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t600x-dieX.dtsi#L132) — `dcpext0` disabled. Check live status and ext-display handoff before enabling providers.

</details>

### J375D

[Hardware and validation](Boards/j375d.md) · 1 speaker

No scored matches.

<details><summary>Unscored evidence to verify</summary>

- **Shared** [`linux:arch/arm64/boot/dts/apple/t6002.dtsi:337`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6002.dtsi#L337) (also 342) — `TODO: verify` — verify against the hardware and replace the provisional setting.
- **Shared** [`linux:arch/arm64/boot/dts/apple/t600x-die0.dtsi:962`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t600x-die0.dtsi#L962) — `TODO: figure out the clocking properly, there may` — verify against the hardware and replace the provisional setting.
- **Shared** [`linux:arch/arm64/boot/dts/apple/t600x-dieX.dtsi:387`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t600x-dieX.dtsi#L387) — `resets = <&DIE_NODE(ps_sio)>; /* TODO: verify reset does something` — verify against the hardware and replace the provisional setting.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t600x-dieX.dtsi:132`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t600x-dieX.dtsi#L132) — `dcpext0` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t600x-dieX.dtsi:211`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t600x-dieX.dtsi#L211) — `dcpext1` disabled. Check live status and ext-display handoff before enabling providers.

</details>

### J413

[Hardware and validation](Boards/j413.md) · LCD (IPS) · 1080p FaceTime HD · 4 speakers · reference

No scored matches.

<details><summary>Unscored evidence to verify</summary>

- **Shared** [`linux:arch/arm64/boot/dts/apple/t8112.dtsi:1484`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8112.dtsi#L1484) — `TODO: 1 more CLKREQs` — verify against the hardware and replace the provisional setting.
- **Shared** [`linux:arch/arm64/boot/dts/apple/t8112.dtsi:2818`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8112.dtsi#L2818) — `TODO: GPIO unknown` — verify against the hardware and replace the provisional setting.
- **Shared** [`linux:arch/arm64/boot/dts/apple/t8112.dtsi:1021`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8112.dtsi#L1021) — `TODO: figure out the clocking properly, there may` — verify against the hardware and replace the provisional setting.
- **Shared** [`linux:arch/arm64/boot/dts/apple/t8112.dtsi:1064`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8112.dtsi#L1064) — `resets = <&ps_sio>; /* TODO: verify reset does something` — verify against the hardware and replace the provisional setting.

</details>

### J414C

[Hardware and validation](Boards/j414c.md) · mini-LED (Liquid Retina XDR) · 1080p FaceTime HD · 6 speakers · reference

No scored matches.

<details><summary>Unscored evidence to verify</summary>

- **Shared** [`linux:arch/arm64/boot/dts/apple/t602x-common.dtsi:604`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t602x-common.dtsi#L604) — `clock-frequency = <257142848>; /* TODO: check` — verify against the hardware and replace the provisional setting.
- **Shared** [`linux:arch/arm64/boot/dts/apple/t602x-die0.dtsi:1031`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t602x-die0.dtsi#L1031) — `TODO: figure out the clocking properly, there may` — verify against the hardware and replace the provisional setting.

</details>

### J414S

[Hardware and validation](Boards/j414s.md) · mini-LED (Liquid Retina XDR) · 1080p FaceTime HD · 6 speakers · reference

No scored matches.

<details><summary>Unscored evidence to verify</summary>

- **Shared** [`linux:arch/arm64/boot/dts/apple/t602x-common.dtsi:604`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t602x-common.dtsi#L604) — `clock-frequency = <257142848>; /* TODO: check` — verify against the hardware and replace the provisional setting.
- **Shared** [`linux:arch/arm64/boot/dts/apple/t602x-die0.dtsi:1031`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t602x-die0.dtsi#L1031) — `TODO: figure out the clocking properly, there may` — verify against the hardware and replace the provisional setting.
- **Verify** [`linux:drivers/soc/apple/sbio.rs:1407`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/soc/apple/sbio.rs#L1407) (also 1998) — Kernel board-named branch. Confirm it tests a capability before renaming.

</details>

### J415

[Hardware and validation](Boards/j415.md) · LCD (IPS) · 1080p FaceTime HD · 6 speakers · compare J413

No scored matches.

<details><summary>Unscored evidence to verify</summary>

- **Shared** [`linux:arch/arm64/boot/dts/apple/t8112.dtsi:1484`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8112.dtsi#L1484) — `TODO: 1 more CLKREQs` — verify against the hardware and replace the provisional setting.
- **Shared** [`linux:arch/arm64/boot/dts/apple/t8112.dtsi:2818`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8112.dtsi#L2818) — `TODO: GPIO unknown` — verify against the hardware and replace the provisional setting.
- **Shared** [`linux:arch/arm64/boot/dts/apple/t8112.dtsi:1021`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8112.dtsi#L1021) — `TODO: figure out the clocking properly, there may` — verify against the hardware and replace the provisional setting.
- **Shared** [`linux:arch/arm64/boot/dts/apple/t8112.dtsi:1064`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8112.dtsi#L1064) — `resets = <&ps_sio>; /* TODO: verify reset does something` — verify against the hardware and replace the provisional setting.

</details>

### J416C

[Hardware and validation](Boards/j416c.md) · mini-LED (Liquid Retina XDR) · 1080p FaceTime HD · 6 speakers · compare J414C

No scored matches.

<details><summary>Unscored evidence to verify</summary>

- **Shared** [`linux:arch/arm64/boot/dts/apple/t602x-common.dtsi:604`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t602x-common.dtsi#L604) — `clock-frequency = <257142848>; /* TODO: check` — verify against the hardware and replace the provisional setting.
- **Shared** [`linux:arch/arm64/boot/dts/apple/t602x-die0.dtsi:1031`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t602x-die0.dtsi#L1031) — `TODO: figure out the clocking properly, there may` — verify against the hardware and replace the provisional setting.

</details>

### J416S

[Hardware and validation](Boards/j416s.md) · mini-LED (Liquid Retina XDR) · 1080p FaceTime HD · 6 speakers · compare J414S

No scored matches.

<details><summary>Unscored evidence to verify</summary>

- **Shared** [`linux:arch/arm64/boot/dts/apple/t602x-common.dtsi:604`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t602x-common.dtsi#L604) — `clock-frequency = <257142848>; /* TODO: check` — verify against the hardware and replace the provisional setting.
- **Shared** [`linux:arch/arm64/boot/dts/apple/t602x-die0.dtsi:1031`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t602x-die0.dtsi#L1031) — `TODO: figure out the clocking properly, there may` — verify against the hardware and replace the provisional setting.

</details>

### J433

[Hardware and validation](Boards/j433.md) · LCD (IPS) · 1080p FaceTime HD · 6 speakers, force-cancelling woofers · reference

No scored matches.

<details><summary>Unscored evidence to verify</summary>

- **Shared** [`linux:arch/arm64/boot/dts/apple/t8122-pmgr.dtsi:212`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8122-pmgr.dtsi#L212) (also 257) — `apple,always-on; /* TODO: figure out if we can enable PM here` — verify against the hardware and replace the provisional setting.
- **Shared** [`linux:arch/arm64/boot/dts/apple/t8122.dtsi:668`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8122.dtsi#L668) — `TODO: figure out the clocking properly, there may` — verify against the hardware and replace the provisional setting.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8122-dcp.dtsi:123`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8122-dcp.dtsi#L123) — `dcp` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8122-dcp.dtsi:38`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8122-dcp.dtsi#L38) — `display` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8122-gpu.dtsi:60`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8122-gpu.dtsi#L60) — `gpu` disabled. Check live status and gpu handoff before enabling providers.

</details>

### J434

[Hardware and validation](Boards/j434.md) · LCD (IPS) · 1080p FaceTime HD · 6 speakers, force-cancelling woofers · compare J433

No scored matches.

<details><summary>Unscored evidence to verify</summary>

- **Shared** [`linux:arch/arm64/boot/dts/apple/t8122-pmgr.dtsi:212`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8122-pmgr.dtsi#L212) (also 257) — `apple,always-on; /* TODO: figure out if we can enable PM here` — verify against the hardware and replace the provisional setting.
- **Shared** [`linux:arch/arm64/boot/dts/apple/t8122.dtsi:668`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8122.dtsi#L668) — `TODO: figure out the clocking properly, there may` — verify against the hardware and replace the provisional setting.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8122-dcp.dtsi:123`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8122-dcp.dtsi#L123) — `dcp` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8122-dcp.dtsi:38`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8122-dcp.dtsi#L38) — `display` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8122-gpu.dtsi:60`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8122-gpu.dtsi#L60) — `gpu` disabled. Check live status and gpu handoff before enabling providers.

</details>

### J456

[Hardware and validation](Boards/j456.md) · LCD (IPS) · 1080p FaceTime HD · 6 speakers, force-cancelling woofers · compare J313

No scored matches.

<details><summary>Unscored evidence to verify</summary>

- **Shared** [`linux:arch/arm64/boot/dts/apple/t8103.dtsi:976`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8103.dtsi#L976) — `TODO: figure out the clocking properly, there may` — verify against the hardware and replace the provisional setting.
- **Shared** [`linux:arch/arm64/boot/dts/apple/t8103.dtsi:1019`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8103.dtsi#L1019) — `resets = <&ps_sio>; /* TODO: verify reset does something` — verify against the hardware and replace the provisional setting.

</details>

### J457

[Hardware and validation](Boards/j457.md) · LCD (IPS) · 1080p FaceTime HD · 6 speakers, force-cancelling woofers · compare J313

No scored matches.

<details><summary>Unscored evidence to verify</summary>

- **Shared** [`linux:arch/arm64/boot/dts/apple/t8103.dtsi:976`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8103.dtsi#L976) — `TODO: figure out the clocking properly, there may` — verify against the hardware and replace the provisional setting.
- **Shared** [`linux:arch/arm64/boot/dts/apple/t8103.dtsi:1019`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8103.dtsi#L1019) — `resets = <&ps_sio>; /* TODO: verify reset does something` — verify against the hardware and replace the provisional setting.

</details>

### J504

[Hardware and validation](Boards/j504.md) · mini-LED (Liquid Retina XDR) · 1080p FaceTime HD · 6 speakers, force-cancelling woofers · compare J433

No scored matches.

<details><summary>Unscored evidence to verify</summary>

- **Shared** [`linux:arch/arm64/boot/dts/apple/t8122-pmgr.dtsi:212`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8122-pmgr.dtsi#L212) (also 257) — `apple,always-on; /* TODO: figure out if we can enable PM here` — verify against the hardware and replace the provisional setting.
- **Shared** [`linux:arch/arm64/boot/dts/apple/t8122.dtsi:668`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8122.dtsi#L668) — `TODO: figure out the clocking properly, there may` — verify against the hardware and replace the provisional setting.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8122-dcp.dtsi:123`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8122-dcp.dtsi#L123) — `dcp` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8122-dcp.dtsi:38`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8122-dcp.dtsi#L38) — `display` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t8122-gpu.dtsi:60`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t8122-gpu.dtsi#L60) — `gpu` disabled. Check live status and gpu handoff before enabling providers.

</details>

### J514M

[Hardware and validation](Boards/j514m.md) · mini-LED (Liquid Retina XDR) · 1080p FaceTime HD · 6 speakers, force-cancelling woofers · reference

No scored matches.

<details><summary>Unscored evidence to verify</summary>

- **Shared** [`linux:arch/arm64/boot/dts/apple/t6031-die0.dtsi:789`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6031-die0.dtsi#L789) — `TODO: figure out the clocking properly, there may` — verify against the hardware and replace the provisional setting.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6031-dcp.dtsi:116`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6031-dcp.dtsi#L116) — `dcp` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6031-dcp.dtsi:34`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6031-dcp.dtsi#L34) — `display` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6031-dieX.dtsi:275`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6031-dieX.dtsi#L275) — `dcpext0` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6031-dieX.dtsi:384`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6031-dieX.dtsi#L384) — `dcpext1` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6031-gpu.dtsi:104`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6031-gpu.dtsi#L104) — `gpu` disabled. Check live status and gpu handoff before enabling providers.

</details>

### J516M

[Hardware and validation](Boards/j516m.md) · mini-LED (Liquid Retina XDR) · 1080p FaceTime HD · 6 speakers, force-cancelling woofers · compare J514M

No scored matches.

<details><summary>Unscored evidence to verify</summary>

- **Shared** [`linux:arch/arm64/boot/dts/apple/t6031-die0.dtsi:789`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6031-die0.dtsi#L789) — `TODO: figure out the clocking properly, there may` — verify against the hardware and replace the provisional setting.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6031-dcp.dtsi:116`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6031-dcp.dtsi#L116) — `dcp` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6031-dcp.dtsi:34`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6031-dcp.dtsi#L34) — `display` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6031-dieX.dtsi:275`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6031-dieX.dtsi#L275) — `dcpext0` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6031-dieX.dtsi:384`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6031-dieX.dtsi#L384) — `dcpext1` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6031-gpu.dtsi:104`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6031-gpu.dtsi#L104) — `gpu` disabled. Check live status and gpu handoff before enabling providers.

</details>

### J616S

[Hardware and validation](Boards/j616s.md) · mini-LED (Liquid Retina XDR) · 12MP Center Stage · 6 speakers · reference

No scored matches.

<details><summary>Unscored evidence to verify</summary>

- **Verify** [`linux:arch/arm64/boot/dts/apple/t604x-extdisp.dtsi:28`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t604x-extdisp.dtsi#L28) — `dcpext0` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t604x-extdisp.dtsi:64`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t604x-extdisp.dtsi#L64) — `dcpext1` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t604x.dtsi:727`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t604x.dtsi#L727) — `dcp` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t604x.dtsi:444`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t604x.dtsi#L444) — `display` disabled. Check live status and display handoff before enabling providers.

</details>

### J775D

[Hardware and validation](Boards/j775d.md) · 1 speaker

No scored matches.

<details><summary>Unscored evidence to verify</summary>

- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-dieX.dtsi:184`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-dieX.dtsi#L184) — `dcpext0` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-peripherals.dtsi:2833`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-peripherals.dtsi#L2833) — `dcpext1` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-peripherals.dtsi:3461`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-peripherals.dtsi#L3461) — `sgx` disabled. Check live status and gpu handoff before enabling providers.
- **Verify** [`linux:drivers/gpu/drm/aurora/chip.rs:1536`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/drivers/gpu/drm/aurora/chip.rs#L1536) — Kernel board-named branch. Confirm it tests a capability before renaming.

</details>

### J873S

[Hardware and validation](Boards/j873s.md) · 1 speaker · compare K114S

No scored matches.

<details><summary>Unscored evidence to verify</summary>

- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-die0.dtsi:1019`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-die0.dtsi#L1019) — Check `dcpext0.phys` against k114s (t6050-atc3-hdmi.dtsi:79). Preserve verified routing and trims.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-dieX.dtsi:184`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-dieX.dtsi#L184) — `dcpext0` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-j873s.dts:58`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-j873s.dts#L58) — Check `pcie0.reg` against k114s (t6050-k114-k116.dtsi:175). Preserve verified routing and trims.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-peripherals.dtsi:2833`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-peripherals.dtsi#L2833) — `dcpext1` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-peripherals.dtsi:3461`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-peripherals.dtsi#L3461) — `sgx` disabled. Check live status and gpu handoff before enabling providers.

</details>

### K114C

[Hardware and validation](Boards/k114c.md) · tandem OLED (XDR) · 12MP Center Stage · 6 speakers · reference

No scored matches.

<details><summary>Unscored evidence to verify</summary>

- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-dieX.dtsi:184`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-dieX.dtsi#L184) — `dcpext0` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-isp.dtsi:43`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-isp.dtsi#L43) — `isp0` disabled. Check live status and camera handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-k114-k116-display.dtsi:29`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-k114-k116-display.dtsi#L29) — `display` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-peripherals.dtsi:2692`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-peripherals.dtsi#L2692) — `dcp` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-peripherals.dtsi:2833`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-peripherals.dtsi#L2833) — `dcpext1` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-peripherals.dtsi:3461`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-peripherals.dtsi#L3461) — `sgx` disabled. Check live status and gpu handoff before enabling providers.

</details>

### K114S

[Hardware and validation](Boards/k114s.md) · tandem OLED (XDR) · 12MP Center Stage · 6 speakers · reference

No scored matches.

<details><summary>Unscored evidence to verify</summary>

- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-dieX.dtsi:184`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-dieX.dtsi#L184) — `dcpext0` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-isp.dtsi:43`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-isp.dtsi#L43) — `isp0` disabled. Check live status and camera handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-k114-k116-display.dtsi:29`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-k114-k116-display.dtsi#L29) — `display` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-peripherals.dtsi:2692`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-peripherals.dtsi#L2692) — `dcp` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-peripherals.dtsi:2833`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-peripherals.dtsi#L2833) — `dcpext1` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-peripherals.dtsi:3461`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-peripherals.dtsi#L3461) — `sgx` disabled. Check live status and gpu handoff before enabling providers.

</details>

### K116C

[Hardware and validation](Boards/k116c.md) · tandem OLED (XDR) · 12MP Center Stage · 6 speakers · compare K114C

No scored matches.

<details><summary>Unscored evidence to verify</summary>

- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-dieX.dtsi:184`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-dieX.dtsi#L184) — `dcpext0` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-isp.dtsi:43`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-isp.dtsi#L43) — `isp0` disabled. Check live status and camera handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-k114-k116-display.dtsi:29`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-k114-k116-display.dtsi#L29) — `display` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-peripherals.dtsi:3458`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-peripherals.dtsi#L3458) — Check `sgx.power-domains` against k114c (t6050-k114c.dts:154). Preserve verified routing and trims.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-peripherals.dtsi:2692`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-peripherals.dtsi#L2692) — `dcp` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-peripherals.dtsi:2833`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-peripherals.dtsi#L2833) — `dcpext1` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-peripherals.dtsi:3461`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-peripherals.dtsi#L3461) — `sgx` disabled. Check live status and gpu handoff before enabling providers.

</details>

### K116S

[Hardware and validation](Boards/k116s.md) · tandem OLED (XDR) · 12MP Center Stage · 6 speakers · compare K114S

No scored matches.

<details><summary>Unscored evidence to verify</summary>

- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-dieX.dtsi:184`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-dieX.dtsi#L184) — `dcpext0` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-isp.dtsi:43`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-isp.dtsi#L43) — `isp0` disabled. Check live status and camera handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-k114-k116-display.dtsi:29`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-k114-k116-display.dtsi#L29) — `display` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-peripherals.dtsi:2692`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-peripherals.dtsi#L2692) — `dcp` disabled. Check live status and display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-peripherals.dtsi:2833`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-peripherals.dtsi#L2833) — `dcpext1` disabled. Check live status and ext-display handoff before enabling providers.
- **Verify** [`linux:arch/arm64/boot/dts/apple/t6050-peripherals.dtsi:3461`](https://github.com/aurora-silicon/linux/blob/d40edc878e72ff0e2903bd1e63ce23784cc09180/arch/arm64/boot/dts/apple/t6050-peripherals.dtsi#L3461) — `sgx` disabled. Check live status and gpu handoff before enabling providers.

</details>
