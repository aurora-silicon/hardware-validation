# J716c GPU trials for [Linux #5126](https://github.com/aurora-silicon/linux/pull/5126)

Contributor reports through 12 December 2026. Each link identifies the trial or kit. These earlier results leave [df822600711f](https://github.com/aurora-silicon/linux/pull/5126#issuecomment-7642614507) unverified. Default-install status is unchanged.

| Driver revision | Reported result |
| --- | --- |
| [`90c90bb6663b`](https://github.com/aurora-silicon/linux/pull/5126#issuecomment-7573522046) | Unpatched GPU startup crashed on firmware 27.2. With the additional Linux #5415 patch, smoke had 96 passes and one unsupported case. The warm second Cyberpunk pass triggered GPU recovery and the game aborted. |
