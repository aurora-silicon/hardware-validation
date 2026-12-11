# J713 Linux #5495 AV1 decode control

J713 one-shot booted stacked kernel `7.3.0-gxb1211e` at `a91d79fe2d81`, which included exact Linux #5495 `ae9db74a6b35dcf7fc914a9e423a239ba4334c47`. All 20 AV1 decodes matched reference frame checksums. The owner checked seven single-clip runs, three rounds of four simultaneous clips and one decode after three s2idle cycles. There were zero kernel oops or warnings.

The run covered decode and resume regression checks. A longer run to check the original intermittent corruption is still due.

[Exact-head J713 decode report](https://github.com/aurora-silicon/linux/pull/5495#issuecomment-7608986196)
