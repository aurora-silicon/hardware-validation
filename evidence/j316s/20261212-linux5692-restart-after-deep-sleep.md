# J316s restart after deep sleep with Linux #5692

The lab booted Linux `e227a10d3a050c5e79d500c7aa22196239016f6f` with kernel release `7.3.0-aurora-rh5639` as a one-shot on J316s (T6000, firmware 13.5). Measured from the last journal line to the next kernel, the saved Edge kernel `8b06c2bae9f9` took 30.6 seconds from a fresh boot and 43.1 to 43.3 seconds after a deep sleep.

The candidate restarted in 26.0 seconds after one deep sleep and 26.3 seconds after three deep sleeps with a plain reboot. It recorded no AFK shutdown timeouts in those runs. Its separate fresh-boot control took 35.0 seconds and still showed the four pre-existing HDCP endpoint timeouts. The saved kernel was restored. External display recovery after deep sleep remains tracked in [Linux #5638](https://github.com/aurora-silicon/linux/issues/5638). [Lab result](https://github.com/aurora-silicon/linux/pull/5692) · [Timing summary](https://github.com/aurora-silicon/linux/issues/5639#issuecomment-7628701138)
