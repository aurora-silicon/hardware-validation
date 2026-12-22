Verdict: MERGE at 1344790956e0f51d52e7f063601ccac9c3aa85f2

Checked: `kernel: 864126f1e305` is the merge commit of linux#5339, which is merged. The evidence was taken at that PR's head 376197bc, the head I reviewed. The SEP channels in the log (7 on 32ae00000, 9 on 502e00000) match the J873 `apple,hdcp-channels` pairs in that PR. The feature is defined as "Content Protection reaches Enabled; Type 1 where the sink supports it". The log shows ENABLED with Type 0, a clean return to UNDESIRED, and a Type 1 attempt that stops because the sink does not support Type 1. So `working` meets the definition as written, and the note records the gap. The rendered tables change only the M6 hdcp count (0/3 to 1/3). The row has kernel, aura and evidence. The hv `check` job passes.

Follow-ups:
- A Type 1 row on a direct Type 1-capable sink, already listed under "Not yet".
