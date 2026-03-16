# ChewSense Debugging Model

Date range: Dec 11-13, 2025  
Status: debugging harness  
Role in archive: live on-device bridge between exported model and chewing-state behavior  
Primary artifact: SwiftUI app integrating the CoreML model with runtime smoothing and thresholds  
Navigation: [Root](../../README.md) | [Previous](../chewsense-ml-pipeline/README.md) | [Next](../chewsense-ios-app/README.md) | [Related collector](../chewsense-data-collection-and-labeling/README.md)

This folder is where the archive stops talking about a model in theory and starts forcing it to behave on a device. It is less polished than a final app, but more honest: probabilities, thresholds, smoothing, and state transitions all become visible here.

## What lives here

- A SwiftUI debugging app for real-time chewing detection.
- An embedded `ChewNet.mlpackage` for on-device inference.
- Runtime logic for smoothing, thresholds, and chewing-state transitions.

## Why it matters

This is the place where training assumptions meet runtime behavior. It exposes the gap between a successful export and a convincing user-facing feature.

## What to read next

- Go backward to [ChewSense ML Pipeline](../chewsense-ml-pipeline/README.md) to understand where the model came from.
- Go forward to [ChewSense iOS App](../chewsense-ios-app/README.md) to see the unfinished product shell that would eventually need to absorb this behavior.
