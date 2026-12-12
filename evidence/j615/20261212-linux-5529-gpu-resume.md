# J615 GPU workloads and deep sleep on Linux #5529

The [M3 MacBook Air trial](https://github.com/aurora-silicon/linux/pull/5529#issuecomment-7641990445) on J615 (T8122) ran kernel `7.3.0+` from [build 48899353222](https://github.com/aurora-silicon/cloud-build/actions/runs/48899353222) at `ac7f882a1c0130830dff44ccd829f6c59a2f1b08`. The staged kernel and saved device tree matched the kit. The helper could not confirm the Stage 2 trial property. The kernel release, boot image and workload log agree on trial boot `d9cf4d5d-802b-4507-a0f3-627ef8b1ad42`.

| Item | SHA-256 |
| --- | --- |
| Kernel | `659cbf9c901d0fc46b68c12274291e1f8e394d87c31a8b312333fe233dc869dc` |
| t8122-j615.dtb | `4c0de3e7c99e6393d7335876bfa32536d41ebfb979cd3e6165fdf66e94556d5f` |

Vulkan identified the GPU as G15G C0. The cooling device was `aurora-g16g`, which the [shared driver registers](https://github.com/aurora-silicon/linux/blob/ac7f882a1c0130830dff44ccd829f6c59a2f1b08/drivers/gpu/drm/asahi/g16/glue.c#L467). [T8122 selects this driver on the 27.2 handoff](https://github.com/aurora-silicon/linux/blob/ac7f882a1c0130830dff44ccd829f6c59a2f1b08/drivers/gpu/drm/asahi/g16/mod.rs#L18-L23).

The initial workload checks began at 245.08 seconds of uptime with cooling at 0/7. Three ramp checks passed. All 64 Vulkan records, 48 OpenGL records and 10 short client records reported success. The tester observed zero kernel GPU errors and zero failed services with SELinux enforcing. The graphics power reading returned to its initial idle value after all eight loops. The post-idle burst succeeded with cooling still at 0/7. The RTC1 test recorded deep sleep entry, wake and a successful post-wake Vulkan workload.

These results cover stability and resume. The test did not measure the time from boot to the highest effective GPU performance state.

The restore log shows the saved `7.3.0-923daa93ee74` kernel and original Stage 2 digest, an empty next entry, no remaining trial marker, SELinux enforcing and zero failed services. The tester removed the temporary boot entry, image and modules.
