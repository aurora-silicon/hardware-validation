# Mesa #2438 bitfield immediate peer on J616s

J616s (M4 Pro, G16S B1) ran kernel `7.3.0-876e1144deec-48614616166.1-aurora-edge`. The operator compared exact Mesa `bab88fa3575b3e4896f05be4dc2c42fd4fdbb970` with control `4c4d605e5b206d0837dfe10a8d7679399ecc8335` using Fedora 45 Borealis per-process overlays. `vulkaninfo --summary` confirmed the loaded build in each arm. Both passed 3,072 of 3,072 `dEQP-VK.spirv_assembly.instruction.*.bit_field_*` cases with zero failures, warnings or GPU faults. [Native receipt](https://github.com/aurora-silicon/mesa/pull/2438#issuecomment-7634488348)
