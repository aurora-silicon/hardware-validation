# J274 Mesa #2449 ray-query NaN checks

The author reports testing Mesa `16f7470d4801d1e51a6726ead6c54f5d506c05c1` on J274 (T8103, G13G) with kernel `7.3.0-j274-sleep+`. The Asahi Meson suite passed 291 executed tests with one skip. The ray-query CTS slices passed 72/216 inactive cases, 52/52 miscellaneous cases, 30/45 compute empty-acceleration-structure cases and 100/100 compute AABB cases. The author reported zero failures, regressions and GPU faults.

This J274 result exercises software traversal. The M5 packet path was covered by the optimizer unit test, and the author lists native M5 empty-structure execution as pending. [Author results](https://github.com/aurora-silicon/mesa/pull/2449)
