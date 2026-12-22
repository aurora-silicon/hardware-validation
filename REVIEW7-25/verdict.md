Verdict: MERGE at 5a46db3ed122466aa5d6d3376f6a219a36cb319f

Checked:
- `tools/hv check` reports ok at this head. The PR commits only `status/` and `evidence/`, no generated pages.
- Every row whose evidence is the new board-rows log has a matching `RESULT <feature> <state>` line: 15 j873g rows and 17 j813 rows, states equal. The j813 diff is additions only, and the 9 rows already on main are unchanged.
- The linked receipts linux#5211, #5219, #5089, #5218 and aurora-installer#193 are merged.
- Redaction: I found no MAC/BT addresses, IPs, SSIDs, serials or home paths in either log.

Follow-ups:
- j873g `s2idle: working` cites linux#5276, which is still open and is the T8152 scaler PR, not an s2idle change. The receipt is one `rtcwake -m freeze -s 3` on its test merge 38c07fa7c742 (with the deduplicated pmgr DT). The row records that kernel, which CONTRIBUTING allows, but the body's "Merged ... PR receipts" doesn't apply to #5276. A short s2idle loop on a main kernel would make the row stand on its own.
