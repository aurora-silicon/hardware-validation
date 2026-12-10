# Mesa #2370 on J473 and J713

On J473 (M2, G14G B0), installed Mesa `git-07d1abe6e6` and Linux `7.3.0-a83e69cc592b` failed 2/12, 2/12 and 1/12 CTS cases across three runs of a mixed list. It combined blit and fragment writes followed by vertex reads with either binary semaphores or fences, across three formats. The operator retained the aggregate counts. Which individual cases fail on J473 remains open.

The J316s report identifies four repeatable binary-semaphore failures, including a named fragment-write and vertex-read case that failed 6/6 isolated repeats. The same-case control on J713 (M4, G16G) passed as reported in the issue. Separate J713 version and per-case records were unavailable in the report.

[Named J316s failures and J713 control](https://github.com/aurora-silicon/mesa/issues/2370) · [J473 mixed-list results](https://github.com/aurora-silicon/mesa/issues/2370#issuecomment-7598322828)
