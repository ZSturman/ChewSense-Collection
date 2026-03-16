import SwiftUI
import AVFoundation
import AVKit
import UniformTypeIdentifiers
import Combine

// MARK: - Data Model

struct MotionEvent { var dtNs: UInt32; var ax: Float; var ay: Float; var az: Float; var gx: Float; var gy: Float; var gz: Float; var label: Bool? }

struct Marker: Identifiable, Hashable {
    let id: UUID
    var time: CMTime

    init(time: CMTime) {
        self.id = UUID()
        self.time = time
    }
}

struct Segment: Identifiable, Hashable {
    let id: UUID
    var start: CMTime
    var end: CMTime
    var label: Int   // 0 or 1

    var duration: CMTime { CMTimeSubtract(end, start) }
}

// MARK: - ViewModel

@MainActor
final class EditorViewModel: ObservableObject {
    @Published var player: AVPlayer? = nil
    @Published var duration: CMTime = .zero
    @Published var currentTime: CMTime = .zero
    private let motionEvents: [MotionEvent]
    @Published var currentMotionText: String = ""

    init(player: AVPlayer, motionEvents: [MotionEvent]) {
        self.player = player
        self.motionEvents = motionEvents
        self.duration = player.currentItem?.asset.duration ?? .zero
        self.currentTime = .zero
        self.markers = []
        self.segments = []
        installTimeObserver()
        recomputeSegments()
    }

    @Published var markers: [Marker] = [] {
        didSet { recomputeSegments() }
    }
    @Published var segments: [Segment] = []

    private var timeObserver: Any?
    private var cancellables = Set<AnyCancellable>()

    private func installTimeObserver() {
        if let obs = timeObserver { player?.removeTimeObserver(obs) }
        guard let player else { return }
        let interval = CMTime(seconds: 0.05, preferredTimescale: 600)
        timeObserver = player.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] t in
            Task { @MainActor in
                guard let self = self else { return }
                self.currentTime = t
                self.updateCurrentMotionText()
            }
        }
    }

    // MARK: Marker ops

    func addMarker(at time: CMTime? = nil) {
        guard duration > .zero else { return }
        let t = clamp(time ?? currentTime, min: .zero, max: duration)
        // Avoid near-duplicates within 2 frames
        let epsilon = CMTime(seconds: 2.0 / 30.0, preferredTimescale: 600)
        if markers.contains(where: { abs($0.time.seconds - t.seconds) < epsilon.seconds }) { return }
        markers.append(Marker(time: t))
        markers.sort { $0.time.seconds < $1.time.seconds }
    }

    func removeMarker(_ marker: Marker) {
        markers.removeAll { $0.id == marker.id }
    }

    func jump(to marker: Marker) {
        player?.seek(to: marker.time, toleranceBefore: .zero, toleranceAfter: .zero)
    }

    func toggleLabelAtCurrentSegment() {
        guard let idx = segmentIndex(containing: currentTime) else { return }
        segments[idx].label = segments[idx].label == 0 ? 1 : 0
    }

    private func updateCurrentMotionText() {
        guard !motionEvents.isEmpty, duration.seconds > 0 else {
            currentMotionText = ""
            return
        }
        let ratio = max(0.0, min(1.0, currentTime.seconds / duration.seconds))
        let lastIndex = motionEvents.count - 1
        let rawIndex = Int(round(ratio * Double(lastIndex)))
        let index = max(0, min(lastIndex, rawIndex))
        let e = motionEvents[index]
        let labelString: String
        if let lbl = e.label {
            labelString = lbl ? "true" : "false"
        } else {
            labelString = "nil"
        }
        currentMotionText = String(
            format: "t≈%.3fs  ax=%.3f ay=%.3f az=%.3f  gx=%.3f gy=%.3f gz=%.3f  label=%@",
            currentTime.seconds,
            e.ax, e.ay, e.az,
            e.gx, e.gy, e.gz,
            labelString
        )
    }

    // MARK: Segments

    private func segmentIndex(containing t: CMTime) -> Int? {
        let tt = t.seconds
        return segments.firstIndex(where: { seg in
            let s = seg.start.seconds
            let e = seg.end.seconds
            return (s <= tt && tt < e) || (e == duration.seconds && tt == duration.seconds)
        })
    }

    private func recomputeSegments() {
        // Preserve labels by segment start when possible.
        let priorByStart = Dictionary(uniqueKeysWithValues: segments.map { ($0.start.seconds, $0.label) })

        var cuts = markers.map(\.time)
        cuts = cuts.filter { $0.seconds > 0 && $0.seconds < duration.seconds }
        cuts.sort()

        var bounds: [CMTime] = [.zero] + cuts + [duration]
        // Deduplicate any jitter
        bounds = bounds.reduce(into: [CMTime]()) { acc, t in
            if let last = acc.last {
                if abs(last.seconds - t.seconds) > 1.0/120.0 { acc.append(t) }
            } else {
                acc.append(t)
            }
        }

        var newSegments: [Segment] = []
        for i in 0..<(bounds.count - 1) {
            let s = bounds[i], e = bounds[i+1]
            let label = priorByStart[s.seconds] ?? 0
            newSegments.append(Segment(id: UUID(), start: s, end: e, label: label))
        }
        segments = newSegments
    }

    // MARK: Export / Import

    struct SavePayload: Codable {
        let markers: [Double]   // seconds
        let segments: [SavedSegment]
        struct SavedSegment: Codable { let start: Double; let end: Double; let label: Int }
        let duration: Double
        let version: Int
    }

    func exportJSON() throws -> Data {
        let payload = SavePayload(
            markers: markers.map { $0.time.seconds },
            segments: segments.map { .init(start: $0.start.seconds, end: $0.end.seconds, label: $0.label) },
            duration: duration.seconds,
            version: 1
        )
        return try JSONEncoder().encode(payload)
    }

    func importJSON(_ data: Data) throws {
        let payload = try JSONDecoder().decode(SavePayload.self, from: data)
        duration = CMTime(seconds: payload.duration, preferredTimescale: 600)
        markers = payload.markers.map { Marker(time: CMTime(seconds: $0, preferredTimescale: 600)) }
        // After recompute, restore labels by start time
        let labelByStart = Dictionary(uniqueKeysWithValues: payload.segments.map { ($0.start, $0.label) })
        for i in 0..<segments.count {
            let key = segments[i].start.seconds
            if let lbl = labelByStart[key] { segments[i].label = lbl }
        }
    }

    // MARK: Utility

    private func clamp(_ t: CMTime, min: CMTime, max: CMTime) -> CMTime {
        let ts = t.seconds
        if ts < min.seconds { return min }
        if ts > max.seconds { return max }
        return t
    }
}

