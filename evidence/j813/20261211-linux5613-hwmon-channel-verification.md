# J813 hardware monitor channels on Linux #5613

The contributor tested J813 M5 in a one-shot boot. They rebuilt the J813 DTB from the reviewed `9029d5fe3e3e0da96f8c8c31634c5ea5e90f66ae` and reported a byte-identical match to the DTB used for the native measurement. The 106,782-byte DTB had SHA-256 `95b2a648f88c6deff0836ecc169ee082be7f372ea95018fca384d400246baa6c`.

The candidate exposed 41 power, 34 voltage and 27 current channels, compared with 4, 2 and 1 on the baseline. All 59 temperature channels remained visible. The contributor reported zero read errors across all 161 channels, zero new hardware monitor warnings, zero failed units, and a clean return to the saved kernel.

[Exact DTB and hardware results](https://github.com/aurora-silicon/linux/pull/5613#issuecomment-7612541541)
