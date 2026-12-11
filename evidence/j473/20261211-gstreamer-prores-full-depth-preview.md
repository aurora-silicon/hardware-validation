# J473 GStreamer full-depth ProRes preview

On saved J473 Edge `a83e69cc592b`, the media owner tested an isolated AArch64 preview of the Fedora 45 GStreamer 1.28.9 base and good pair. For 4K ProRes HQ and 4444, decodebin, decodebin3 and explicit V4L2 selected the hardware decoder and returned P216 and P416 respectively. All six runs reached end of stream. The output matched all 12 expected full-depth frame hashes, with zero reported faults in the capture window. The saved boot was verified after the test.

The Fedora recipe preparation matched all six compiled source files. The preview did not install the signed Fedora packages. The signed installed-stack acceptance and alpha coverage remain open.

Lab evidence: `traces/codec/20261211-j473-prores-precision-arm64.uB2CQSr6/j473-arm64-preview`.
