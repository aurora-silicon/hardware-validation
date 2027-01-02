# J614s cpuidle, 2027-01-01

MacBook Pro 14-inch M4 Pro (`apple,j614s`, `apple,t6040`, 12 CPU /
16 GPU `m4-pro-12c16g`), Arch Linux ARM with Omarchy Mac, OS FW 26.6.2,
kernel `7.3.0-24-1-ARCH` (`linux-aurora 7.3.0.aurora24-1`, tree
`851f20b4675b`), Aura `1.0.0b21-gb31fa7f6`.

## Driver and states

`/sys/devices/system/cpu/cpuidle/current_driver` is `apple_idle` and
`current_governor` is `menu`.

```text
cpu0 state0: name=WFI desc=CPU clock-gated latency=1 residency=1
cpu0 state1: name=WFI desc=CPU clock-gated latency=1 residency=1
```

Both entries are WFI on this M4 Pro, as expected from M4 onward: iBoot
locks `CYC_OVRD`, so the M1-M3 CPU PD register write is unavailable and
index 1 runs WFI with the cluster parking hooks instead.

The three cpufreq policies are all driven by `apple-cpufreq`:

```text
policy0: cpus=0,5,6,7    max=4512000 kHz
policy1: cpus=1,2,3,4    max=2592000 kHz
policy8: cpus=8,9,10,11  max=4512000 kHz
```

## Five-second idle sample

All 12 CPUs had state1 usage and residency advance over a 5.07 s window:

| CPU | state1 usage delta | state1 time delta (us) | state1 residency |
|---|---:|---:|---:|
| cpu0 | 1530 | 5,031,522 | 99.2% |
| cpu1 | 6210 | 4,365,676 | 86.1% |
| cpu2 | 2730 | 4,441,961 | 87.6% |
| cpu3 | 4955 | 4,479,014 | 88.3% |
| cpu4 | 3549 | 4,458,678 | 87.9% |
| cpu5 | 2391 | 4,611,561 | 91.0% |
| cpu6 | 138 | 4,948,985 | 97.6% |
| cpu7 | 3320 | 5,043,181 | 99.5% |
| cpu8 | 1942 | 4,890,361 | 96.5% |
| cpu9 | 353 | 4,793,059 | 94.5% |
| cpu10 | 157 | 4,880,044 | 96.3% |
| cpu11 | 557 | 4,658,491 | 91.9% |

## Cluster parking

`/sys/kernel/debug/apple-cpufreq/park` shows parking enabled with zero
failures on all three clusters, and every cluster's park and restore
counters advanced during the same idle window:

```text
cpus 0,5-7   parks 2321977 -> 2322544  restores 2254193 -> 2254718  failed 0 enabled 1
cpus 1-4     parks   62952 ->   62976  restores   62453 ->   62477  failed 0 enabled 1
cpus 8-11    parks 2482197 -> 2482766  restores 2316019 -> 2316540  failed 0 enabled 1
```

The kernel log has no cpuidle or cluster-parking failure lines
(`cluster did not park` is absent). This satisfies the cpuidle row on
M4+: WFI is the intended state pair and cluster parking is active.
