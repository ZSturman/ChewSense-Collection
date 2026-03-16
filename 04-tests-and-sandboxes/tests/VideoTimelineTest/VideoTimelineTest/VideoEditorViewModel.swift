//
//  VideoEditorViewModel.swift
//  VideoTimelineTest
//
//  Created by Zachary Sturman on 11/13/25.
//

import Foundation
import SwiftUI
import AVFoundation
import AVKit
import UIKit
import Combine

struct VideoMarker: Identifiable, Hashable {
    let id: UUID
    var time: Double     // seconds
    var kind: MarkerKind
}

struct ThumbnailFrame: Identifiable {
    let id: Int
    let time: CMTime
    let image: UIImage?
}

enum MarkerKind: String, Codable {
    case startChewing
    case stopChewing
}

enum ChewingState {
    case chewing
    case notChewing
}

struct Segment: Identifiable, Hashable {
    let id = UUID()
    var startTime: Double
    var endTime: Double
    var isChewing: Bool
}

final class VideoEditorViewModel: ObservableObject {
    @Published var player: AVPlayer
    @Published var currentTime: Double = 0
    @Published var duration: Double = 0
    @Published var thumbnails: [ThumbnailFrame] = []
    @Published var markers: [VideoMarker] = []
    @Published var selectedMarkerID: UUID?
    @Published var segments: [Segment] = []

    let framesVisible: Int = 15

    private var timeObserver: Any?
    private let asset: AVURLAsset
    private let imageGenerator: AVAssetImageGenerator
    private var frameDuration: Double
    private let markerStorageKey = "markers_example.mov"

    private var originalMarkers: [VideoMarker] = []

    init() {
        // Load local test video: add "example.mov" to your project and target
        guard let url = Bundle.main.url(forResource: "example", withExtension: "mov") else {
            fatalError("example.mov not found in bundle. Add a local .mov with that name.")
        }

        self.asset = AVURLAsset(url: url)
        let item = AVPlayerItem(asset: asset)
        self.player = AVPlayer(playerItem: item)

        self.imageGenerator = AVAssetImageGenerator(asset: asset)
        self.imageGenerator.appliesPreferredTrackTransform = true
        self.imageGenerator.maximumSize = CGSize(width: 160, height: 90)

        self.frameDuration = 1.0 / 30.0
        self.duration = 0

        Task {
            await self.loadVideoProperties()
        }

        loadMarkers()
        setupTimeObserver()
    }

    deinit {
        if let obs = timeObserver {
            player.removeTimeObserver(obs)
        }
    }

    // MARK: - Time Observer

