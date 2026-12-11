# J516s Linux #5579 render quarantine release

J516s ran `7.3.0-s3stack18` with Linux #5579 at `b5d7640d91c17a3656f6e628c906c706cb43aca9` and #5581 on main `8b06c2bae9f9`. GPU smoke passed with zero GPU faults. HDMI stayed lit across three s2idle and three deep-sleep cycles.

After the sleep cycles, all five recovery rounds rendered correctly. The five aborts completed and released all five render-pass slots and five parameter-buffer allocator slots. No slots remained held at the end.

[Stacked J516s hardware report](https://github.com/aurora-silicon/linux/pull/5579#issuecomment-7606836770)
