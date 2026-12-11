# ALSA UCM #47 internal array discovery on J700

J700 ran Linux `7.3.0-864126f1e305-48356847381.1-aurora-edge`. A read-only `alsaucm` dump on exact UCM `a2c53716c4ad6d70ced4400ade54428c4b6a9dd0` selected capture device 0 on `AppleJ700Mic` via the `hpai` identity, with 2 capture channels and the Internal Mic Jack control. The normal selector excluded `lpai`, the alternate-selector fixture resolved device 1, and a no-match fixture omitted `CapturePCM` while keeping `HiFi` valid. [Author validation](https://github.com/aurora-silicon/alsa-ucm-conf-asahi/pull/47)
