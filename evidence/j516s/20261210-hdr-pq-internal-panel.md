# J516s internal-panel HDR (PQ) check, 2026-12-10 21:57Z

- Kernel `7.3.0-m9305301a4961` (linux main `9305301a4961`, stock default `M3-MAIN-9305`; HDR returned with linux#5305), aura Stage 2 `1.0.0b20-g10f2289c`, boot `b188415d`.
- Method: plasmalogin stopped; full-screen XRGB2101010 fills on eDP-1 through the connector properties a compositor uses (Colorspace BT2020_RGB + HDR_OUTPUT_METADATA ST 2084, MaxCLL 1600), 12 s each, backlight 60 nits; SMC Total System Power sampled each second, settled value = mean of the last 4 samples.
- Bar (linux#4171): PQ 100 within 10 % of SDR white; PQ 1600 at least 5 W above SDR white; PQ 100 <= 203 <= 600 <= 1600; SDR white after PQ within 10 % of SDR white before; 0 DCP crashes, 0 mode sets, 0 USB-C cable events (counted after the compositor stopped).
- Result: **PASS**. PQ 100 = 7.01 W vs SDR white 6.79 W (+3 %); PQ 1600 = 27.29 W (+20.5 W); SDR white after PQ = 6.67 W (-2 %). The old #4171 failure drew ~27 W at every PQ level; here power tracks the PQ code.

```
CASE sdr0      rc=0 settled_mW=  6034 bl=60 | output_edr: 0  | series_mW: 5906 6379 6689 6900 7076 6952 6059 5984 6049 6047
CASE sdrw      rc=0 settled_mW=  6786 bl=60 | output_edr: 0  | series_mW: 6051 6799 7323 6972 6847 6888 6841 6771 6750 6743 6928 6724
CASE pq100     rc=0 settled_mW=  7007 bl=60 | output_edr: 1  | series_mW: 6311 8242 8336 7301 7021 7027 7183 6993 7029 6981 7022 6999
CASE pq203     rc=0 settled_mW=  7817 bl=60 | output_edr: 1  | series_mW: 8308 8580 8251 8167 8281 8077 7906 7887 7801 7824 7817 7828
CASE pq600     rc=0 settled_mW= 12920 bl=60 | output_edr: 1  | series_mW: 7485 14997 14393 13792 13226 12889 12897 12904 12941 12941 12904 12896
CASE pq1600    rc=0 settled_mW= 27289 bl=60 | output_edr: 1  | series_mW: 13779 27583 27306 27344 27293 27275 27307 27307 27299 27314 27284 27260
CASE sdrw_after rc=0 settled_mW=  6672 bl=60 | output_edr: 0  | series_mW: 20179 10913 8085 6500 6582 6624 6630 6672 6705 6654 6669 6660
DCP crash lines: 0; mode-set lines: 0; USB-C cable events: 0; backlight 60 nits, restored to 425
HDR RESULT PASS: SDR black/white 6034/6786 mW, PQ 100/203/600/1600 7007/7817/12920/27289 mW, SDR white after PQ 6672 mW
```
