# J773g cool GPU ramp on Linux #5529

The [M4 Mac mini comparison](https://github.com/aurora-silicon/linux/pull/5529#issuecomment-7607220395) tested one boot of main `92b90b18` and one with the Linux #5529 changes from `ac7f882a` applied to that base. Each used the same lean configuration and production command line. The tester ran 40 iterations after a cool start, waited 30 seconds, suspended to idle and ran 20 more after wake.

| Measure | Base | With #5529 |
| --- | ---: | ---: |
| Starting die temperature | 54.9 °C | 55.0 °C |
| Time to effective S10 | 2,562 ms | 3,066 ms |
| Time to requested S10 | 274 ms | 272 ms |
| Median time per submission | 550.7 µs | 550.7 µs |
| Time to effective S10 after wake | 273 ms | 277 ms |

The timing check failed. The first effective S10 took 504 ms longer, exceeding the kit's 500 ms tolerance by 4 ms. One pair cannot establish whether this difference repeats. The median submission time was identical. Both boots reached S2 after idle and resumed successfully.

The tester traced the other two failure counts on each kernel to a startup message about allocating crash storage and eight thermal messages reporting zero error. Neither log showed an actual GPU fault or thermal error.