// MARK: - Views

struct ContentView: View {
    @StateObject private var vm: EditorViewModel
    @State private var showingExportSheet = false
    @State private var showingImport = false
    @State private var exportURL: URL?

    init(player: AVPlayer, motionEvents: [MotionEvent]) {
        _vm = StateObject(wrappedValue: EditorViewModel(player: player, motionEvents: motionEvents))
    }

    var body: some View {
        VStack(spacing: 12) {
            // Video
            VideoSurface(player: vm.player)
                .aspectRatio(16/9, contentMode: .fit)
                .background(Color.black.opacity(0.9))

            // Time + Controls
            HStack {
                Text(timeString(vm.currentTime)).monospacedDigit()
                Spacer()
                Text("of \(timeString(vm.duration))").monospacedDigit()
            }.font(.footnote)

            TransportBar(
                isPlaying: Binding(
                    get: { vm.player?.timeControlStatus == .playing },
                    set: { playing in
                        if playing { vm.player?.play() } else { vm.player?.pause() }
                    }
                ),
                onAddMarker: { vm.addMarker() },
                onToggleLabel: { vm.toggleLabelAtCurrentSegment() }
            )

            // Timeline
            TimelineView(segments: vm.segments, markers: vm.markers, duration: vm.duration, playhead: vm.currentTime) { t in
                vm.player?.seek(to: t, toleranceBefore: .zero, toleranceAfter: .zero)
            }
            .frame(height: 60)

            // Current motion text
            if !vm.currentMotionText.isEmpty {
                Text(vm.currentMotionText)
                    .font(.footnote.monospaced())
                    .padding(8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    
                    .clipShape(RoundedRectangle(cornerRadius: 6))
            }

            // Marker list
            List {
                Section("Markers") {
                    ForEach(vm.markers) { m in
                        HStack {
                            Button(action: { vm.jump(to: m) }) {
                                Text(timeString(m.time)).monospacedDigit()
                            }
                            Spacer()
                            Button(role: .destructive, action: { vm.removeMarker(m) }) {
                                Image(systemName: "trash")
                            }
                        }
                    }
                }
                Section("Segments") {
                    ForEach(vm.segments) { s in
                        HStack {
                            Text("\(timeString(s.start)) – \(timeString(s.end))").monospacedDigit()
                            Spacer()
                            Text("Label: \(s.label)")
                            Button("Toggle") {
                                if let idx = vm.segments.firstIndex(where: { $0.id == s.id }) {
                                    vm.segments[idx].label = vm.segments[idx].label == 0 ? 1 : 0
                                }
                            }
                        }
                    }
                }
            }
        }
        .padding()
        .toolbar {
            ToolbarItemGroup(placement: .navigationBarTrailing) {
                Button {
                    do {
                        let data = try vm.exportJSON()
                        let url = FileManager.default.temporaryDirectory.appendingPathComponent("labels.json")
                        try data.write(to: url, options: .atomic)
                        exportURL = url
                        showingExportSheet = true
                    } catch {
                        // simplistic error ignore for brevity
                    }
                } label: { Label("Export", systemImage: "square.and.arrow.up") }

                Button {
                    showingImport = true
                } label: { Label("Import", systemImage: "square.and.arrow.down") }
            }
        }
        .fileExporter(isPresented: $showingExportSheet, document: exportURL.map { URLDocument(url: $0) }, contentType: .json, defaultFilename: "labels") { _ in }
        .fileImporter(isPresented: $showingImport, allowedContentTypes: [.json]) { result in
            guard case .success(let url) = result, let data = try? Data(contentsOf: url) else { return }
            try? vm.importJSON(data)
        }
    }

    private func timeString(_ t: CMTime) -> String {
        guard t.isNumeric && t.seconds.isFinite else { return "--:--" }
        let total = Int(round(t.seconds))
        let s = total % 60
        let m = (total / 60) % 60
        let h = total / 3600
        return h > 0 ? String(format: "%d:%02d:%02d", h, m, s)
                      : String(format: "%d:%02d", m, s)
    }
}

// MARK: - Video Surface

struct VideoSurface: View {
    var player: AVPlayer?
    var onOpen: (() -> Void)? = nil
    var body: some View {
        ZStack {
            if let player {
                VideoPlayer(player: player)
                    .onDisappear { player.pause() }
            } else {
                VStack(spacing: 12) {
                    Text("Add a video")
                        .foregroundColor(.secondary)
                    Button {
                        onOpen?()
                    } label: {
                        Label("Choose File", systemImage: "plus")
                    }
                }
            }
        }
    }
}

// MARK: - Transport Bar

struct TransportBar: View {
    @Binding var isPlaying: Bool
    var onAddMarker: () -> Void
    var onToggleLabel: () -> Void

