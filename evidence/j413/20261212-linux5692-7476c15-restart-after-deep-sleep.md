# J413 internal DCP across deep sleep on Linux #5692

The J413 M2 Air booted the Linux #5692 test kernel at `7476c15f93eb939ca650c3bd7c7b6a87938a6b5b` for a one-shot trial. The internal DCP firmware stayed running through three deep sleeps, with eDP connected and enabled and no false detection of stopped firmware. The next kernel started after 17.5 seconds from the last journal line, with zero AFK timeouts. [Author's exact-head trial report](https://github.com/aurora-silicon/linux/pull/5692#issuecomment-7630354223)

The operator removed the test kernel and verified the saved kernel was restored with SELinux enforcing and zero failed units. Linux merged the tested revision as the second parent of `d363739b4d56e32333d4d1d69cc58157c6c082e6`. [Linux merge](https://github.com/aurora-silicon/linux/commit/d363739b4d56e32333d4d1d69cc58157c6c082e6)
