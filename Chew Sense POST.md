# ChewSense: A Working Archive of How This Project Became What It Is

When I look across this folder structure, I do not really see a single clean product history. I see a long sequence of attempts to answer the same question from slightly different angles, sometimes with more discipline than others, sometimes with better naming than others, and often with more ambition than the version at that moment could reasonably support. That is part of what makes this worth writing down. The project that now sits under the ChewSense name started earlier, under Hows My Eating and even before that in smaller experiments, and the through line has stayed mostly the same: I wanted to build a system that could understand eating behavior from signals that were close enough to the body to be useful, but not so intrusive that the whole thing became impractical.

At the broadest level, the work moved through a few recognizable phases. First came sensor exploration and early prototypes, where the main job was simply to prove that I could read useful motion and audio data and do something with it in real time. Then came the Hows My Eating phase, where the project started to look like a product idea rather than just a technical curiosity. After that the work became more operational: collecting synchronized video and motion data, building labeling tools, testing alternate pipelines, training models, exporting to CoreML, and then trying to see whether the whole thing actually held together on device. The current state is a little uneven in an honest way. The data pipeline and debugging path are much more mature than the final consumer-facing app shell. That gap is important, because it says a lot about what I learned and where the work still needs to go.

## The Earliest Phase: Learning the Sensors Before Naming the Product

The earliest confirmed app work in this workspace is ChewTracker, with source files dated October 2 and October 16, 2023. In that version, the project was still very close to the hardware and very far from a polished application. The main view is minimal: start recording, stop recording, and a placeholder button for visualizing recorded data. Underneath that simple UI, the focus was already recognizable. I was collecting motion and audio together, which tells me I was not just interested in a generic AirPods experiment. I was already trying to figure out which signals might carry enough information to describe chewing behavior in a way that could eventually be modeled.

ChewTracker is important because it shows the original instinct clearly. I was not starting with a polished interface or a finished theory of classification. I was starting with direct capture. The app used a MotionController, an AudioController, and line graph views, which means the first version of the work was really about getting a feel for the raw signals, not just storing them. That distinction matters. There is a difference between collecting data because a project requires it and spending time trying to understand what the data feels like in motion. The second approach is slower, but it tends to produce better judgment later.

Around that same general problem space, there is also the AirPodsPro-Motion-Sampler reference project. That is not my codebase originally, but it clearly belongs in the story because it demonstrates several things that matter to the later work: AirPods motion access through `CMHeadphoneMotionManager`, real-time visualization of device motion, a head-motion interaction model, and CSV export. Its README presents four demonstration modes with GIFs: an information view showing live motion data, a cube rotating with head movement, a table that scrolls without using hands, and a CSV export flow. As a reference, it does two useful things. It confirms that the sensor access path is real and workable on Apple platforms, and it provides a small vocabulary of interaction ideas and export behavior that later versions of my own work begin to echo more seriously.

If I had to summarize the difference between this earliest phase and everything that comes later, I would say this was the period where the problem was still mostly technical and local. Can I get the data. Can I trust the connection. Can I see the signals. Can I record more than one modality at once. Those questions sound small, but most later decisions only make sense because this phase existed first.

### Text version of the reference media from this phase

The AirPodsPro-Motion-Sampler GIF set works as a compact visual preface to the whole project line. One GIF shows a live information panel for headphone motion values, essentially making the sensor stream visible. Another shows a 3D object rotating with head movement, which turns the abstract data into something intuitive. Another demonstrates hands-free table scrolling by moving the head up and down, which matters less as a final feature and more as proof that this motion stream can drive an interface reliably. The export GIF closes the loop by showing that the data is not only interactive, it is collectible.

## The First Clear Product Framing: Hows My Eating

By May 7, 2024, the project had a much more explicit identity. A dated reference note called Chew Counter: Enhancing Dietary Habits Through Earbud Technology lays out the concept in a direct way: audio and accelerometer data from AirPods, synchronized video as ground truth, chew counting and chewing-speed classification, and deployment in an app that offers real-time feedback. This document matters because it shows the ambition before the implementation fully caught up. It also shows that the project did not begin as a narrow machine-learning exercise. It started as a behavioral tool, with technical decisions serving a broader objective.

