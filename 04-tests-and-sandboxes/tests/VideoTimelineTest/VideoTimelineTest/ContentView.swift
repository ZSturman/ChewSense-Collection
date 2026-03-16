//
//  ContentView.swift
//  VideoTimelineTest
//
//  Created by Zachary Sturman on 11/13/25.
//

import SwiftUI
import AVKit

struct ContentView: View {
    @StateObject private var viewModel = VideoEditorViewModel()
    @State private var validationMessage: String?

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                // Video playback view
                VideoPlayer(player: viewModel.player)
                    .aspectRatio(16.0 / 9.0, contentMode: .fit)

                // Centered play/pause button between video and timeline
                Button(action: togglePlayPause) {
                    Image(systemName: viewModel.player.timeControlStatus == .playing ? "pause.fill" : "play.fill")
                        .font(.largeTitle)
                }
                .frame(maxWidth: .infinity)

                // Time labels
                HStack {
                    Text(viewModel.formattedCurrentTime)
                        .font(.caption)
                        .monospacedDigit()

                    Spacer()

                    Text(viewModel.formattedDuration)
                        .font(.caption)
                        .monospacedDigit()
                }
                .padding(.horizontal)

                // Timeline scrubber with thumbnails and markers
                TimelineView(viewModel: viewModel)
                    .frame(height: 100)
                    .padding(.horizontal)

                // Marker controls: primary Start/Stop chewing button centered below the timeline
                VStack(spacing: 8) {
                    Button(viewModel.addMarkerButtonTitle) {
                        viewModel.addMarkerAtCurrentTime()
                    }
                    .buttonStyle(.borderedProminent)

                    if viewModel.selectedMarker != nil {
                        Button(role: .destructive) {
                            viewModel.deleteSelectedMarker()
                        } label: {
                            Text("Delete Marker")
                        }
                        .font(.caption)
                    }
                }
                .padding(.horizontal)

                Spacer()

                if let validationMessage {
                    Text(validationMessage)
                        .font(.footnote)
                        .foregroundColor(.red)
                        .padding(.bottom, 8)
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        viewModel.cancelEdits()
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button("Labelling finished") {
                            viewModel.completeEditing()
                            validationMessage = nil
                        }
                        .disabled(viewModel.hasUnclosedChewingSegment)

                        Button("Finish later") {
                            viewModel.finishLater()
                            validationMessage = nil
                        }
                    } label: {
                        Text("Done")
                    }
                    .simultaneousGesture(
                        TapGesture().onEnded {
                            if viewModel.hasUnclosedChewingSegment {
                                validationMessage = "Please add a Stop Chewing marker to close the current chewing segment before finishing."
                            } else {
                                validationMessage = nil
                            }
                        }
                    )
                }
            }
            .onChange(of: viewModel.hasUnclosedChewingSegment) { _, newValue in
                if !newValue {
                    validationMessage = nil
                }
            }
        }
    }

    private func togglePlayPause() {
        if viewModel.player.timeControlStatus == .playing {
            viewModel.player.pause()
        } else {
            viewModel.player.play()
        }
    }
}
