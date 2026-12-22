Verdict: MERGE at b349f9dcd943be43505cc64f4dbd387e9ec281b0

Checked: this closes the gap the old row named ("no inference run"). The log has three conv programs run 20 times each against a CPU fp32 reference, with output surfaces poisoned to `0xff` before every exec, so a stale buffer cannot pass. Each workload produces one output hash, and the errors are within fp16 rounding: 0.00195 at max 8.53 is a quarter of a ULP, and 0.0156 at max 27.8 is one ULP. The dmesg lifecycle shows each program loaded, created, terminated and unloaded in turn, then a clean firmware stop and idle park, with the DART streams at 0 before ANE_SYS goes down. The row keeps its kernel commit and aura version. This matches the evidence level of the other `working` ane rows, such as j704 #34.

Follow-ups:
- The multi-layer MobileNet run, as listed.