That note also captures something that stayed true over time: I kept thinking in multimodal terms before settling into a more disciplined motion-first path. The early concept included audio, accelerometer data, video training data, chew counting, pace classification, and even hardware ideas. The same document also includes notes about a potential custom in-ear device, clay molds, a microphone, Bluetooth transmission, and different food textures. In other words, the initial imagination for the project was wider than the versions I actually built. That is common in early research-heavy work, but it is still useful to record because it explains why so many branches appear in this archive. The side paths are not noise. They are evidence of the original scope before the system narrowed into something more buildable.

The V1 README for Hows My Eating takes that conceptual frame and pushes it closer to an application narrative. It describes a real-time solution to slowing down binge eating, explains the behavioral motivation, and outlines a pipeline that will sound familiar later: collect data, label it, train a model, deploy it in an iOS app, and use AirPods motion data to infer something about eating pace. It also mentions audio, visual, and kinetic data, which again shows that the project did not yet have a strict opinion about what the final sensing stack should be.

The difference between this phase and the 2023 ChewTracker work is not just that the interface language improved. The difference is that the work acquired a user-facing reason to exist. ChewTracker looks like an experiment trying to find a path. Hows My Eating reads like a project trying to justify why the path matters.

## August 2024: Stage 1 Data Collection Becomes Real

The next major shift happens in August 2024. The Stage1_DataCollection app under the Hows My Eating archive has multiple files created on August 14, 2024, with additional camera-related views dated August 25, 2024. That makes this the first clearly dated version in which the project becomes an actual data-collection tool rather than a bare recording experiment.

This stage collected motion data from AirPods alongside recorded video, stored motion data as JSON, preserved video as `.mov`, and supported export as a ZIP. It also surfaced motion-data status during recording, which is a small but important detail. Once a project depends on external wearable sensors, data availability is not an implementation detail anymore. It is part of the user experience, because a session with missing or partial motion data is not just inconvenient, it can invalidate the sample.

This version looks like the first serious attempt to operationalize dataset creation. It had a list of recorded sessions, a detail view, playback, and export. In other words, the project was starting to acknowledge that research data has a lifecycle. You do not just capture it. You store it, review it, and move it somewhere else for analysis.

The main difference from the ChewTracker phase is that this version is structured around sessions instead of just streams. That sounds obvious, but it represents a change in thinking. Session-based design is what you build when you know you are assembling a dataset, not just testing whether sensors work. Another important difference is that the synchronization problem has now become central. The moment video and motion data are captured together, you are implicitly committing yourself to ground truth, review, and labeling.

### Text version of the media from this phase

The App Preview images dated August 20, 2024, across iPhone SE, iPhone 11 Pro Max, iPhone 15 Pro Max, and iPad Air 13-inch read like the first serious attempt to package the collector as something that could be shown rather than just run locally. Even without directly inspecting the pixels here, the existence of a full App Preview set suggests that by late August 2024 I was not only building the recorder, I was also testing how the idea translated across device sizes and preparing a version of the story that could be explained to other people.

## The Labeling Problem Becomes Its Own Project

Once the project could collect synchronized data, the next bottleneck was predictable. Data without labels is only half useful, and labeling synchronized video plus motion is not the kind of task that stays simple for long.

The Hows My Eating archive includes multiple attempts to solve this. There is a Stage2_Labelling document that reads like a workflow plan for importing project data, validating directories, checking whether motion and video are synchronized, creating CSV files, labeling frames, and exporting the result. There is also a Python-only labeling path with step-by-step files, and a `hme_stage2_labelling_2025jan15` directory that suggests a January 15, 2025 milestone or snapshot. Alongside that is a Tauri-based desktop labeling structure, which indicates that at one point I seriously considered moving the labeling work outside the iOS app and into a dedicated desktop tool.

This is one of the clearest version transitions in the whole archive. The Stage 1 app proves that I could collect synchronized data. The labeling-stage work proves that I had to confront how messy the review and annotation process becomes when a dataset grows. The labeling logic gets more formal here: project JSON files, per-data-directory metadata, sync validation, CSV generation, labeled and unlabeled frame handling, export status, and utilities for processing associated assets like audio and motion. That is a significant increase in operational complexity.