    var body: some View {
        HStack(spacing: 16) {
            Button {
                isPlaying.toggle()
            } label: {
                Image(systemName: isPlaying ? "pause.fill" : "play.fill").font(.title2)
            }
            Button(action: onAddMarker) {
                Label("Add Marker", systemImage: "bookmark.fill")
            }
            Button(action: onToggleLabel) {
                Label("Toggle Label", systemImage: "switch.2")
            }
            Spacer()
        }
    }
}

// MARK: - Timeline

struct TimelineView: View {
    let segments: [Segment]
    let markers: [Marker]
    let duration: CMTime
    let playhead: CMTime
    var onSeek: (CMTime) -> Void

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                // Segments as bars. Label 0 = light, 1 = dark by default system colors.
                HStack(spacing: 0) {
                    ForEach(segments) { s in
                        Rectangle()
                            .fill(s.label == 0 ? Color.secondary.opacity(0.25) : Color.primary.opacity(0.25))
                            .frame(width: width(for: s, totalWidth: geo.size.width), height: geo.size.height)
                            .overlay(alignment: .center) {
                                Text("\(s.label)").font(.caption2).foregroundColor(.secondary)
                            }
                    }
                }

                // Markers as thin lines
                ForEach(markers) { m in
                    Rectangle()
                        .fill(Color.accentColor)
                        .frame(width: 2, height: geo.size.height)
                        .position(x: x(for: m.time, totalWidth: geo.size.width), y: geo.size.height / 2)
                }

                // Playhead
                Rectangle()
                    .fill(Color.red)
                    .frame(width: 2, height: geo.size.height)
                    .position(x: x(for: playhead, totalWidth: geo.size.width), y: geo.size.height / 2)
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let t = time(forX: max(0, min(value.location.x, geo.size.width)),
                                     totalWidth: geo.size.width)
                        onSeek(t)
                    }
            )
            .clipShape(RoundedRectangle(cornerRadius: 6))
        }
    }

    private func x(for t: CMTime, totalWidth: CGFloat) -> CGFloat {
        guard duration.seconds > 0 else { return 0 }
        return CGFloat(t.seconds / duration.seconds) * totalWidth
    }
    private func time(forX x: CGFloat, totalWidth: CGFloat) -> CMTime {
        guard duration.seconds > 0 else { return .zero }
        let ratio = Double(x / totalWidth)
        return CMTime(seconds: ratio * duration.seconds, preferredTimescale: 600)
    }
    private func width(for s: Segment, totalWidth: CGFloat) -> CGFloat {
        guard duration.seconds > 0 else { return 0 }
        return CGFloat(s.duration.seconds / duration.seconds) * totalWidth
    }
}

// MARK: - Simple URLDocument for export

struct URLDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }
    var url: URL
    init(url: URL) { self.url = url }
    init(configuration: ReadConfiguration) throws { self.url = FileManager.default.temporaryDirectory }
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        let data = try Data(contentsOf: url)
        return .init(regularFileWithContents: data)
    }
}

