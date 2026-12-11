# J716c Mesa #2412 NIR controls

The contributor reported 312/312 targeted Vulkan CTS passes and zero GPU faults on J716c with Mesa `778cfa732b3943097d4f0c3799c28067672297fd`. Host tests passed 474/474. The four-round native replay reported 0.45% to 0.54% lower summed GPU stage times. The all-generation late undef change still awaits the wider shader check.

Independent review requested changes because the affine rewrite can turn an exactly zero result into a small negative value. The focused hardware pass and that correctness finding both apply to this revision.

[Contributor J716c results](https://github.com/aurora-silicon/mesa/pull/2412) · [Independent review finding](https://github.com/aurora-silicon/mesa/pull/2412#pullrequestreview-6292441407)