It is also one of the best examples of how this project kept teaching me the difference between an idea and a workflow. In the abstract, it is easy to say that video can serve as ground truth for motion data. In practice, the moment you try to label real sessions repeatedly, you need import rules, sync checks, file validation, export rules, and enough structure that you do not lose trust in your own dataset.

The difference between this phase and Stage 1 is that the project stopped being mostly about capture and became partly about data governance. It is the point where the toolchain started to matter almost as much as the app.

## February 2025: HowsMyEating 2 and the Value of Keeping a Smaller Prototype Around

There is a smaller HowsMyEating 2 app dated February 7, 2025. Compared with the heavier data-collection and labeling work around it, this version looks modest, but that is exactly why it is worth noting. Projects like this tend to produce two opposite needs at the same time. One need is for the big pipeline that does everything. The other is for a smaller app that keeps one idea alive without dragging the entire system along with it.

HowsMyEating 2 appears to preserve that lighter side of the project. It is a useful reminder that not every intermediate version exists to replace the last one. Some exist to keep a simpler path available while the larger pipeline becomes more complicated.

## Parallel Branches in 2025: Video Landmarks, Python Pipelines, and a Wider Search Space

One of the easiest mistakes I could make in telling this history would be to present it as if it moved in a straight line. It did not. By 2025, especially from spring into fall, there were clearly multiple branches being explored at once.

The `parse_imu` and labeling-related Python work in the Hows My Eating folder show a parallel investigation into video-based or landmark-assisted analysis. There are timestamped video directories from September 8 and 9, 2025, including a finalized `landmarks_overlay.mp4`, as well as scripts like `landmarks_to_labels.py`, `review_peaks_opencv.py`, and Mediapipe reference files. That line of work suggests a serious attempt to use visual structure, likely face or mouth landmarks, to derive labels or at least to support the labeling process. In the archive there are also many older Python steps for extracting point distances, creating aspect ratios, adding labels to CSV files, and producing labeled video outputs.

This parallel branch matters for two reasons. First, it shows that I did not simply assume raw AirPods motion would be enough from the beginning. Second, it explains why later versions of the project are so explicitly optimized for synchronized video and motion collection. Even if the final runtime model leans toward motion, the wider development process depended heavily on having video available for verification, labeling, and comparison.

### Text version of the video media from this phase

The `landmarks_overlay.mp4` file from the September 2025 parse-and-review branch reads like a debugging and labeling aid rather than a user-facing demo. The likely visual story is a recorded eating clip with landmark overlays drawn on top so that motion, mouth changes, or related facial geometry can be reviewed against the raw footage. Even as a filename, it captures a key transition in the project: the work had moved from simply recording data to building tools that could explain the data back to me.

## September to November 2025: VideoIMURecorderApp as the Transitional Version

The VideoIMURecorderApp in the Hows My Eating folder is one of the clearest transitional versions in the whole workspace. The app entry and core camera files are dated September 7, 2025, while many of the UI and model helper files are dated November 12 and 13, 2025. That timing makes sense. It looks like the initial recorder architecture was created in early September, then refined and expanded in November as the project converged on a more stable collection workflow.

This app is important because it already contains many of the ideas that become central in ChewSense_DataCollectionAndLabeling: a recording list, a recording detail view, video playback, a thumbnail timeline, segment-based labeling, CSV binding, labeling completion rules, and export support. It also already understands folder naming like `Eating-YYYYMMDD-HHmmss` and `Not-eating-YYYYMMDD-HHmmss`, which means by this point the project had a deliberate structure for session identity and class labeling.

There is also a meaningful architectural choice here. VideoIMURecorderApp appears to use SwiftData and a more app-like persistence approach, whereas the later ChewSense data collector leans more directly on file-system metadata and folder-based organization. That is not a small difference. It suggests that I tried one version of the app that behaved more like a general-purpose product and another version that behaved more like a reliable research instrument. The latter is often the better choice when the main priority is dataset integrity.

The other striking thing is how similar this branch is to the later ChewSense data collector. In some files the structure is almost one-to-one. That tells me VideoIMURecorderApp was not a dead end. It was a proving ground. The later app looks less like a reinvention and more like a decision about which version of the workflow to formalize under the ChewSense name.

