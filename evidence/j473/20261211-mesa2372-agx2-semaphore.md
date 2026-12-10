# Mesa #2372 AGX2 semaphore ordering on J473

On J473 (M2 Mac mini, G14G, firmware 27.2), GX-ROWS compared Mesa `c484706bb7d9e6c631a3c3b564de0cfd25ad37aa` with base `5c2cb66c71cd`.

The baseline failed two of the 12 original Mesa #2370 cases on each of ten runs. The candidate passed all 120 executions. Two runs of the 2,336-case vertex-read set had seven and six failures on base and zero on the candidate. There were no GPU timeouts. The exact J316s comparison separately passed the same original #2370 group. Performance has yet to be measured.

[Exact-head J473 comparison](https://github.com/aurora-silicon/mesa/pull/2372#issuecomment-7600248206) · [Exact-head J316s comparison](../j316s/20261211-mesa2372-agx2-semaphore.md)
