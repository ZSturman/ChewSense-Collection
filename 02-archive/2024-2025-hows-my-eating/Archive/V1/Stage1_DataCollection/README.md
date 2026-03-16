# Stage1 Data Collection

Date range: Aug 2024  
Status: archived prototype  
Role in archive: the first serious synchronized data-collection app in the Hows My Eating line  
Primary artifact: an iOS app that records AirPods motion and video together  
Navigation: [V1](../README.md) | [Next](../Stage2_Labelling/README.md) | [Root](../../../../../README.md)

This is the moment the project starts thinking in sessions instead of just streams. Motion data and video are recorded together, stored together, and treated as something that can later be reviewed and exported rather than merely observed in the moment.

## What changed here

- Synchronized video plus motion capture became the center of the workflow.
- Recorded sessions became reusable artifacts.
- Export stopped being optional polish and started becoming part of the method.

## Technical notes

- Motion data was stored as JSON in this stage.
- Video was stored as `.mov`.
- The app already cared about data persistence, playback, and export, which makes it more than a bare recorder.