## November 2025: ChewSense_DataCollectionAndLabeling Becomes the Canonical Collector

Most of the core files in ChewSense_DataCollectionAndLabeling are dated November 13, 2025, with the disclaimer view added on November 17, 2025. This is the strongest candidate for the canonical data-collection version of the project.

Its README is much tighter than the earlier Hows My Eating descriptions. The app is described as a tool for synchronized AirPods motion data and video, intended for research, prototyping, and dataset creation. It is explicit about not being a consumer health product. That change in framing is significant. Earlier versions tried to tell the behavior-change story first. This version tells the instrumentation story first. That is a sign that I had become more precise about what the software was actually ready to do well.

This version stores a `.mov` file and a `.csv` motion file together in a session folder, supports optional labeling, allows immediate export for sessions started in Not Eating mode, and includes connection-loss protection so recording pauses if the AirPods connection drops. The detail view enforces label integrity by preventing labeling completion when a chewing segment is still open. The app also has CSV preview support, a timeline with markers, a share flow, recording metadata, and a disclaimer gate for intended use.

That is a major evolution from the Stage 1 data collector. The older version used JSON motion storage and treated export as a useful feature. This version uses CSV directly, builds labeling into the app, treats synchronization and export integrity as central responsibilities, and acknowledges technical users as its audience. It is a more disciplined tool.

There is also a softer but important difference in attitude. This app looks like the point where I stopped trying to pretend the final product and the data infrastructure were the same thing. ChewSense_DataCollectionAndLabeling is comfortable being a collection and labeling tool. That clarity probably saved time.

### Text version of the media from this phase

The six App Store screenshots in this folder, split across iPhone and iPad variants, read like a productized presentation of the mature collector. In text, the set likely maps to three core states on each device family: a list of recorded sessions, a capture screen where video and motion recording happen together, and a detail or labeling screen where a video timeline and session controls are used to review the data. The banner, poster, and thumbnail assets in the same repository suggest that by this point I was also thinking about how to explain the tool visually, not just how to use it.

## The Main Dataset Window: November 23 to December 12, 2025

One of the clearest chronological anchors in the entire workspace is the set of timestamped session folders in `Chew Sense - Clean and Transform/data`. The confirmed eating sessions begin on November 23, 2025, continue on November 26 and November 27, and then cluster on December 3. The not-eating sessions run from December 3 through December 12, 2025, with a heavy concentration on December 11 and December 12.

Just reading the folder names tells a useful story. By this point the project had moved beyond app-building in the abstract and into the repeated labor of assembling a usable dataset. The split between `Eating-...` and `Not-eating-...` directories shows an explicit binary framing for model training, and the timestamp convention preserves chronology without needing a separate database to explain when samples were captured.

This is also the phase where the project starts to look less theoretical and more empirical. The question is no longer just whether the app can record synchronized data. The question becomes whether I can collect enough sessions with enough consistency to support a model that is worth deploying.

## December 2025: The Clean and Transform Pipeline Gives the Project a Backbone

If the data-collection app is the canonical field tool, the `Chew Sense - Clean and Transform` folder is the canonical machine-learning pipeline. This is the point where the project becomes reproducible in a way that earlier phases were not.

The pipeline is split into understandable stages: validation and transformation, feature extraction, training, evaluation, and export. `main.py` orchestrates the whole flow. `get_features.py` handles the transformation of raw timestamped motion data into model features. `train_pytorch.py` trains a small fully connected network called ChewNet. `dump_norm.py` extracts normalization statistics. `export_coreML.py` moves the model into a CoreML package. Supporting modules handle evaluation, dataset statistics, and even a FastAPI inference service.

A few technical details here say a lot about where my thinking had matured. The feature extraction path uses sliding windows of 0.75 seconds with a 0.1 second step, which means the model is not trying to reason from single samples but from short temporal patterns. The feature set contains twelve values, including motion magnitudes, variance, RMS, jerk, zero-crossing rate, and several frequency-domain measures such as chew bandpower, spectral centroid, and spectral rolloff. There is also a soft-labeling strategy rather than only hard binary labels, with ramping logic around chewing segments. That is the kind of design choice that usually appears after spending enough time with noisy human behavior data to realize that boundaries are often gradual rather than clean.

