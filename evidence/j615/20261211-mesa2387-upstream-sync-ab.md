# J615 upstream Mesa sync comparison

The contributor reports testing J615 (M3 MacBook Air, G15) with the Mesa upstream-sync candidate `4d93cdd5db3b8dcf96d69294cf9f5656674e75d3` against Aurora Mesa base `30fd7bf889b5`.

Both arms recorded 7,824 GL passes and zero GL failures. The first Vulkan arms returned 16,574 base passes and 16,572 candidate passes, with submit out-of-memory errors observed on both. The candidate's two initial timeline semaphore device losses passed in three reruns. Those reruns reproduced the same four cube-array shadow failures on both arms and recorded two or three out-of-memory errors.

[J615 hardware report](https://github.com/aurora-silicon/mesa/pull/2387#issuecomment-7602220049) · [Comparison details](https://github.com/aurora-silicon/mesa/pull/2387)
