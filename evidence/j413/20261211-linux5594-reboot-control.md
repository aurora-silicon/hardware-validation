# J413 Linux #5594 reboot control

J413 booted exact Linux `445142ae3f6a61468b6e4ea0a32ecf9639d1798a` twice with Wi-Fi connected and zero failed units. Both outgoing trial journal gaps were 18 seconds. The installed Edge `876e1144deec` gap was 13 seconds. The owner restored the saved kernel and removed the trial kernel.

J413 does not reach the changed code. The cause of the timing difference remains open.

[J413 and K114s reboot reports](https://github.com/aurora-silicon/linux/pull/5594)
