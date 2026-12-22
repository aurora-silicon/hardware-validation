Verdict: MERGE at 89bcc977cf0302779c384830c5414a80c709d79d

Checked: the rows have the fields `hv check` requires (each working/partial row has evidence), and `check` is green at head. All three cited linux PRs are merged (#5390 -> 4c32ea6d, #5382 -> b70857f2, #5385 -> b367f2fb). The new j313 `nfc` row matches what #5390 shipped and what its PR row showed (aop_spmi1 response-vector 192, apple-stockholm 1-0c NCI bind, s2idle plus rebind). j873g `display-audio` correctly stays `partial`: audible playback is still unverified. The j873g `smc` note adds the #5382 rail counts.

Follow-ups (nits):
- Both files lost their first line, `# Status for <board>. Edit with tools/hv set; ...`. `write_status()` always writes that line, so these edits did not go through `tools/hv set`. The next `hv set` will put it back, but using `hv set` keeps the diff free of that churn.
- The `kernel:` fields are the PR heads (50e0d10a, dde71d18, b9363b50), not the merge commits. That is fine if the rows ran at those heads, which the PR bodies say they did.
