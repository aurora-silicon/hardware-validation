# J514s Touch ID enrollment before Linux #5679

The Linux #5679 description reports the same Touch ID enrollment failure on a J514s with Debian Aurora kernels `7.3.0-9-aurora` and `7.3.0-10-aurora` and stub 27.2. The sensor came online and detected finger contact. The first capture frame timed out during the SPI transfer, and enrollment returned driver status 1.

The reporter reproduced the symptom on both listed packages. The report gives package versions for this baseline. The proposed DT change at `28dcab32468eac806fb73d56ca1cd27c76691536` awaits native J514s and J516s enrollment and verification. [Author report and test scope](https://github.com/aurora-silicon/linux/pull/5679)
