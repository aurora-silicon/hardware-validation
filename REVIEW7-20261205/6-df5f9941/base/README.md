# Aurora hardware validation board

Live status of every feature on every Mac, written by the team's agents and people as rows run.

## Quick links

Series: [M1](Series/M1.md) · [M2](Series/M2.md) · [M3](Series/M3.md) · [M4](Series/M4.md) · [M5](Series/M5.md) · [M6](Series/M6.md) · [A18 Pro](Series/A18-Pro.md) · [DTK](Series/DTK.md)

Platform: [MacBook Air](Platform/MacBook-Air.md) · [MacBook Pro](Platform/MacBook-Pro.md) · [MacBook Neo](Platform/MacBook-Neo.md) · [iMac](Platform/iMac.md) · [Mac mini](Platform/Mac-mini.md) · [Mac Studio](Platform/Mac-Studio.md) · [Mac Pro](Platform/Mac-Pro.md) · [Other](Platform/Other.md)

Hardware: [Chips](Chips.md) · [GPUs](GPUs.md) · [Boards](Boards/README.md) (every Mac: chip, GPU, display, ports, validation)

[All features](Features.md) · [How to update](CONTRIBUTING.md)

## Series tracker

| Series | Macs | Progress | ✅ | ⚠️ | ❌ | ⬜ | ➖ |
|---|---|---|---|---|---|---|---|
| [M1](Series/M1.md) | 11 | `█░░░░░░░░░` 6% | 33 | 5 | 1 | 501 | 1 |
| [M2](Series/M2.md) | 12 | `█░░░░░░░░░` 11% | 65 | 8 | 1 | 540 | 4 |
| [M3](Series/M3.md) | 12 | `██░░░░░░░░` 18% | 125 | 53 | 19 | 482 | 2 |
| [M4](Series/M4.md) | 12 | `█░░░░░░░░░` 13% | 86 | 12 | 7 | 572 | 2 |
| [M5](Series/M5.md) | 14 | `█░░░░░░░░░` 8% | 70 | 20 | 3 | 800 | 2 |
| [M6](Series/M6.md) | 3 | `░░░░░░░░░░` 0% | 0 | 0 | 0 | 174 | 0 |
| [A18 Pro](Series/A18-Pro.md) | 1 | `██████░░░░` 61% | 28 | 6 | 0 | 12 | 1 |
| [DTK](Series/DTK.md) | 1 | `░░░░░░░░░░` 0% | 0 | 0 | 0 | 0 | 0 |
| **All** | 66 | `█░░░░░░░░░` 11% | 407 | 104 | 31 | 3081 | 12 |

## Platform tracker

| Platform | Macs | Progress | ✅ | ⚠️ | ❌ | ⬜ | ➖ |
|---|---|---|---|---|---|---|---|
| [MacBook Air](Platform/MacBook-Air.md) | 9 | `███░░░░░░░` 29% | 140 | 33 | 5 | 299 | 4 |
| [MacBook Pro](Platform/MacBook-Pro.md) | 32 | `█░░░░░░░░░` 9% | 170 | 63 | 24 | 1726 | 3 |
| [MacBook Neo](Platform/MacBook-Neo.md) | 1 | `██████░░░░` 61% | 28 | 6 | 0 | 12 | 1 |
| [iMac](Platform/iMac.md) | 7 | `░░░░░░░░░░` 0% | 0 | 0 | 0 | 343 | 0 |
| [Mac mini](Platform/Mac-mini.md) | 7 | `█░░░░░░░░░` 11% | 36 | 2 | 2 | 292 | 3 |
| [Mac Studio](Platform/Mac-Studio.md) | 8 | `█░░░░░░░░░` 8% | 33 | 0 | 0 | 361 | 1 |
| [Mac Pro](Platform/Mac-Pro.md) | 1 | `░░░░░░░░░░` 0% | 0 | 0 | 0 | 48 | 0 |
| [Other](Platform/Other.md) | 1 | `░░░░░░░░░░` 0% | 0 | 0 | 0 | 0 | 0 |

Progress = working cells / applicable cells. ✅ working · ⚠️ partial · ❌ not working (links to its issue) · ⬜ untested · ➖ not applicable (this Mac lacks the hardware). Click a mark for the receipt.

Update with `tools/hv set <board> <feature> <state> --evidence URL` (see [CONTRIBUTING.md](CONTRIBUTING.md)). Every change is a commit, so `git log -p status/<board>.yml` shows the history.
