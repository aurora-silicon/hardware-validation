# Linux #5546 vertex-loop validation on J313

J313 (MacBook Air M1, G13G B1) ran Linux #5546 at `a04e8dcea71f47074d064f76d390d918d140831a` with firmware 27.2. The author reported 768/768 passing `dEQP-VK.spirv_assembly.type.vec4.*.bit_field_insert*` cases under `AGX_MESA_DEBUG=spill`, with zero GPU timeouts, recoveries or faults. On stock `7.3.0-7-aurora`, all five selected vertex and tessellation cases timed out. The stock run covered only the selected cases. [Author's exact-revision validation](https://github.com/aurora-silicon/linux/pull/5546)

| Vertex loop probe | Stock | Linux #5546 |
| --- | --- | --- |
| Non-spilling | Timed out at 36.31 ms | Passed 500,000 iterations in 57.09 ms |
| Spilling | Timed out at 5,120 iterations | Passed 50,000 iterations in 52.05 ms |

The exact-source ABI unit suite passed 68/68. The hardware results cover J313. The report leaves G14G and G14X hardware retests open. [Exact-revision review](https://github.com/aurora-silicon/linux/pull/5546#pullrequestreview-6285981873)
