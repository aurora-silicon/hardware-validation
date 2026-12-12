# J316c power profiles and video encoding

The contributor reported trials on a 16-inch M1 Max MacBook Pro with kernel `70789876`, followed by a combined installation and ordinary reboot on `ae3e6d31`. The reports identify OS firmware 13.5 and the default command line. Aura and system firmware versions are unconfirmed. These are historical measurements. The current pull request revisions still need their own validation.

## Power profiles

[Linux #5375](https://github.com/aurora-silicon/linux/pull/5375) reports that all seven profile transitions passed and the system returned to balanced. In the eight-core test, measured power fell from 41.51 W to 31.43 W and CPU temperature fell by 7.8 °C. The combined boot exposed low power, balanced and performance. Sustained High Power performance was outside this test.

## Video encoding

[Linux #5376](https://github.com/aurora-silicon/linux/pull/5376) reports the following AVE1 rates in frames per second.

| 4K HEVC input | Baseline | Trial | Combined install |
| --- | ---: | ---: | ---: |
| NV12 | 12.4 | 23.3 | 25.7 |
| Main 10 P010 | 11.1 | 19.1 | 19.3 |

The separate decode check passed. On the combined boot, the encoder and scaler used the shared performance domains. The report lists no failed units or kernel errors and one pre-existing userspace denial. These results cover J316c alone. Existing feature ratings are unchanged.
