# J714s initial Mesa #2391 ray-query comparison

The contributor ran one GTA V Enhanced comparison per arm on J714s (M5 Pro) at 2560 × 1440 Very High with ray tracing and direct scanout. The initial candidate used the register-budget change from Mesa #2391 on Borealis base `54e6c4569d8`.

The reported average was 78.127 FPS on the base and 79.263 FPS on the candidate, with zero GPU faults or clock-clamp events and a clean frame comparison. These are the initial single-arm measurements. The paired repeat runs at PR head `8a54480c21637b0b4c024422088fac12c2ff54af` against the new branch base were still under way in the report.

[J714s initial comparison](https://github.com/aurora-silicon/mesa/pull/2391)

## Exact-head repeat

The contributor repeated the comparison on J714s at exact Mesa `8a54480c21637b0b4c024422088fac12c2ff54af` against `f878edbbdb37`, with five runs per arm on the same boot. GTA V ran on screen at 2560×1440, Very High with ray tracing and direct scanout.

The baseline averaged 78.851 FPS and the candidate averaged 78.846 FPS. The reported difference was −0.01% with a ±0.27% standard error. All arms were free of GPU faults and clamping. The repeat supersedes the initial one-pair timing as the performance result. The contributor closed the PR after the repeat showed no measurable gain.

[J714s exact-head repeat](https://github.com/aurora-silicon/mesa/pull/2391#issuecomment-7605824214)
