# ChewSense ML Pipeline

Date range: Nov-Dec 2025  
Status: active infrastructure  
Role in archive: the training and export backbone of the collection  
Primary artifact: Python pipeline for transform, features, training, normalization, and CoreML export  
Navigation: [Root](../../README.md) | [Previous](../chewsense-data-collection-and-labeling/README.md) | [Next](../chewsense-debugging-model/README.md) | [Data index](data/README.md)

This folder is where the project becomes repeatable. Instead of treating each recording session as an isolated curiosity, the pipeline turns collected sessions into windows, features, labels, a compact PyTorch model, normalization data, and a CoreML package that can travel back into iOS.

## What lives here

- `main.py` to orchestrate the workflow.
- `get_features.py` and `train_pytorch.py` for feature extraction and training.
- `dump_norm.py` and `export_coreML.py` for deployment support.
- `data/` for the dated session folders used to train and evaluate the model.
- `ChewNet.mlpackage`, `chewnet.pth`, and normalization artifacts.

## Technical notes

- This is the most path-sensitive part of the archive because some generated artifacts and logs were produced on a different local machine path.
- The model design is intentionally small and mobile-friendly rather than maximal.
- The pipeline is the clearest sign that the project narrowed from broad multimodal curiosity into a repeatable motion-first system.

## What to read next

- Start with the [dataset index](data/README.md) if you want to understand the dated sessions.
- Continue to [ChewSense Debugging Model](../chewsense-debugging-model/README.md) to see how this pipeline meets real-time inference.
