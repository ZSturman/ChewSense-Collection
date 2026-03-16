# AirPodsPro Motion Sampler

Date range: external reference  
Status: reference  
Role in archive: upstream proof that AirPods motion access, visualization, and CSV export were all practical on Apple platforms  
Primary artifact: sample code using `CMHeadphoneMotionManager`  
Navigation: [Reference index](../README.md) | [Root](../../README.md) | [Related archive start](../../02-archive/2023-chewtracker/README.md)

This folder is not an original ChewSense chapter. It is kept here as a reference appendix because it helped establish that the sensing path was real: AirPods motion could be read, visualized, and exported without inventing the platform layer from scratch.

## What the sample demonstrates

- A live information view showing AirPods motion values.
- A cube that rotates with head movement.
- Table scrolling controlled by head movement.
- CSV export of recorded motion data.

## Why it belongs in this archive

The sample gave the early project a believable floor. It did not answer the chewing question, but it made the lower-level sensor question much less speculative.

## Attribution

This project is by Yoshio Tsukuda. The original README and assets are preserved here in spirit, but this archive page frames the folder as reference material rather than original authorship.

## Upstream requirements

- Xcode 12.0+
- iOS 14.0+
- iPhone or iPad
- Supported headphones such as AirPods Pro, AirPods Max, AirPods 3, or Beats Fit Pro

## Reference

- [Apple Developer Documentation](https://developer.apple.com/documentation/coremotion/cmheadphonemotionmanager)
- [Yoshio Tsukuda](https://tukuyo.net/)
