# J316s internal PCIe links across suspend

On December 12, 2026 the M1 Pro kept L1.1 and L1.2 enabled on the Wi-Fi and SD links across a 21-second RTC suspend-to-idle cycle. The kernel reported one successful suspend and no failure. Both live root nodes had `supports-clkreq` before and after wake.

| Observation | Saved control after wake | Trial before sleep | Same trial after wake |
|---|---|---|---|
| Linux | `8b06c2bae9f9` | `487fee35a842` | `487fee35a842` |
| Aura Stage 2 | `dev-b93a92cf49ae` | `dev-4b565ff8bf5d` | `dev-4b565ff8bf5d` |
| U-Boot | `5c0d5fe1a222` | `5c0d5fe1a222` | `5c0d5fe1a222` |
| Root ports advertising CLKREQ | 0/2 | 2/2 | 2/2 |
| Active ASPM policy | powersupersave | powersupersave | powersupersave |
| PCI-PM and ASPM L1.1 and L1.2 enabled | 4/4 devices | 4/4 devices | 4/4 devices |
| Wi-Fi gateway replies | 3/3 | 3/3 | 3/3 |
| SD host | Bound, no card | Bound, no card | Bound, no card |

The four devices are the two root ports, BCM4387 Wi-Fi and GL9755 SD controller. On each device, `lspci -vv` showed L1 enabled in Link Control and all four enable bits set in L1SubCtl1. Both links ran at 5 GT/s ×1. The Bluetooth function remained bound. It did not report a separate L1SubCtl1 register. The Wi-Fi probes used the default gateway on the wireless interface and bound each ping to that interface.

The [trial kernel](https://github.com/aurora-silicon/linux/commit/487fee35a84261beac9d04ae4e27f3a6884794d8) contains [#5681](https://github.com/aurora-silicon/linux/pull/5681) with the same T6000 device tree source. The [ASPM policy](https://github.com/aurora-silicon/linux/blob/487fee35a842/drivers/pci/pcie/aspm.c#L383-L398) already requested all supported states on the saved control. The trial also changed Stage 2. This comparison verifies link settings and Wi-Fi connectivity across wake. It cannot isolate a power difference or measure time spent in L1.2. No SD block device appeared, so card I/O remains untested. The [J314s power measurement](../j314s/20261212-linux5681-pcie-clkreq.md) is a separate experiment.

The trial returned to the saved kernel and Stage 2. The saved boot entry matched the running kernel, the next entry was empty, boot success was set and no trial marker remained. SELinux was enforcing with zero failed services. Four [AVE startup timeouts](https://github.com/aurora-silicon/linux/issues/5828) occurred during earlier HEVC checks on the saved boot. The trial did not repeat those checks.

## What changed at PCIe enumeration

The retained journals show why identical control bits later in the boot do not tell the whole story. On three saved boots of `8b06c2bae9f9` both endpoints logged only L1 under `ASPM: default states`. On `487fee35a842` each logged L1 plus ASPM and PCI-PM L1.1 and L1.2. These are the [additional states requested by the kernel](https://github.com/aurora-silicon/linux/blob/487fee35a842/drivers/pci/pcie/aspm.c#L1049-L1065) at enumeration. The saved installation had the [power defaults service](https://github.com/aurora-silicon/fedora-aurora/blob/main/packages/aurora-platform/aurora-power-defaults.service) active. No policy change was made for this comparison.

## Neural Engine runtime power on the restored boot

On `8b06c2bae9f9` with Aura `dev-b93a92cf49ae` and U-Boot `5c0d5fe1a222`, the ANE driver used automatic runtime power management with a 1,500 ms autosuspend delay. A single read-only open of the accelerator device exercised [the driver's resume path](https://github.com/aurora-silicon/linux/blob/8b06c2bae9f9/drivers/accel/ane/ane_drv.c#L988-L1004).

| Sample | Runtime state | Power domains | Wedged |
|---|---|---|---|
| Before open | Suspended | 8 off | 0 |
| Immediately after open | Active | 8 on | 0 |
| Four seconds after close | Suspended | 8 off | 0 |

The kernel's power domain summary showed `ane_sys`, `ane_sys_cpu`, `ane_base` and `ane_set0` through `ane_set4` moving together. These are kernel-reported states on J316s. No inference job ran and no energy measurement was made.