    private func setupTimeObserver() {
        let interval = CMTime(seconds: 0.05, preferredTimescale: 600)
        timeObserver = player.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
            guard let self = self else { return }
            self.currentTime = CMTimeGetSeconds(time)
        }
    }

    // MARK: - Asset loading (duration, frame rate)

    private func loadVideoProperties() async {
        do {
            let tracks = try await asset.loadTracks(withMediaType: .video)
            if let videoTrack = tracks.first {
                let fps = try await videoTrack.load(.nominalFrameRate)
                let frameDuration = fps > 0 ? 1.0 / fps : 1.0 / 30.0
                await MainActor.run {
                    self.frameDuration = Double(frameDuration)
                }
            }
            let assetDuration = try await asset.load(.duration)
            await MainActor.run {
                self.duration = CMTimeGetSeconds(assetDuration)
                self.updateThumbnails()
            }
        } catch {
            // Keep defaults on failure
        }
    }

    // MARK: - Window / Frames

    // Removed zoomLevel, minWindowDuration, window(), frameTimes() per instructions

    // MARK: - Thumbnails

    func updateThumbnails() {
        let count = framesVisible
        let total = duration

        guard count > 0, total > 0 else {
            DispatchQueue.main.async {
                self.thumbnails = []
            }
            return
        }

        let sampleTimes: [Double]
        if count == 1 {
            sampleTimes = [total / 2.0]
        } else {
            sampleTimes = (0..<count).map { index in
                Double(index) * total / Double(count - 1)
            }
        }

        let generator = imageGenerator

        var newFrames: [ThumbnailFrame?] = Array(repeating: nil, count: count)
        let group = DispatchGroup()

        for (idx, seconds) in sampleTimes.enumerated() {
            let cmTime = CMTime(seconds: seconds, preferredTimescale: 600)
            group.enter()
            generator.generateCGImageAsynchronously(for: cmTime) { cgImage, _, _ in
                let image = cgImage.map { UIImage(cgImage: $0) }
                let frame = ThumbnailFrame(id: idx, time: cmTime, image: image)
                DispatchQueue.main.async {
                    newFrames[idx] = frame
                    group.leave()
                }
            }
        }

        group.notify(queue: .main) {
            self.thumbnails = newFrames.compactMap { $0 }
        }
    }

    // MARK: - Zoom / Scrub / Seek

    func changeZoom(withScale scale: CGFloat) {
        // Zooming is disabled; thumbnails are static.
    }

    func seek(to time: Double) {
        let clamped = min(max(time, 0.0), duration)
        let cm = CMTime(seconds: clamped, preferredTimescale: 600)
        player.seek(to: cm, toleranceBefore: .zero, toleranceAfter: .zero)
        currentTime = clamped
    }

    // MARK: - Markers

    var selectedMarker: VideoMarker? {
        markers.first { $0.id == selectedMarkerID }
    }

    func addMarkerAtCurrentTime() {
        guard duration > 0 else { return }
        let t = currentTime
        let kind = nextMarkerKind
        let marker = VideoMarker(id: UUID(), time: t, kind: kind)
        markers.append(marker)
        markers.sort { $0.time < $1.time }
        recomputeSegments()
        saveMarkers()
    }

    func updateMarker(_ marker: VideoMarker, to time: Double) {
        guard let idx = markers.firstIndex(where: { $0.id == marker.id }) else { return }
        let clamped = min(max(time, 0.0), duration)
        markers[idx].time = clamped
        markers.sort { $0.time < $1.time }
        recomputeSegments()
        saveMarkers()
    }

    func deleteMarker(_ marker: VideoMarker) {
        markers.removeAll { $0.id == marker.id }
        if selectedMarkerID == marker.id {
            selectedMarkerID = nil
        }

        recomputeSegments()
        saveMarkers()
    }

    func deleteSelectedMarker() {
        if let marker = selectedMarker {
            deleteMarker(marker)
        }
    }

    // MARK: - Session control

    func completeEditing() {
        guard duration > 0 else { return }
        recomputeSegments()
        saveMarkers()
        originalMarkers = markers
    }

    func cancelEdits() {
        markers = originalMarkers
        selectedMarkerID = nil
        recomputeSegments()
        saveMarkers()
    }

    func finishLater() {
        recomputeSegments()
        saveMarkers()
        originalMarkers = markers
    }

    // MARK: - Marker typing / segments

    private func recomputeSegments() {
        let sorted = markers.sorted { $0.time < $1.time }
        markers = sorted

        var newSegments: [Segment] = []
        var openStart: VideoMarker?

        for marker in sorted {
            switch marker.kind {
            case .startChewing:
                openStart = marker
            case .stopChewing:
                if let start = openStart, marker.time > start.time {
                    newSegments.append(
                        Segment(
                            startTime: start.time,
                            endTime: marker.time,
                            isChewing: true
                        )
                    )
                    openStart = nil
                }
            }
        }

        segments = newSegments
    }

    func chewingState(at time: Double) -> ChewingState {
        guard !markers.isEmpty else {
            return .notChewing
        }

        if let seg = segments.first(where: { time >= $0.startTime && time < $0.endTime }) {
            return seg.isChewing ? .chewing : .notChewing
        }

        return .notChewing
    }

    var nextMarkerKind: MarkerKind {
        if markers.isEmpty {
            return .startChewing
        }

        // Determine if there is an unclosed start marker.
        var openStarts = 0
        let sorted = markers.sorted { $0.time < $1.time }
        for marker in sorted {
            switch marker.kind {
            case .startChewing:
                openStarts += 1
            case .stopChewing:
                if openStarts > 0 {
                    openStarts -= 1
                }
            }
        }

        return openStarts > 0 ? .stopChewing : .startChewing
    }
    
    var hasUnclosedChewingSegment: Bool {
        nextMarkerKind == .stopChewing
    }

    var addMarkerButtonTitle: String {
        switch nextMarkerKind {
        case .startChewing:
            return "Start Chewing"
        case .stopChewing:
            return "Stop Chewing"
        }
    }

    // MARK: - Persistence

    private struct MarkerDTO: Codable {
        let id: UUID
        let time: Double
        let kind: MarkerKind
    }

    private func saveMarkers() {
        let dto = markers.map { MarkerDTO(id: $0.id, time: $0.time, kind: $0.kind) }
        if let data = try? JSONEncoder().encode(dto) {
            UserDefaults.standard.set(data, forKey: markerStorageKey)
        }
    }

    private func loadMarkers() {
        if
            let data = UserDefaults.standard.data(forKey: markerStorageKey),
            let dto = try? JSONDecoder().decode([MarkerDTO].self, from: data)
        {
            self.markers = dto.map { VideoMarker(id: $0.id, time: $0.time, kind: $0.kind) }
        } else {
            self.markers = []
        }

        originalMarkers = markers

        recomputeSegments()
    }

    // MARK: - Formatting

    var formattedCurrentTime: String {
        formatTime(currentTime)
    }

    var formattedDuration: String {
        formatTime(duration)
    }

    private func formatTime(_ seconds: Double) -> String {
        guard seconds.isFinite && seconds >= 0 else { return "00:00:00" }
        let total = Int(seconds.rounded())
        let h = total / 3600
        let m = (total % 3600) / 60
        let s = total % 60
        return String(format: "%02d:%02d:%02d", h, m, s)
    }
}
