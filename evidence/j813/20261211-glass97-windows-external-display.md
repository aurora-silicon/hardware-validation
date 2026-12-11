# J813 Windows external-display contributor report for Glass #97

The contributor reported Windows 11 ARM64 external display output on J813 (M5 MacBook Air) at `d528c40da1c65ff086563b87c97eb4e8d3e28c4e`. A USB-C DisplayPort-to-HDMI adapter streamed at 1920×1080 and 60 Hz. The external display exposed 32 timing modes, including 4K60 and some 120 Hz modes. The observed output was 1080p60.

The contributor checked the generated EDID through Windows monitor properties and exercised the transitions from external-only to Duplicate and Extend without a panel freeze or flip deadlock. This receipt records the contributor's Windows measurements for the open PR.

[Contributor configuration and verification](https://github.com/aurora-silicon/Glass/pull/97)
