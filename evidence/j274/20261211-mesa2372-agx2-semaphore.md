# Mesa #2372 AGX2 semaphore ordering on J274

The contributor tested Mesa `c484706bb7d9e6c631a3c3b564de0cfd25ad37aa` on J274 (M1 Mac mini, G13G B1), with kernel `7.3.0-j274-sleep+`, firmware 27.2 and fragment barriers enabled.

The named fragment-write/vertex-read binary semaphore reproduction improved from 0/30 on baseline to 30/30 on the candidate across three formats. The wider vertex-image selectors passed 92/92 versus 90/92 with the legacy synchronization API and 184/184 versus 182/184 with synchronization2. The corresponding blit reproduction passed 30/30 and the vertex-buffer controls passed 43/43 and 86/86. The report records zero GPU faults.

The original failing J316s row and mixed-list J473 row still need direct retests with this change. [Exact-head lab results](https://github.com/aurora-silicon/mesa/pull/2372) · [Original problem](https://github.com/aurora-silicon/mesa/issues/2370)
