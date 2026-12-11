# Linux #5295 capture admission on J813

The contributor booted Linux head
`d68c25c223654474607da2fb228b70390f9204d0` through a guarded one-shot
with the matching board DTB on J813, a base M5 MacBook Air with H17G
display hardware and firmware 27.2. In strict mode, the main microphone,
camera and simultaneous microphone-plus-camera captures each opened only
after firmware reported the indicator-bearing swap as displayed. The
contributor reported zero uncovered captures, refusals and revocations.
Both active capture states cleared on close.

The remote trace covers kernel admission and display completion ordering.
In-person confirmation of the visible indicator and coverage of the
pre-27 H17G completion path remain open.

[Exact contributor receipt](https://github.com/aurora-silicon/linux/pull/5295#issuecomment-7614230420) ·
[Maintainer disposition](https://github.com/aurora-silicon/linux/pull/5295#issuecomment-7614255173)
