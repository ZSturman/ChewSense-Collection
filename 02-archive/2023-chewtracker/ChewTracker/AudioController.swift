//
//  AudioController.swift
//  ChewTracker
//
//  Created by Zachary Sturman on 10/16/23.
//

import SwiftUI
import CoreMotion
import AVFoundation

import AVFoundation

class AudioController: ObservableObject {
    var audioRecorder: AVAudioRecorder!
    
    // History of audio levels
    @Published var audioLevelHistory: [Double] = []
    
    // Path to the audio file
    var audioFilePath: URL {
        return getDocumentsDirectory().appendingPathComponent("recording.m4a")
    }
    
    func startRecording() {
        let settings = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 12000,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]

        do {
            audioRecorder = try AVAudioRecorder(url: audioFilePath, settings: settings)
            audioRecorder.isMeteringEnabled = true
            audioRecorder.record()
        } catch {
            print("Could not start recording.")
        }
    }
    
    func stopRecording() {
        audioRecorder.stop()
    }
    
    // Analyzes the audio file to extract metrics
    func analyzeAudioFile() {
        guard let audioPlayer = try? AVAudioPlayer(contentsOf: audioFilePath) else {
            print("Failed to load the audio file.")
            return
        }

        audioPlayer.prepareToPlay()
        audioPlayer.play()
        
        var levels: [Double] = []

        // Example: Extracting average audio levels from the audio file
        while audioPlayer.isPlaying {
            audioPlayer.updateMeters()
            let averagePower = audioPlayer.averagePower(forChannel: 0)
            let normalizedPower = pow(10, averagePower / 20)
            levels.append(Double(normalizedPower))
        }

        audioLevelHistory = levels
    }
    
    // Helper function to get the documents directory
    func getDocumentsDirectory() -> URL {
        let paths = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
        return paths[0]
    }
}





//
//class AudioController: ObservableObject {
//    var audioRecorder: AVAudioRecorder!
//    @Published var audioLevel: Float = 0.0
//    @Published var audioLevelHistory: [Double] = []
//    
//    init() {
//        // Set up audio recording here
//        let recordingSession = AVAudioSession.sharedInstance()
//        do {
//            try recordingSession.setCategory(.playAndRecord, mode: .default)
//            try recordingSession.setActive(true)
//            
//            // Using AVAudioApplication to request permission
//            AVAudioApplication.requestRecordPermission { [unowned self] allowed in
//                DispatchQueue.main.async {
//                    if allowed {
//                        // start recording
//                        self.startRecording()
//                    } else {
//                        // failed to record
//                    }
//                }
//            }
//        } catch {
//            // failed to record
//        }
//    }
//    
//    func startRecording() {
//        let audioFilename = getDocumentsDirectory().appendingPathComponent("recording.m4a")
//        
//        let settings = [
//            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
//            AVSampleRateKey: 12000,
//            AVNumberOfChannelsKey: 1,
//            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
//        ]
//
//        do {
//            audioRecorder = try AVAudioRecorder(url: audioFilename, settings: settings)
//            audioRecorder.delegate = nil
//            audioRecorder.isMeteringEnabled = true
//            audioRecorder.record()
//            
//            // Set up a timer to periodically update the audio level
//            Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [unowned self] timer in
//                guard audioRecorder.isRecording else {
//                    timer.invalidate()
//                    return
//                }
//
//                audioRecorder.updateMeters()
//                let averagePower = audioRecorder.averagePower(forChannel: 0)
//                let normalizedPower = pow(10, averagePower / 20)
//                self.audioLevel = Float(normalizedPower)
//                self.audioLevelHistory.append(Double(self.audioLevel))
//                
//                let maxHistorySize = 1000
//                if self.audioLevelHistory.count > maxHistorySize {
//                    self.audioLevelHistory.removeFirst()
//                }
//            }
//        } catch {
//            print("Could not start recording.")
//        }
//    }
//
//    // Helper function to get the documents directory
//    func getDocumentsDirectory() -> URL {
//        let paths = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
//        return paths[0]
//    }
//
//}
