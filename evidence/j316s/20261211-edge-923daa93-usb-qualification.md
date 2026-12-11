# J316s USB qualification for Edge 923daa93

The guarded M1 Pro trial used Linux
`923daa93ee74af792183b8fa6f88ce9ba95c8a50` with matching Stage 2 and DTB.
The saved baseline showed two USB roots before and after wake. The trial
reported zero roots before and after wake, and still zero at 325 seconds
of uptime. Display-controller binding, offscreen GPU and Mesa smoke,
Wi-Fi, same-boot wake and silent SpeakerGuard checks passed. The saved
promotion decision stayed on hold after the USB result.

The operator returned to saved kernel `8b06c2bae9f9`, verified the original
fallback and saved boot files, confirmed boot success and an empty next
entry, and released both machine aliases. The early saved-return samples
also showed zero roots through 128 seconds. An attached USB fixture and
settled saved-return inventory remain open.

[Exact candidate release workflow](https://github.com/aurora-silicon/linux/actions/runs/48721539396)

## Later saved-boot recovery

On the same restored `8b06c2bae9f9` boot, the journal first registered
both xHCI buses at 2173.97 seconds. They deregistered and registered
again before the final sample. Both roots were present at 2897 seconds,
with Type-C port 1 in host role, SELinux enforcing, SpeakerGuard active,
boot success set and an empty next boot entry. The downstream-device
check remains open.
