# J413 GStreamer full-depth ProRes preview

On saved J413 Edge `876e1144deec`, the media owner tested the same isolated AArch64 Fedora 45 GStreamer 1.28.9 base and good pair used on J473. The two 4K clips exercised decodebin, decodebin3 and explicit V4L2. All six runs reached end of stream using the hardware decoder. ProRes HQ produced P216 and ProRes 4444 produced P416, with all 12 expected full-depth frame hashes matching and zero reported faults in the capture window. The saved boot was verified after the test.

The J413 and J473 score sheets match byte for byte. The signed installed-stack acceptance and alpha coverage remain open.

Lab evidence: `traces/codec/20261211-j473-prores-precision-arm64.uB2CQSr6/j413-arm64-preview`.