Another revealing choice is the model itself. ChewNet is intentionally small: a twelve-dimensional input, a hidden layer of thirty-two units, and a single logit output trained with `BCEWithLogitsLoss`. That is not an attempt to impress anyone with model size. It is a pragmatic mobile model. It suggests that by the time I built this part of the pipeline, I was optimizing less for novelty and more for something that had a realistic path onto a phone.

The training logs also give a precise date for this phase. The run folders are timestamped `20251212-185144`, `20251212-185251`, and `20251212-185329`, all on December 12, 2025. Whether those runs reflect quick iteration, reproducibility checks, or slight adjustments around the same configuration, they pin the moment when the data-collection and modeling work had become concrete enough to produce exportable artifacts.

The biggest difference between this phase and the earlier Hows My Eating experiments is discipline. Earlier versions include many promising ideas, especially around audio, landmarks, and alternate feature paths. This pipeline is the moment where the project says: these are the inputs, this is the windowing scheme, this is the feature order, this is the normalization, this is the model, and this is how it will be exported. That kind of narrowing is one of the hardest and most necessary parts of building something real.

## December 11 to 13, 2025: ChewSenseDebuggingModel Shows the Whole Loop on Device

The ChewSenseDebuggingModel app is where the pipeline finally meets a real-time interface again. The app entry is dated December 11, 2025, with related test and model-app files on December 12 and December 13. This version integrates the ChewNet CoreML model into a live SwiftUI app and adds a chewing state machine on top of the raw model output.

This app is different from the earlier collectors in an obvious way: it is not trying to capture and label sessions. It is trying to decide, live, whether chewing is happening. It uses a detector with exponential smoothing, high and low thresholds, start and end window counts, and state transitions between idle and chewing. That design says something practical. A raw classification probability is not enough for a good user experience. If a model is going to behave like a real feature, it needs hysteresis and smoothing so the output does not flicker with every borderline window.

At the same time, the debugging app reveals an important limitation in the project. The Swift-side feature extraction contains placeholders for several frequency-based features, with TODOs indicating that bandpower, spectral centroid, and rolloff still need full implementation using Accelerate. In other words, the mobile inference path is already alive, but it is not yet a perfect mirror of the Python training pipeline. That is one of the most useful kinds of mismatch to discover, because it only becomes visible when the system is forced to run end to end.

This app also hardcodes the feature normalization arrays extracted from training, loads the CoreML model directly, applies sigmoid to the output logit, and logs probability and state changes over time. The overall effect is that it functions as an integration harness. It is not yet the polished product, but it is probably the most honest snapshot of where the project actually stood at that moment. The data pipeline exists. The model exists. On-device inference exists. The remaining work is not imaginary.

### Text version of the media from this phase

If I were describing this app as a demo clip, the right mental picture is a live debugging dashboard rather than a consumer interface. The essential visual would be a screen showing current probability, smoothed probability, chewing state, and a running log of transitions, all driven by live AirPods motion. It is the kind of interface that helps a builder decide whether the model is trustworthy before deciding how it should eventually look to everyone else.

## The Honest Current State: The Product Shell Lags the Research and Tooling

There is also a `ChewSense` app created on November 13, 2025, but its content is still the default `Hello, world!` template. That is easy to dismiss as unfinished scaffolding, but I think it is more revealing than that. It shows where the pressure and attention actually went.

The project needed a better collector, a better labeling path, a real data pipeline, and a way to debug on-device inference before it needed polished branding around the final consumer app. So that is where the work went. The result is slightly lopsided in a way that makes sense: the internal infrastructure is ahead of the public-facing shell.

I do not read that as failure. I read it as a truthful snapshot of priority. The work that most needed to be right was the work closest to data quality and model validity. The cost of getting those wrong was much higher than the cost of leaving the final app shell empty for a while.

## What Changed From Version to Version

Looking across the versions together, a few transitions matter more than the repository names alone.

The first big change was from raw capture experiments to session-based data collection. ChewTracker proved that I could record motion and audio and inspect them. Stage 1 of Hows My Eating proved that I could treat recordings as reusable sessions with synchronized video and export.

