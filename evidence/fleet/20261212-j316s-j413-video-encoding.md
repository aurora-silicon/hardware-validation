# M1 Pro and M2 Air video encoding

These historical hardware reports support the [J316s and J413 website entries](https://github.com/aurora-silicon/aurora-silicon.github.io/pull/89). They cover different driver builds and preserve the distinction between client compatibility and image quality.

## H.264 on both families

[Linux #1550](https://github.com/aurora-silicon/linux/pull/1550) reports that GStreamer `v4l2h264enc` and FFmpeg `h264_v4l2m2m` each produced 300/300 frames on both families. Separate High profile tests with B pictures reached 50 fps on M1 Pro and 39.9 fps on M2 at 4K.

## HEVC on J316s

Early Main 10 streams decoded without errors but had poor picture quality. The [corrected J316s run](https://github.com/aurora-silicon/linux/pull/3913#issuecomment-7523001239) at `d184bd133a32890629a43ab17c8513fdfef59b9a` compared the decoded frames with the original input. All eight streams decoded with the expected frame counts and color metadata. The six 10-bit cases at 1080p and 4K measured 49.10–50.17 dB PSNR. The [4K Main control](https://github.com/aurora-silicon/linux/pull/3913) measured 41.15 dB, equal to stock.

## HEVC on J413

The [13.5 firmware comparison](https://github.com/aurora-silicon/linux/pull/2938) reports six M2 Air bitstreams matching stock. The [26B123 regression run](https://github.com/aurora-silicon/linux/pull/3913#issuecomment-7472744292) at `33ad97568fb9` passed all eight J413 streams at 1080p and 4K with zero kernel log errors. [Linux #2904](https://github.com/aurora-silicon/linux/pull/2904) identifies 26B123 as the 27.2 encoder build. The J413 regression run did not measure the J316s picture-quality fix.
