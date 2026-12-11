# Mesa #2444 packed 4:2:2 YCbCr on J274

The contributor tested exact Mesa candidate `e2da8f7b54f11250771f8951e9771ccd876bdc46` on J274 (T8103, G13G) with kernel `7.3.0-j274-sleep+`. Across 68,160 YCbCr CTS cases against Mesa `1e621ac16736`, passes rose from 39,564 to 40,332. The 768 additional passes comprised 696 conversion cases, 64 copy cases and eight single-plane copy cases. There were no regressions or GPU faults. [Contributor hardware report](https://github.com/aurora-silicon/mesa/pull/2444)

The contributor reported 289 native Asahi passes with one skip, 226 of 226 format-property passes and 1,186 of 1,186 image format-property passes.
