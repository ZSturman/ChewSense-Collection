//
//  ContentView.swift
//  ChewTracker
//
//  Created by Zachary Sturman on 10/2/23.
//


import SwiftUI
import CoreMotion
import AVFoundation


struct ContentView: View {
    @StateObject private var motionController = MotionController()
    @StateObject private var audioController = AudioController()
    @State private var isRecording = false
    
    var body: some View {
        VStack {
            if isRecording {
                Text("Recording...")
            } else {
                Text("Ready to Record")
            }
            
            Button(action: {
                if self.isRecording {
                    self.audioController.stopRecording()
                    self.motionController.stopRecording()
                } else {
                    self.audioController.startRecording()
                    self.motionController.startRecording()
                }
                self.isRecording.toggle()
            }) {
                Text(isRecording ? "Stop Recording" : "Start Recording")
            }
            
            Button("Visualize Recorded Data") {
                // Logic to visualize the recorded data (You can navigate to a new view or update existing graphs)
            }
            .disabled(isRecording)
        }
    }
}


//
//
//
//struct ContentView: View {
//    @StateObject private var motionController = MotionController()
//    @StateObject private var audioController = AudioController()
//    
//    var body: some View {
//        VStack {
//            Image(systemName: "globe")
//                .imageScale(.large)
//                .foregroundStyle(.tint)
//            
//            Text("Pitch: \(motionController.pitch, specifier: "%.2f")")
//            Text("Roll: \(motionController.roll, specifier: "%.2f")")
//            Text("Yaw: \(motionController.yaw, specifier: "%.2f")")
//
//            Divider()
//            
//            Text("Audio Level: \(audioController.audioLevel)")
//
//            LineGraph(data: motionController.pitchHistory, color: .red)
//                .frame(height: 100)
//                .background(Color.black.opacity(0.05))
//
//            LineGraph(data: motionController.rollHistory, color: .green)
//                .frame(height: 100)
//                .background(Color.black.opacity(0.05))
//
//            LineGraph(data: motionController.yawHistory, color: .blue)
//                .frame(height: 100)
//                .background(Color.black.opacity(0.05))
//            LineGraph(data: audioController.audioLevelHistory, color: .purple)
//                .frame(height: 100)
//                .background(Color.black.opacity(0.05))
//            }
//            .padding()
//    }
//}

