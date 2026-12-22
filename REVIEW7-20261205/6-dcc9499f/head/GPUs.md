# GPUs

[Back to the board](README.md) · [Chips](Chips.md) · [Boards](Boards/README.md)

Every Apple GPU generation, by the Mesa chip name. Generated from `gpus.yml` by `tools/hv render`.

| GPU | ISA | Chips | Mesa | Driver status |
|---|---|---|---|---|
| [G13G](#g13g) | AGX2 | [M1](Chips.md#m1) | agx2 | Gallium GL + Borealis Vulkan 1.4 (AGX2 path); Vulkan ray query in software, no RT pipeline; coopmat on |
| [G13X](#g13x) | AGX2 | [M1 Pro](Chips.md#m1-pro), [M1 Max](Chips.md#m1-max), [M1 Ultra](Chips.md#m1-ultra) | agx2 | Gallium GL + Borealis Vulkan 1.4 (AGX2 path); Vulkan ray query in software, no RT pipeline; coopmat on |
| [G14G](#g14g) | AGX2 | [M2](Chips.md#m2) | agx2 | Gallium GL + Borealis Vulkan 1.4 (AGX2 path); Vulkan ray query in software, no RT pipeline; coopmat on |
| [G14X](#g14x) | AGX2 | [M2 Pro](Chips.md#m2-pro), [M2 Max](Chips.md#m2-max), [M2 Ultra](Chips.md#m2-ultra) | agx2 | Gallium GL + Borealis Vulkan 1.4 (AGX2 path); Vulkan ray query in software, no RT pipeline; coopmat on |
| [G15P](#g15p) | AGX2 |  |  | recognised only (diagnostics); device open refuses it |
| [G15G](#g15g) | AGX3B | [M3](Chips.md#m3) | native-agx3 | Borealis Vulkan 1.4 + GL running; hardware ray query + RT pipeline (kernel-gated); VK_EXT_mesh_shader not exposed; coopmat on |
| [G15S](#g15s) | AGX3B | [M3 Pro](Chips.md#m3-pro) | native-agx3 | Borealis Vulkan 1.4 running; hardware ray query (kernel-gated); VK_EXT_mesh_shader not exposed; coopmat on |
| [G15C](#g15c) | AGX3B | [M3 Max (16-core CPU)](Chips.md#m3-max-16-core-cpu) | native-agx3 | admitted by Mesa (T6031, 4 clusters, legacy HAL); no render node on the main kernel with firmware 27.2 yet |
| [G15D](#g15d) | AGX3B |  |  | recognised only: no Mesa admission row, device open refuses it |
| [G16P](#g16p) | AGX3B |  |  | recognised only (diagnostics); device open refuses it |
| [G16G](#g16g) | AGX3B | [M4](Chips.md#m4) | native-agx3 | Borealis Vulkan 1.4 running; hardware ray query (kernel-gated); mesh shaders only when the kernel reports mesh output; coopmat on |
| [G16S](#g16s) | AGX3B | [M4 Pro](Chips.md#m4-pro) |  | not runnable as G16S (path NONE); the M4 Pro runs as G17P on the G17 kernel runtime |
| [G16C](#g16c) | AGX3B | [M4 Max](Chips.md#m4-max) |  | not runnable as G16C (path NONE); the M4 Max runs as G17P on the G17 kernel runtime |
| [G17P](#g17p) | AGX3B | [M4 Pro](Chips.md#m4-pro), [M4 Max](Chips.md#m4-max), [A18 Pro](Chips.md#a18-pro) | native-agx3 | Borealis Vulkan 1.4 + GL running; hardware ray query, acceleration structures, RT pipeline, mesh + task shaders; coopmat on |
| [G17A](#g17a) | AGX3B |  |  | recognised only (diagnostics); device open refuses it |
| [G17G](#g17g) | AGX3C | [M5](Chips.md#m5) | hal300 | admitted on the M5 contract (not declared complete): Vulkan ray query + RT pipeline (kernel compute resources), mesh with kernel render-resources v2, coopmat incl. VK_NV_cooperative_matrix2 |
| [G17S](#g17s) | AGX3C | [M5 Pro](Chips.md#m5-pro) | hal300 | admitted on the M5 contract: Vulkan ray query + RT pipeline (kernel compute resources), mesh with kernel render-resources v2, coopmat incl. VK_NV_cooperative_matrix2 |
| [G17C](#g17c) | AGX3C | [M5 Max](Chips.md#m5-max) | hal300 | admitted on the M5 contract: Vulkan ray query + RT pipeline (kernel compute resources), mesh with kernel render-resources v2, coopmat incl. VK_NV_cooperative_matrix2 |
| [G17D](#g17d) | AGX3C | [M5 Ultra](Chips.md#m5-ultra) | hal300 | admitted on the M5 contract; GL runs through zink over Borealis (the Gallium driver refuses this chip) |
| [G18G](#g18g) | AGX3D | [M6](Chips.md#m6) | hal300 | experimental bring-up: M5 command paths with agx3d code; rendering unqualified; no ray tracing, mesh or coopmat exposed |

## G13G

Chips: [M1](Chips.md#m1)

Single-cluster AGX2 part. No hardware ray tracing: Vulkan ray query uses a shader-only traversal on AGX2.

| Field | Value | Source |
|---|---|---|
| isa | AGX2 | [Mesa agx_chip.h](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/lib/agx_chip.h) |
| path | agx2 | [Mesa agx_chip.h](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/lib/agx_chip.h) |
| uapi | asahi DRM: legacy backends on firmware 12.3 and 13.5; separate firmware 27.2 backend for T8103 | [kernel driver.rs](https://github.com/aurora-silicon/linux/blob/main/drivers/gpu/drm/asahi/driver.rs) |
| firmware | 12.3, 13.5, 27.2 | [kernel driver.rs](https://github.com/aurora-silicon/linux/blob/main/drivers/gpu/drm/asahi/driver.rs) |
| features.ray tracing | no | [Mesa hk_physical_device.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_physical_device.c) |
| features.mesh shading | no | [Mesa hk_physical_device.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_physical_device.c) |
| features.cooperative matrix | yes | [Mesa hk_physical_device.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_physical_device.c) |
| driver.mesa | Gallium GL + Borealis Vulkan 1.4 (AGX2 path); Vulkan ray query in software, no RT pipeline; coopmat on | [Mesa hk_physical_device.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_physical_device.c) |

## G13X

Chips: [M1 Pro](Chips.md#m1-pro), [M1 Max](Chips.md#m1-max), [M1 Ultra](Chips.md#m1-ultra)

Mesa folds the multi-cluster M1 parts into one row: the kernel reports variant S (M1 Pro), C (M1 Max) or D (M1 Ultra) and agx_chip_from_identity() maps all three to G13X.

Benchmarks: [Geekbench 6.7.1 Vulkan 50488, M1 Pro (j316s)](https://browser.geekbench.com/v6/compute/7003717) · [Geekbench 6.7.1 OpenCL, M1 Pro (j316s)](https://browser.geekbench.com/v6/compute/7003570) · [Geekbench 6 macOS 26.2 Metal 70023, same M1 Pro (reference)](https://browser.geekbench.com/v6/compute/7003794)

| Field | Value | Source |
|---|---|---|
| isa | AGX2 | [Mesa agx_chip.h](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/lib/agx_chip.h) |
| path | agx2 | [Mesa agx_chip.h](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/lib/agx_chip.h) |
| uapi | asahi DRM: legacy backends on firmware 12.3 and 13.5 (T6000 G13S, T6001 G13C, T6002 G13D); no 27.2 backend | [kernel t600x.rs](https://github.com/aurora-silicon/linux/blob/main/drivers/gpu/drm/asahi/hw/t600x.rs) |
| firmware | 12.3, 13.5 | [kernel driver.rs](https://github.com/aurora-silicon/linux/blob/main/drivers/gpu/drm/asahi/driver.rs) |
| features.ray tracing | no | [Mesa hk_physical_device.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_physical_device.c) |
| features.mesh shading | no | [Mesa hk_physical_device.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_physical_device.c) |
| features.cooperative matrix | yes | [Mesa hk_physical_device.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_physical_device.c) |
| driver.mesa | Gallium GL + Borealis Vulkan 1.4 (AGX2 path); Vulkan ray query in software, no RT pipeline; coopmat on | [Mesa hk_physical_device.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_physical_device.c) |
| driver.borealis | running on M1 Pro (fw 13.5): gpubench VK/GL, Geekbench 6 Vulkan + OpenCL 8/8, CTS spot checks, 0 GPU faults; GB6 Vulkan 0.71x of macOS Metal on the same Mac | [measured](https://github.com/aurora-silicon/mesa/pull/1654) |

## G14G

Chips: [M2](Chips.md#m2)

Benchmarks: [Geekbench 6.7.1 Vulkan, M2 MacBook Air (j413)](https://browser.geekbench.com/v6/compute/7003583) · [Geekbench 6.7.1 OpenCL, M2 MacBook Air (j413)](https://browser.geekbench.com/v6/compute/7003581) · [Geekbench 6.7.1 Vulkan, M2 Mac mini (j473)](https://browser.geekbench.com/v6/compute/7003649) · [Geekbench 6.7.1 OpenCL, M2 Mac mini (j473)](https://browser.geekbench.com/v6/compute/7003640) · [Geekbench 6 macOS 26.6.2 Metal 42081, M2 MacBook Air (reference)](https://browser.geekbench.com/v6/compute/6987929)

| Field | Value | Source |
|---|---|---|
| isa | AGX2 | [Mesa agx_chip.h](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/lib/agx_chip.h) |
| path | agx2 | [Mesa agx_chip.h](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/lib/agx_chip.h) |
| uapi | asahi DRM: legacy backends on firmware 12.4 and 13.5; separate firmware 27.2 backend for T8112 | [kernel driver.rs](https://github.com/aurora-silicon/linux/blob/main/drivers/gpu/drm/asahi/driver.rs) |
| firmware | 12.4, 13.5, 27.2 | [kernel driver.rs](https://github.com/aurora-silicon/linux/blob/main/drivers/gpu/drm/asahi/driver.rs) |
| features.ray tracing | no | [Mesa hk_physical_device.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_physical_device.c) |
| features.mesh shading | no | [Mesa hk_physical_device.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_physical_device.c) |
| features.cooperative matrix | yes | [Mesa hk_physical_device.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_physical_device.c) |
| driver.mesa | Gallium GL + Borealis Vulkan 1.4 (AGX2 path); Vulkan ray query in software, no RT pipeline; coopmat on | [Mesa hk_physical_device.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_physical_device.c) |
| driver.borealis | running on M2 with firmware 27.2: gpubench 16/16 CRCs, Geekbench 6 Vulkan + OpenCL 8/8, stress, 0 GPU faults | [measured](https://github.com/aurora-silicon/mesa/pull/1670) |

## G14X

Chips: [M2 Pro](Chips.md#m2-pro), [M2 Max](Chips.md#m2-max), [M2 Ultra](Chips.md#m2-ultra)

Mesa folds the multi-cluster M2 parts into one row: the kernel reports variant S (M2 Pro), C (M2 Max) or D (M2 Ultra) and agx_chip_from_identity() maps all three to G14X. Firmware 27.2 is wired for the M2 Pro (T6020) only; M2 Max/Ultra stay on 13.5.

| Field | Value | Source |
|---|---|---|
| isa | AGX2 | [Mesa agx_chip.h](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/lib/agx_chip.h) |
| path | agx2 | [Mesa agx_chip.h](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/lib/agx_chip.h) |
| uapi | asahi DRM: legacy 13.5 backend for T6020 G14S, T6021 G14C, T6022 G14D; firmware 27.2 backend for T6020 (M2 Pro) only | [kernel t602x.rs](https://github.com/aurora-silicon/linux/blob/main/drivers/gpu/drm/asahi/hw/t602x.rs) |
| firmware | 13.5, 27.2 | [kernel driver.rs](https://github.com/aurora-silicon/linux/blob/main/drivers/gpu/drm/asahi/driver.rs) |
| features.ray tracing | no | [Mesa hk_physical_device.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_physical_device.c) |
| features.mesh shading | no | [Mesa hk_physical_device.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_physical_device.c) |
| features.cooperative matrix | yes | [Mesa hk_physical_device.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_physical_device.c) |
| driver.mesa | Gallium GL + Borealis Vulkan 1.4 (AGX2 path); Vulkan ray query in software, no RT pipeline; coopmat on | [Mesa hk_physical_device.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_physical_device.c) |

## G15P

The A16 phone GPU: same generation number as the M3 parts but it executes AGX2. Its command-stream, descriptor and sampler classes are not characterised; no Mac uses it.

| Field | Value | Source |
|---|---|---|
| isa | AGX2 | [Mesa agx_chip.h](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/lib/agx_chip.h) |
| features.cooperative matrix | no | [Mesa agx_chip.h](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/lib/agx_chip.h) |
| driver.mesa | recognised only (diagnostics); device open refuses it | [Mesa agx_chip.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/lib/agx_chip.c) |

## G15G

Chips: [M3](Chips.md#m3)

The only AGX3 part whose compiler must insert explicit scheduling stalls (same agx3b encoding table as the other variant-0 parts). Mesa admits both the M3 runtime and the shared G16 kernel contract.

Benchmarks: [Geekbench 6.7.1 Vulkan, M3 MacBook Air 15 (j615)](https://browser.geekbench.com/v6/compute/7003807) · [Geekbench 6.7.1 OpenCL, M3 MacBook Air 15 (j615)](https://browser.geekbench.com/v6/compute/7003804) · [Geekbench 6.7.1 Vulkan, M3 MacBook Air 13 (j613)](https://browser.geekbench.com/v6/compute/7000665) · [Geekbench 6.7.1 OpenCL, M3 MacBook Air 13 (j613)](https://browser.geekbench.com/v6/compute/7000668)

| Field | Value | Source |
|---|---|---|
| isa | AGX3B | [Mesa agx_chip.h](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/lib/agx_chip.h) |
| path | native-agx3 | [Mesa agx_chip.h](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/lib/agx_chip.h) |
| uapi | asahi DRM: shared G16 backend on firmware 27.2; optional M3 runtime (build option) for the 14.8.3 and J613 26.6.2 firmware | [kernel Kconfig](https://github.com/aurora-silicon/linux/blob/main/drivers/gpu/drm/asahi/Kconfig) |
| firmware | 14.8.3, 26.6.2, 27.2 | [kernel Kconfig](https://github.com/aurora-silicon/linux/blob/main/drivers/gpu/drm/asahi/Kconfig) |
| features.ray tracing | yes | [Mesa hk_physical_device.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_physical_device.c) |
| features.mesh shading | no | [Mesa hk_physical_device.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_physical_device.c) |
| features.cooperative matrix | yes | [Mesa hk_physical_device.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_physical_device.c) |
| driver.mesa | Borealis Vulkan 1.4 + GL running; hardware ray query + RT pipeline (kernel-gated); VK_EXT_mesh_shader not exposed; coopmat on | [Mesa hk_private.h](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_private.h) |
| driver.borealis | running on M3 Air (27.2): gpubench, vkQuake, CTS 2883/2883, stress, 0 faults; hardware ray query + RT pipeline exposed on the default install; mesh not yet (mesa#1652) | [measured](https://github.com/aurora-silicon/hardware-validation/blob/main/evidence/j615/20261205-feed-mesa39.log) |

## G15S

Chips: [M3 Pro](Chips.md#m3-pro)

Benchmarks: [Geekbench 6.7.1 Vulkan, M3 Pro MacBook Pro 16 (j516s)](https://browser.geekbench.com/v6/compute/7001188) · [Geekbench 6.7.1 OpenCL, M3 Pro MacBook Pro 16 (j516s)](https://browser.geekbench.com/v6/compute/7002843)

| Field | Value | Source |
|---|---|---|
| isa | AGX3B | [Mesa agx_chip.h](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/lib/agx_chip.h) |
| path | native-agx3 | [Mesa agx_chip.h](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/lib/agx_chip.h) |
| uapi | asahi DRM: G15 backend (macOS 14.7-14.8 stub firmware) and shared G16 backend on firmware 27.2 | [kernel mod.rs](https://github.com/aurora-silicon/linux/blob/main/drivers/gpu/drm/asahi/g15/mod.rs) |
| firmware | 14.7-14.8, 27.2 | [kernel mod.rs](https://github.com/aurora-silicon/linux/blob/main/drivers/gpu/drm/asahi/g15/mod.rs) |
| features.ray tracing | yes | [Mesa hk_physical_device.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_physical_device.c) |
| features.mesh shading | no | [Mesa hk_physical_device.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_physical_device.c) |
| features.cooperative matrix | yes | [Mesa hk_physical_device.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_physical_device.c) |
| driver.mesa | Borealis Vulkan 1.4 running; hardware ray query (kernel-gated); VK_EXT_mesh_shader not exposed; coopmat on | [Mesa agx_chip.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/lib/agx_chip.c) |
| driver.borealis | running on M3 Pro: vkcube + gpubench 14/14, 0 faults across deep sleep and s2idle; 516/516 dEQP-VK ray_query builtin PASS; mesh not exposed | [measured](https://github.com/aurora-silicon/linux/issues/4021#issuecomment-7422439676) |

## G15C

Chips: [M3 Max (16-core CPU)](Chips.md#m3-max-16-core-cpu)

Mesa's admission row is T6031 (M3 Max 16-core CPU / 40-core GPU) only. The 14-core M3 Max (T6034, 30-core GPU) has its own GPU compatible in the DT so T6031 GPU support stays off it; it is placed here by the M3 Max variant letter (C = Max in the Mesa device name) and is not admitted by kernel or Mesa yet.

| Field | Value | Source |
|---|---|---|
| isa | AGX3B | [Mesa agx_chip.h](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/lib/agx_chip.h) |
| path | native-agx3 | [Mesa agx_chip.h](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/lib/agx_chip.h) |
| uapi | asahi DRM: G15 backend binds T6031; on firmware 27.2 the shared G16 backend admits T6031 but does not start it yet | [kernel Kconfig](https://github.com/aurora-silicon/linux/blob/main/drivers/gpu/drm/asahi/Kconfig) |
| firmware | 27.2 | [kernel mod.rs](https://github.com/aurora-silicon/linux/blob/main/drivers/gpu/drm/asahi/g16/mod.rs) |
| features.ray tracing | yes | [Mesa hk_physical_device.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_physical_device.c) |
| features.mesh shading | no | [Mesa hk_physical_device.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_physical_device.c) |
| features.cooperative matrix | yes | [Mesa hk_physical_device.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_physical_device.c) |
| driver.mesa | admitted by Mesa (T6031, 4 clusters, legacy HAL); no render node on the main kernel with firmware 27.2 yet | [Mesa agx_chip.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/lib/agx_chip.c) |
| driver.borealis | not yet: 27.2 GPU start for the M3 Max is in review (linux#4168) | [measured](https://github.com/aurora-silicon/linux/pull/4168) |

## G15D

Mesa table row with path NONE. The kernel matches the M3 Ultra GPU (T6032) but refuses to start it. Placed on the M3 Ultra by the variant letter (D = Ultra in the Mesa device name).

| Field | Value | Source |
|---|---|---|
| isa | AGX3B | [Mesa agx_chip.h](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/lib/agx_chip.h) |
| driver.mesa | recognised only: no Mesa admission row, device open refuses it | [Mesa agx_chip.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/lib/agx_chip.c) |

## G16P

Phone-class G16 part. Its submission model and Ioto programs were not in the Mac driver corpus; no Mac in this project uses it.

| Field | Value | Source |
|---|---|---|
| isa | AGX3B | [Mesa agx_chip.h](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/lib/agx_chip.h) |
| driver.mesa | recognised only (diagnostics); device open refuses it | [Mesa agx_chip.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/lib/agx_chip.c) |

## G16G

Chips: [M4](Chips.md#m4)

Mesa shares the GEN1 mesh path with G17P on G16G, but only when the kernel advertises mesh output; the shipping kernel does not, so mesh_shading is false today.

Benchmarks: [Geekbench 6.7.1 Vulkan 83131, M4 MacBook Air (j713)](https://browser.geekbench.com/v6/compute/7003575) · [Geekbench 6.7.1 OpenCL 23756, M4 MacBook Air (j713)](https://browser.geekbench.com/v6/compute/7003578)

| Field | Value | Source |
|---|---|---|
| isa | AGX3B | [Mesa agx_chip.h](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/lib/agx_chip.h) |
| path | native-agx3 | [Mesa agx_chip.h](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/lib/agx_chip.h) |
| uapi | asahi DRM: shared G16 backend (classic per-engine rings) on firmware 25G83 (macOS 26.6) and 26B123 (27.2) | [kernel mod.rs](https://github.com/aurora-silicon/linux/blob/main/drivers/gpu/drm/asahi/g16/mod.rs) |
| firmware | 26.6, 27.2 | [kernel t6040.rs (25G83 = macOS 26.6)](https://github.com/aurora-silicon/linux/blob/main/drivers/gpu/drm/asahi/Kconfig; kernel:drivers/gpu/drm/asahi/hw/t6040.rs (25G83 = macOS 26.6)) |
| features.ray tracing | yes | [Mesa hk_private.h](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_private.h) |
| features.mesh shading | no | [Mesa hk_private.h](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_private.h) |
| features.cooperative matrix | yes | [Mesa hk_private.h](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_private.h) |
| driver.mesa | Borealis Vulkan 1.4 running; hardware ray query (kernel-gated); mesh shaders only when the kernel reports mesh output; coopmat on | [Mesa hk_private.h](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_private.h) |
| driver.borealis | running on M4 (27.2): gpubench Vulkan 111/111, Geekbench 6 Vulkan + OpenCL 8/8; hardware ray query 3/3 (515.5 Mray/s); hardware mesh not exposed on the shipping kernel | [measured](https://github.com/aurora-silicon/hardware-validation/blob/main/evidence/j713/20261205-signed-mesa-rt.log) |

## G16S

Chips: [M4 Pro](Chips.md#m4-pro)

Hardware identity of the M4 Pro (T6040, kernel variant S). Mesa returns G16S only when the kernel does NOT publish the G17 runtime contract for chip 0x6040 (USC generation 3 + HAL 200), or when the chip is named from a DT 'apple,agx-g16s' compatible without the device. The aurora/main kernel binds T6040 only through its G17 runtime, which reports generation 16 / variant S with USC 3 + HAL 200, so Mesa opens the M4 Pro as G17P.

| Field | Value | Source |
|---|---|---|
| isa | AGX3B | [Mesa agx_chip.h](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/lib/agx_chip.h) |
| features.cooperative matrix | yes | [Mesa agx_chip.h](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/lib/agx_chip.h) |
| driver.mesa | not runnable as G16S (path NONE); the M4 Pro runs as G17P on the G17 kernel runtime | [Mesa agx_chip.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/lib/agx_chip.c) |

## G16C

Chips: [M4 Max](Chips.md#m4-max)

Hardware identity of the M4 Max (T6041, kernel variant C). Same rule as G16S: Mesa maps variant C to G17P when the kernel publishes chip 0x6041 with USC generation 3 + HAL 200 (the aurora/main G17 runtime always does), else G16C.

| Field | Value | Source |
|---|---|---|
| isa | AGX3B | [Mesa agx_chip.h](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/lib/agx_chip.h) |
| features.cooperative matrix | yes | [Mesa agx_chip.h](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/lib/agx_chip.h) |
| driver.mesa | not runnable as G16C (path NONE); the M4 Max runs as G17P on the G17 kernel runtime | [Mesa agx_chip.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/lib/agx_chip.c) |

## G17P

Chips: [M4 Pro](Chips.md#m4-pro), [M4 Max](Chips.md#m4-max), [A18 Pro](Chips.md#a18-pro)

G17P is an ISA + firmware-interface profile (AGX3B shaders, HAL 200), not one SoC. Mesa maps three chips to it: A18 Pro (T8140, kernel G17 variant P), and M4 Pro (T6040) / M4 Max (T6041), whose kernel identity is G16 variant S / C but which Mesa promotes to G17P when the kernel reports chip id 0x6040 / 0x6041 with USC generation 3 and HAL 200 (agx_params_g17_runtime). The aurora/main kernel runs all three on its G17 runtime. Firmware: A18 Pro 27.0 (26A428); M4 Pro 26.6 (25G83); M4 Max 26.6 (25G83) and 27.2 (26B123), plus an earlier 25F84 build. Performance gates on G17P need rows on each member.

Benchmarks: [Geekbench 6.7.1 Vulkan 193829, M4 Pro MacBook Pro 16 (j616s)](https://browser.geekbench.com/v6/compute/7003644) · [Geekbench 6.7.1 OpenCL 49367, M4 Pro MacBook Pro 16 (j616s)](https://browser.geekbench.com/v6/compute/7003648) · [Geekbench 6 macOS 27.0 Metal 117265, same M4 Pro (reference)](https://browser.geekbench.com/v6/compute/6987964) · [Geekbench 6.7.1 Vulkan, A18 Pro MacBook Neo (j700)](https://browser.geekbench.com/v6/compute/7003192) · [Geekbench 6 macOS Metal 31172, A18 Pro MacBook Neo (reference)](https://browser.geekbench.com/v6/compute/6988004)

| Field | Value | Source |
|---|---|---|
| isa | AGX3B | [Mesa agx_chip.h](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/lib/agx_chip.h) |
| path | native-agx3 | [Mesa agx_chip.h](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/lib/agx_chip.h) |
| uapi | asahi DRM: G17 runtime (dual queueing, HAL 200 interface) for T8140, T6040 and T6041 | [kernel agx_chip.h (submission model)](https://github.com/aurora-silicon/linux/blob/main/drivers/gpu/drm/asahi/driver.rs; mesa:src/asahi/lib/agx_chip.h (submission model)) |
| firmware | 26.6, 27.0, 27.2 | [kernel t8140.rs](https://github.com/aurora-silicon/linux/blob/main/drivers/gpu/drm/asahi/hw/t6041.rs, hw/t6040.rs, hw/t8140.rs) |
| features.ray tracing | yes | [Mesa hk_private.h](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_private.h) |
| features.mesh shading | yes | [Mesa hk_private.h](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_private.h) |
| features.cooperative matrix | yes | [Mesa hk_private.h](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_private.h) |
| driver.mesa | Borealis Vulkan 1.4 + GL running; hardware ray query, acceleration structures, RT pipeline, mesh + task shaders; coopmat on | [Mesa hk_physical_device.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_physical_device.c) |
| driver.borealis | running: M4 Pro and A18 Pro expose ray query, AS, RT pipeline, mesh + task; M4 Pro Geekbench 6 Vulkan 1.653x of macOS 27.0 Metal on the same Mac | [measured](https://github.com/aurora-silicon/hardware-validation/blob/main/evidence/j616s/20261205-board-sync.log) |

## G17A

AGX3B / HAL 200 G17 part outside the Mac corpus; submission model unknown. No Mac in this project uses it.

| Field | Value | Source |
|---|---|---|
| isa | AGX3B | [Mesa agx_chip.h](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/lib/agx_chip.h) |
| driver.mesa | recognised only (diagnostics); device open refuses it | [Mesa agx_chip.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/lib/agx_chip.c) |

## G17G

Chips: [M5](Chips.md#m5)

M5 (T8142). Kernel M5 backend is experimental; the Kconfig also names an earlier 25G76 firmware build.

| Field | Value | Source |
|---|---|---|
| isa | AGX3C | [Mesa agx_chip.h](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/lib/agx_chip.h) |
| path | hal300 | [Mesa agx_chip.h](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/lib/agx_chip.h) |
| uapi | asahi DRM: experimental M5 backend (SKSM-only submission, HAL 300 interface); boot loader must publish the GPU firmware profile | [kernel agx_chip.h (submission model)](https://github.com/aurora-silicon/linux/blob/main/drivers/gpu/drm/asahi/Kconfig; mesa:src/asahi/lib/agx_chip.h (submission model)) |
| firmware | 27.0, 27.2 | [kernel t8142.rs](https://github.com/aurora-silicon/linux/blob/main/drivers/gpu/drm/asahi/hw/t8142.rs) |
| features.ray tracing | yes | [Mesa hk_physical_device.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_physical_device.c) |
| features.mesh shading | yes | [Mesa hk_physical_device.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_physical_device.c) |
| features.cooperative matrix | yes | [Mesa hk_physical_device.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_physical_device.c) |
| driver.mesa | admitted on the M5 contract (not declared complete): Vulkan ray query + RT pipeline (kernel compute resources), mesh with kernel render-resources v2, coopmat incl. VK_NV_cooperative_matrix2 | [Mesa hk_physical_device.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_physical_device.c) |

## G17S

Chips: [M5 Pro](Chips.md#m5-pro)

Benchmarks: [Geekbench 6.7.1 Vulkan, M5 Pro MacBook Pro 14 (k114s)](https://browser.geekbench.com/v6/compute/7003602)

| Field | Value | Source |
|---|---|---|
| isa | AGX3C | [Mesa agx_chip.h](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/lib/agx_chip.h) |
| path | hal300 | [Mesa agx_chip.h](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/lib/agx_chip.h) |
| uapi | asahi DRM: G17 M5 backend for T6050 (SKSM-only submission, HAL 300 interface) | [kernel agx_chip.h (submission model)](https://github.com/aurora-silicon/linux/blob/main/drivers/gpu/drm/asahi/driver.rs; mesa:src/asahi/lib/agx_chip.h (submission model)) |
| firmware | 27.0, 27.2 | [kernel t6050.rs](https://github.com/aurora-silicon/linux/blob/main/drivers/gpu/drm/asahi/hw/t6050.rs) |
| features.ray tracing | yes | [Mesa hk_physical_device.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_physical_device.c) |
| features.mesh shading | yes | [Mesa hk_physical_device.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_physical_device.c) |
| features.cooperative matrix | yes | [Mesa hk_physical_device.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_physical_device.c) |
| driver.mesa | admitted on the M5 contract: Vulkan ray query + RT pipeline (kernel compute resources), mesh with kernel render-resources v2, coopmat incl. VK_NV_cooperative_matrix2 | [Mesa hk_physical_device.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_physical_device.c) |
| driver.borealis | running on M5 Pro (27.2 stub): gpubench-vk + gpubench-rt-vk 24/24 bit-exact, 0 faults; distro Mesa: mesh draw CTS 1/1, shader-based ray query, native traversal awaiting the distro pin | [measured](https://github.com/aurora-silicon/hardware-validation/blob/main/evidence/k114s/20261205-mac-k114s-signed-mesa-cts.log) |

## G17C

Chips: [M5 Max](Chips.md#m5-max)

Its layered image stores take a layer operand, unlike the other M5 parts.

Benchmarks: [Geekbench 6.7.1 Vulkan, M5 Max Mac Studio (j775c)](https://browser.geekbench.com/v6/compute/7003351) · [Geekbench 6.7.1 OpenCL, M5 Max Mac Studio (j775c)](https://browser.geekbench.com/v6/compute/7003350)

| Field | Value | Source |
|---|---|---|
| isa | AGX3C | [Mesa agx_chip.h](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/lib/agx_chip.h) |
| path | hal300 | [Mesa agx_chip.h](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/lib/agx_chip.h) |
| uapi | asahi DRM: G17 M5 backend for T6050 (SKSM-only submission, HAL 300 interface) | [kernel agx_chip.h (submission model)](https://github.com/aurora-silicon/linux/blob/main/drivers/gpu/drm/asahi/driver.rs; mesa:src/asahi/lib/agx_chip.h (submission model)) |
| firmware | 27.0, 27.2, 27.3 | [kernel t6050.rs](https://github.com/aurora-silicon/linux/blob/main/drivers/gpu/drm/asahi/hw/t6050.rs) |
| features.ray tracing | yes | [Mesa hk_physical_device.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_physical_device.c) |
| features.mesh shading | yes | [Mesa hk_physical_device.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_physical_device.c) |
| features.cooperative matrix | yes | [Mesa hk_physical_device.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_physical_device.c) |
| driver.mesa | admitted on the M5 contract: Vulkan ray query + RT pipeline (kernel compute resources), mesh with kernel render-resources v2, coopmat incl. VK_NV_cooperative_matrix2 | [Mesa hk_physical_device.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_physical_device.c) |
| driver.borealis | running on M5 Max Mac Studio: Vulkan smoke + sync, ray query exact CRC across 6/6 boots, Geekbench 6 Vulkan + OpenCL 8/8, 0 faults | [measured](https://github.com/aurora-silicon/linux/pull/4366) |

## G17D

Chips: [M5 Ultra](Chips.md#m5-ultra)

M5 Ultra: T6050 with two dies and eight clusters.

| Field | Value | Source |
|---|---|---|
| isa | AGX3C | [Mesa agx_chip.h](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/lib/agx_chip.h) |
| path | hal300 | [Mesa agx_chip.h](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/lib/agx_chip.h) |
| uapi | asahi DRM: G17 M5 backend for T6050 with two dies (eight clusters) | [kernel t6050.rs](https://github.com/aurora-silicon/linux/blob/main/drivers/gpu/drm/asahi/hw/t6050.rs) |
| firmware | 27.0 | [kernel t6050.rs](https://github.com/aurora-silicon/linux/blob/main/drivers/gpu/drm/asahi/hw/t6050.rs) |
| features.ray tracing | yes | [Mesa hk_physical_device.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_physical_device.c) |
| features.mesh shading | yes | [Mesa hk_physical_device.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_physical_device.c) |
| features.cooperative matrix | yes | [Mesa hk_physical_device.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_physical_device.c) |
| driver.mesa | admitted on the M5 contract; GL runs through zink over Borealis (the Gallium driver refuses this chip) | [Mesa agx_chip.h](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/lib/agx_chip.h) |

## G18G

Chips: [M6](Chips.md#m6)

M6 base part (T8152). Third AGX3 encoding (agx3d, shared with G18M and G19P); HAL 300 record format, Gen10 descriptors, Gen5 samplers, SKSM-only submission. features here are what Mesa exposes, not the hardware.

| Field | Value | Source |
|---|---|---|
| isa | AGX3D | [Mesa agx_chip.h](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/lib/agx_chip.h) |
| path | hal300 | [Mesa agx_chip.h](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/lib/agx_chip.h) |
| uapi | asahi DRM: experimental G18 backend (synchronous submission); starts only when the boot loader reports the matching firmware images | [kernel Kconfig](https://github.com/aurora-silicon/linux/blob/main/drivers/gpu/drm/asahi/Kconfig) |
| firmware | 27.0, 27.2 | [kernel fwid.rs (26A428 = 27.0, 26B123 = 27.2)](https://github.com/aurora-silicon/linux/blob/main/drivers/gpu/drm/asahi/Kconfig; kernel:drivers/gpu/drm/asahi/fwid.rs (26A428 = 27.0, 26B123 = 27.2)) |
| features.ray tracing | no | [Mesa hk_physical_device.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_physical_device.c) |
| features.mesh shading | no | [Mesa hk_physical_device.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_physical_device.c) |
| features.cooperative matrix | no | [Mesa hk_physical_device.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/vulkan/hk_physical_device.c) |
| driver.mesa | experimental bring-up: M5 command paths with agx3d code; rendering unqualified; no ray tracing, mesh or coopmat exposed | [Mesa agx_device.c](https://github.com/aurora-silicon/mesa/blob/aurora-wip/src/asahi/lib/agx_device.c) |

