# Linux #5664 T6050 CPU energy model fit measurements

The contributor measured the increase in SMC-reported total system power with one busy core on J714s. The four P-cluster points at 1308, 2292, 3432 and 4284 MHz were 1.44, 2.70, 5.10 and 8.50 W. The four M-cluster points at 1644, 2964, 4284 and 4380 MHz were 1.46, 2.71, 5.50 and 5.80 W. These are the measured system-power increments used to fit the scheduler model. [Contributor report](https://github.com/aurora-silicon/linux/pull/5664)

Native energy-model registration and scheduler checks on candidate `e0df9a34e5f393f1fb28d1557159be14d1eacbb3` remain pending. The measurements cover the J714s machine.
