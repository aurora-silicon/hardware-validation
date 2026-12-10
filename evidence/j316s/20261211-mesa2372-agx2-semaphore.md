# Mesa #2372 AGX2 semaphore ordering on J316s

The contributor compared Mesa `c484706bb7d9e6c631a3c3b564de0cfd25ad37aa` with merge base `5c2cb66c71cd` on the same J316s boot (M1 Pro, G13S, stub firmware 13.5), with the shader cache disabled.

Across ten repetitions of the 12 cases from Mesa #2370, the baseline failed four or five cases on every run, and the candidate passed all 120 executions. Across the wider 2,336-case vertex-read set, baseline failed 58–69 per run and candidate failed 12–20 per run. The remaining failures accompanied GPU timeouts and are tracked separately. The report leaves J473 and performance testing open.

[Exact-head J316s comparison](https://github.com/aurora-silicon/mesa/pull/2372#issuecomment-7599692684) · [Remaining timeout issue](https://github.com/aurora-silicon/linux/issues/5559)
