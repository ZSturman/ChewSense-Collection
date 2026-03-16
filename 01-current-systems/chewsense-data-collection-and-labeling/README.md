# ChewSense Data Collection and Labeling

Date range: Nov 2025  
Status: canonical collector  
Role in archive: the clearest and most disciplined data-collection instrument in the repository  
Primary artifact: an iOS app for synchronized AirPods motion capture, video recording, and in-app labeling  
Navigation: [Root](../../README.md) | [Previous](../../02-archive/2024-2025-hows-my-eating/VideoIMURecorderApp/README.md) | [Next](../chewsense-ml-pipeline/README.md) | [Related assets](AppStoreScreenShots)

This is the version where the archive stops pretending the final product and the data tool are the same thing. The app is explicit about being a research instrument: collect clean synchronized sessions, label them without leaving the workflow, and export them in a way that downstream modeling can trust.

## What lives here

- Automatic AirPods connection and motion-availability gating.
- Synchronized `.mov` and `motion.csv` recording in one session folder.
- An in-app review and marker-based labeling workflow.
- Export and share support for downstream dataset assembly.
- App-store-style screenshots and visual assets that show this was also being packaged as a coherent tool.

## Why it matters

This is the canonical collector because it is less interested in sounding ambitious than in behaving reliably. It records only when motion data is available, pauses when the connection drops, and treats session integrity as the first responsibility.

## Technical notes

- Each session stores `recording.mov` and `motion.csv` together.
- Labeling is segment-based: marked chewing spans are `true`, everything else is `false`.
- Not-eating sessions can move through the workflow faster because they do not require the same review burden.
- This app is intentionally framed as a tool for technical users, not a consumer health product.

## What to read next

- Continue to [ChewSense ML Pipeline](../chewsense-ml-pipeline/README.md) to see how the collected data becomes a model.
- Go backward to [VideoIMURecorderApp](../../02-archive/2024-2025-hows-my-eating/VideoIMURecorderApp/README.md) to see the transitional version that prepared this one.