The second big change was from collecting data to managing a dataset. The labeling tools, desktop experiments, and Python stages show that the real bottleneck after capture was not recording itself. It was synchronization, review, labeling, and export discipline.

The third big change was from a broad multimodal search space to a cleaner motion-first pipeline. Early notes and branches include audio, landmarks, visual overlays, and more complex sensing ideas. The later ChewSense collector and training pipeline show a narrower, more controlled system centered on AirPods motion plus video-backed labeling.

The fourth big change was from general-purpose persistence to research-oriented file organization. VideoIMURecorderApp appears to lean more toward app-style persistence, while ChewSense_DataCollectionAndLabeling adopts a more transparent folder-and-file model built around `.mov`, `.csv`, metadata, and exportable session directories.

The fifth big change was from offline modeling to on-device debugging. The PyTorch and CoreML export path gave the project a trainable model, but the debugging app is what exposed the realities of running that model live on a phone with feature parity concerns, threshold tuning, and state smoothing.

## What the Media Says About the Work

Even without opening each asset visually here, the media naming and structure help explain what mattered in each phase.

The early GIFs in the AirPods sample project show that motion data was understandable and interactive long before it was medically or behaviorally meaningful. They represent the initial promise of the sensor stream.

The 2024 App Preview screenshots in the Hows My Eating archive suggest a moment when I was testing whether the project could be communicated like an app, not just run like a tool.

The 2025 landmark-overlay video files point to a period where I was trying to extract more structure from video itself, or at least use it more actively in labeling and validation.

The iPhone and iPad screenshot sets in the ChewSense data-collection app suggest the point where the collector stopped feeling like a temporary utility and started feeling like a proper part of the project.

The banner, poster, icon, and thumbnail assets show that the naming and visual identity were also being worked out alongside the engineering, which is easy to forget when looking only at code.

## What I Learned Building It This Way

One lesson is that sensing projects get complicated much earlier than they look on paper. Reading motion data from AirPods is the easy part. Deciding what counts as a good session, what counts as synchronized, how labels should be represented, and how much trust to place in the resulting dataset is much harder.

Another lesson is that it is easy to keep too many sensing ideas alive at once. Audio, motion, video, landmark geometry, custom hardware ideas, desktop labeling tools, and app-side capture can all sound compatible, and sometimes they are, but there is a point where too much breadth slows down the version that could actually ship. I do not think those branches were wasted. They taught me what I needed to narrow. Still, one of the clearest signs of maturity in this archive is the moment the project starts committing to a simpler path.

I also learned that labeling is never just a support task. In a project like this, labeling is part of the product, part of the research method, and part of the model quality story at the same time. The multiple Stage 2 attempts make that clear. Every time the labeling workflow changed, the project itself changed.

A more technical lesson is that end-to-end parity matters. The debugging model app is useful not because it proves the idea in some final sense, but because it reveals where the mobile implementation still differs from the training pipeline. The placeholder frequency features in Swift are a very concrete reminder that a model is not really deployed just because it exported successfully.

And maybe the broader lesson is that progress here did not look like one app steadily becoming better. It looked like a set of tools slowly learning how to cooperate: collector, labeler, transformer, trainer, exporter, and debugger. The user-facing app is still behind that stack, but the stack exists now in a way it did not before.

## Where I Am Now

Right now, I think the project is past the point of being a loose concept and still short of being a finished consumer product. The mature parts are the data-collection workflow, the labeling path inside the collector, the structured training pipeline, and the on-device debugging loop. The incomplete parts are the final consumer-facing application, the complete Swift-side feature parity with the Python pipeline, and the kind of evaluation rigor that would make me fully comfortable describing the model as stable rather than promising.

That is still a good place to be, even if it is not the cleanest one. The hardest part of this kind of work is often getting from intuition to a system that can actually be tested repeatedly. That part exists now.

## Where I Think It Needs To Go Next

The first next step is to turn the current pieces into a polished end-user app only after the model and runtime pipeline are trustworthy enough to deserve that wrapper. The empty ChewSense shell is a reminder that presentation should follow reliability, not substitute for it.

