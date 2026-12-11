# J615 installed Firefox and mpv 4K decode on Edge 5ad36961

The media owner exercised the installed headful Firefox and mpv paths on saved Edge `5ad369613e0aaf16becb83f6a296e237a15029c7`, with both firmware-version fields at 27.2. The trial used video-only fixtures and the existing package and settings configuration.

Firefox selected hardware AVD decode for H.264 High, HEVC Main 10 and VP9 Profile 2. WebRender passed its check and the Firefox log recorded 915 VA-API frame events. mpv used VA-API AVD on all three clips and exited successfully. The owner found zero AVC denials. Saved boot and health checks matched before and after the trial.

[VP9 hardware and review tracker](https://github.com/aurora-silicon/linux/pull/5553)
