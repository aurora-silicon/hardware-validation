# J813 AVD frame readback with coherent DMA

The author reports a standalone J813 M5 boot at Linux `2946d03831de0701da5f68aed8e5323cbe41f6cd`, with the T8142 AVD `dma-coherent` property present. Eight H.264, HEVC Main, VP9 and AV1 clips at 1080p30 and 4K60 matched the software NV12 reference for 900/900 frames under four 32 MiB cache-dirtying processes and 900/900 frames at idle. The author reported zero AVD or DART faults.

In repeated 256 KiB V4L2 CAPTURE MMAP reads, memcpy throughput increased from 34,123.4 to 61,444.8 MB/s and CRC32 throughput from 3,951.7 to 7,471.7 MB/s. The quiet 4K60 decode reported lower CPU usage on HEVC (44.9% to 39.7%), VP9 (42.6% to 34.2%) and AV1 (42.0% to 34.0%). The reported native scope is J813 and NV12. J704, J815 and P010 readback remain outside this run.

[Linux #5573 author report](https://github.com/aurora-silicon/linux/pull/5573)