The second is to improve data quality and dataset breadth. The confirmed session window from late November to mid December 2025 is valuable, but it also looks like the kind of dataset that is good enough to learn from and probably not yet broad enough to stop questioning. More sessions, more varied conditions, and clearer balance across eating and non-eating contexts would make the model story stronger.

The third is to tighten evaluation and labeling rigor. The project has already invested heavily in labeling infrastructure, which is good. The next step is to make the evaluation side equally explicit, especially around held-out testing, repeatability, and the gap between soft labels in training and binary behavior in use.

The fourth is to finish the bridge between Python and Swift so the on-device model consumes the same features the training code expects. Until that gap is closed, the debugging app remains a very useful integration test, but not the final expression of the pipeline.

And the last next step, which is less technical but just as important, is to keep telling the story clearly. The value in this archive is not only that it shows finished work. It shows how the finished parts were reached through false starts, side branches, renaming, tooling detours, and periods where the infrastructure mattered more than the product surface. I think that makes the work more believable, not less.

## Chronology Appendix

### Confirmed dates and milestones

| Date | Version or artifact | What changed or appeared |
| --- | --- | --- |
| 2023-10-02 | ChewTracker core app files | Earliest confirmed in-workspace prototype for motion and audio recording |
| 2023-10-16 | ChewTracker controllers and graphs | Expanded sensor handling and live visualization support |
| 2024-05-07 | Chew Counter project overview note | First dated concept framing for audio, accelerometer, video ground truth, and ML |
| 2024-08-14 | Hows My Eating Stage 1 core files | First substantial synchronized data-collection app under the Hows My Eating name |
| 2024-08-20 | Hows My Eating App Preview screenshots | Early presentation and device-size packaging of the app concept |
| 2024-08-25 | Stage 1 camera views | Camera-related UI expansion inside the data-collection app |
| 2025-01-15 | `hme_stage2_labelling_2025jan15` | Evidence of a more formal labeling-tool snapshot |
| 2025-02-07 | HowsMyEating 2 | Smaller follow-on app branch |
| 2025-09-07 | VideoIMURecorderApp app entry and core camera files | Transitional recorder architecture for video plus motion capture |
| 2025-09-08 to 2025-09-09 | `parse_imu` video directories | Parallel landmark and video-analysis experiments |
| 2025-11-12 | VideoIMURecorderApp UI files | Refinement of the transitional recorder and labeler |
| 2025-11-13 | ChewSense_DataCollectionAndLabeling core files | Canonical collection and labeling app created |
| 2025-11-13 | ChewSense placeholder app | Final product shell created, but not yet implemented |
| 2025-11-17 | Disclaimer view in collector | Clearer intended-use framing added to the collection app |
| 2025-11-23 | First confirmed eating session folder | Beginning of the main collection window preserved in the ML data directory |
| 2025-11-26 | Eating session | Continued dataset collection |
| 2025-11-27 | Eating session | Continued dataset collection |
| 2025-12-03 | Multiple eating and not-eating sessions | Heavy collection day with both classes present |
| 2025-12-09 | Not-eating sessions | Baseline collection continues |
| 2025-12-11 | ChewSenseDebuggingModel app entry | Real-time model debugging app begins |
| 2025-12-11 | Additional not-eating sessions | More baseline data added close to model phase |
| 2025-12-12 | Multiple not-eating sessions | Dense final collection burst |
| 2025-12-12 18:51 to 18:53 | Three logged ML runs | PyTorch training and pipeline execution captured in run folders |
| 2025-12-12 to 2025-12-13 | Debugging model related files | Continued CoreML and debugging-app integration work |

### Inferred progression

The most likely project line is: ChewTracker as the earliest sensor experiment, Hows My Eating as the first named product framing, Stage 1 as the first real synchronized collector, Stage 2 and related Python or Tauri tools as the attempt to make labeling manageable, HowsMyEating 2 and video or landmark branches as transitional side paths, VideoIMURecorderApp as the direct architectural precursor, ChewSense_DataCollectionAndLabeling as the mature collector, `Chew Sense - Clean and Transform` as the reproducible model pipeline, and ChewSenseDebuggingModel as the first honest end-to-end runtime test on device.

That is the version history as I can reconstruct it from the code, docs, timestamps, and assets in this workspace. It is not a perfectly linear story, but it is a coherent one.