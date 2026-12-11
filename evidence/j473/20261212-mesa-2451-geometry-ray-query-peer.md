# Mesa #2451 software geometry ray-query peer on J473

J473 (M2, G14G B0) ran kernel `7.3.0-a83e69cc592b-48509991698.1-aurora-edge`. The operator compared exact Mesa `5f007108d6e5f519271ddbbfa4933f22ab187f26` with control `4c4d605e5b206d0837dfe10a8d7679399ecc8335` using Fedora 45 Borealis per-process overlays. `vulkaninfo --summary` confirmed the loaded build in each arm. All 30 geometry election cases passed on the candidate, up from zero, with zero new kernel log lines or GPU faults. [Native receipt](https://github.com/aurora-silicon/mesa/pull/2451#issuecomment-7634553540)

| Suite | Control passes | Candidate passes |
| --- | ---: | ---: |
| Mutable descriptor acceleration structure geometry cases | 0/30 | 30/30 |
| Mutable descriptor acceleration structure full set | 150/360 | 180/360 |
| Descriptor-buffer geometry acceleration structure | 9/12 | 9/12 |
| Geometry shader ray-query cases | 247/496 | 247/496 |
