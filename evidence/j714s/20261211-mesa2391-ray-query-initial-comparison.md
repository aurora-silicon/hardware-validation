# J714s initial Mesa #2391 ray-query comparison

The contributor ran one GTA V Enhanced comparison per arm on J714s (M5 Pro) at 2560 × 1440 Very High with ray tracing and direct scanout. The initial candidate used the register-budget change from Mesa #2391 on Borealis base `54e6c4569d8`.

The reported average was 78.127 FPS on the base and 79.263 FPS on the candidate, with zero GPU faults or clock-clamp events and a clean frame comparison. These are the initial single-arm measurements. The paired repeat runs at PR head `8a54480c21637b0b4c024422088fac12c2ff54af` against the new branch base were still under way in the report.

[J714s initial comparison](https://github.com/aurora-silicon/mesa/pull/2391)
