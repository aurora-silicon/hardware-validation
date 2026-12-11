# Three-family display controls for Linux #5044

The lab used composite kernel `67f44104a84f`, which contained the same three display driver and KUnit file blobs as PR revision `13e15565b37c`. The one-shot boots used matching DTBs. J616s bound three of three display processors and passed three of three rendering checks. J700 bound two of two and passed three of three rendering checks. J413 passed its boot check. All three completed their s2idle controls with no reported warnings or oopses.

These machines used DCP firmware other than 14.7. The replacement `163396f4f9edad789b50421d0ccf9194a36e3790` changes only the host test file relative to the measured PR revision. The author is preparing the J516c 14.7 hardware row.

[Three-family trial report](https://github.com/aurora-silicon/linux/pull/5044#issuecomment-7537688755) · [Replacement scope](https://github.com/aurora-silicon/linux/pull/5044#issuecomment-7613300482)
