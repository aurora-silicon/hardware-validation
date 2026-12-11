# J615 Linux #5590 idle render comparison

The J615 M3 Air owner compared Linux `3ffc9360596be2ea310c8302126037aae075737d` against the default behavior in one boot with Borealis. Rendered pixels matched. There were no GPU faults or quarantined slots.

After the idle-render sequence, retained GPU memory above the starting level fell from 532–535 MiB to 198–204 MiB in the first run and from 114–116 MiB to 20–22 MiB in the second. The first two-frame wake measured 4.4–4.7 ms against 4.5–4.7 ms. The first 25 renders on the second run took 19–24 ms against 19–21 ms. When the larger buffer returned during sustained rendering, renders 76–100 took 16–22 ms against 15 ms.

The owner subsequently reported two successful J615 deep-sleep cycles at this head. Four parallel CTS processes still produced `ENOMEM`: two failed submits on the default kernel and one and three in the two reported candidate runs. The concurrent workload remains open in [Linux #5188](https://github.com/aurora-silicon/linux/issues/5188). J713 at the revised head has a separate [timing receipt](../j713/20261211-linux5590-idle-render-comparison.md).

[Exact-head J615 measurements](https://github.com/aurora-silicon/linux/pull/5590) · [Owner follow-up](https://github.com/aurora-silicon/linux/pull/5590#issuecomment-7610051599)
