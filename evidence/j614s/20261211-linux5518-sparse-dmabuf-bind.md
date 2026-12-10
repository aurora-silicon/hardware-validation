# J614s sparse DMA-BUF binding benchmark

The contributor reports a same-machine comparison on J614s (M4 Pro, G17P) between base kernel `7.3.0-lab27d2926f-ee4e` and Linux #5518 head `e2b8d904e1ed5fee0d9af133e9787b2e56c34609` on boot `11273d90`. The workload used 32,000 disjoint 64 KiB sparse Vulkan buffer bindings in 800 batches of 40, with imported `udmabuf` DMA-BUFs and an internal GEM control.

For imported DMA-BUFs, total binding time fell from 7,177.9 ms to 50.7 ms, a 141.6× improvement. At 32,000 active VMAs, the reported 40-bind batch fell from 17,599 µs to 65 µs. The internal GEM control's reported totals were 236.8 ms on the base and 75.9 ms on the candidate. The contributor reported zero dmesg warnings or errors and a working desktop session, Wi-Fi and Wayland compositor.

This measures sparse binding latency under the reported workload. [J614s contributor result](https://github.com/aurora-silicon/linux/pull/5518#issuecomment-7600845146)
