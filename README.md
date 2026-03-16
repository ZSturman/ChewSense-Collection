# ChewSense Collection

![Archive anthology](https://img.shields.io/badge/shape-archive%20anthology-284B63?style=for-the-badge)
![Research focus](https://img.shields.io/badge/focus-wearable%20motion%20and%20video-BF6C3B?style=for-the-badge)
![State](https://img.shields.io/badge/state-research%20systems%20and%20prototypes-4F772D?style=for-the-badge)

ChewSense Collection is a repository of research systems, experiments, and archived product attempts around one persistent question: how do you turn wearable motion, synchronized video, and model tooling into a believable chewing-detection stack?

This is not a single linear product repository. It is an archive map. Each top-level branch is a self-contained system, detour, or failed direction that contributed something useful to the final ChewSense-era tooling.

If you want the long retrospective, start with [Chew Sense POST.md](Chew Sense POST.md). If you want the fastest way into the codebase, use the collection map below.

## At a glance

| What you want | Start here |
| --- | --- |
| The mature research systems | [01-current-systems](01-current-systems/README.md) |
| Earlier product and tooling history | [02-archive](02-archive/README.md) |
| External inspiration and upstream references | [03-reference](03-reference/README.md) |
| Focused experiments and throwaway UI tests | [04-tests-and-sandboxes](04-tests-and-sandboxes/README.md) |
| The reflective write-up | [Chew Sense POST.md](Chew Sense POST.md) |

## Collection map

| Story | Date range | Status | What it is | Start here |
| --- | --- | --- | --- | --- |
| 2023 ChewTracker | Oct 2023 | Archived prototype | Early recorder experiments around motion, audio, and signal feel. | [Read story](02-archive/2023-chewtracker/README.md) |
| 2024-2025 Hows My Eating | May 2024-Feb 2025, with later 2025 side branches | Archived story cycle | The first serious product framing, followed by a large archive of collection, labeling, desktop, and Python branches. | [Read story](02-archive/2024-2025-hows-my-eating/README.md) |
| ChewSense Data Collection and Labeling | Nov 2025 | Canonical collector | The cleanest research instrument here: synchronized video and AirPods motion capture with in-app labeling. | [Read story](01-current-systems/chewsense-data-collection-and-labeling/README.md) |
| ChewSense ML Pipeline | Nov-Dec 2025 | Active infrastructure | The transformation, feature extraction, training, normalization, and CoreML export backbone. | [Read story](01-current-systems/chewsense-ml-pipeline/README.md) |
| ChewSense Debugging Model | Dec 2025 | Debugging harness | The on-device bridge between trained model output and real-time chewing state behavior. | [Read story](01-current-systems/chewsense-debugging-model/README.md) |
| ChewSense iOS App | Nov 2025 | Unfinished shell | A consumer-facing shell that shows how the public product lagged behind the research stack. | [Read story](01-current-systems/chewsense-ios-app/README.md) |
| AirPodsPro Motion Sampler | External reference | Reference appendix | The upstream sample that helped prove the AirPods motion path early. | [Read story](03-reference/airpodspro-motion-sampler/README.md) |
| Tests and sandboxes | 2025 | Test harnesses | Narrow experiments around timelines, editing flows, and interaction models. | [Read story](04-tests-and-sandboxes/tests/README.md) |

## Recommended reading paths

### Short tour

1. [2023 ChewTracker](02-archive/2023-chewtracker/README.md)
2. [2024-2025 Hows My Eating](02-archive/2024-2025-hows-my-eating/README.md)
3. [VideoIMURecorderApp](02-archive/2024-2025-hows-my-eating/VideoIMURecorderApp/README.md)
4. [ChewSense Data Collection and Labeling](01-current-systems/chewsense-data-collection-and-labeling/README.md)
5. [ChewSense ML Pipeline](01-current-systems/chewsense-ml-pipeline/README.md)
6. [ChewSense Debugging Model](01-current-systems/chewsense-debugging-model/README.md)

### Long tour

1. Read [Chew Sense POST.md](Chew Sense POST.md).
2. Use the story README inside each folder before drilling into code or assets.
3. Follow the Previous, Next, and Related links near the top of each story README.

## Visual context

There is no project media checked into the root of this repository yet, so this README points to an external hardware reference instead: [Apple AirPods Pro](https://www.apple.com/airpods-pro/). It provides the clearest public visual context for the wearable hardware that underpins much of this archive.

## Naming and dating rules

- Top-level folders use numbered archive groups so GitHub visitors can immediately tell what is current, historical, reference-only, or experimental.
- Internal project names are mostly preserved when renaming them would risk breaking project files or erasing historical context.
- Dates are exact when they are visible in filenames, docs, or source headers. Otherwise they are given as coarse ranges.
- Status labels use a controlled vocabulary: `reference`, `archived prototype`, `transitional`, `canonical collector`, `active infrastructure`, `debugging harness`, `unfinished shell`, and `test harness`.

## Completeness note

Not every dated recording session has its own README. The data-heavy parts of the archive are indexed at the collection level so the project remains explorable without turning every capture folder into a page of its own.
