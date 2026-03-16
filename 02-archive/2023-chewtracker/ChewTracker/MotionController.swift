//
//  MotionController.swift
//  ChewTracker
//
//  Created by Zachary Sturman on 10/16/23.
//

import SwiftUI
import CoreMotion
import AVFoundation

class MotionController: ObservableObject {
    private var motionManager = CMHeadphoneMotionManager()
    private var isRecording = false
    
    var recordedData: [(pitch: Double, roll: Double, yaw: Double)] = []

    func startRecording() {
        isRecording = true
        motionManager.startDeviceMotionUpdates(to: OperationQueue()) { [weak self] motion, _ in
            guard let self = self, let motion = motion, self.isRecording else { return }
            let dataPoint = (pitch: motion.attitude.pitch, roll: motion.attitude.roll, yaw: motion.attitude.yaw)
            self.recordedData.append(dataPoint)
        }
    }

    func stopRecording() {
        isRecording = false
        motionManager.stopDeviceMotionUpdates()
    }

    // ... rest of the class ...
}
//
//class MotionController: ObservableObject {
//    private var motionManager = CMHeadphoneMotionManager()
//    
//    @Published var pitch: Double = 0.0
//    @Published var roll: Double = 0.0
//    @Published var yaw: Double = 0.0
//
//    @Published var pitchHistory: [Double] = []
//    @Published var rollHistory: [Double] = []
//    @Published var yawHistory: [Double] = []
//
//    init() {
//        motionManager.startDeviceMotionUpdates(to: OperationQueue()) { [weak self] motion, error in
//            guard let self = self, let motion = motion else { return }
//            
//            DispatchQueue.main.async {
//                self.pitch = motion.attitude.pitch
//                self.roll = motion.attitude.roll
//                self.yaw = motion.attitude.yaw
//
//                self.pitchHistory.append(motion.attitude.pitch)
//                self.rollHistory.append(motion.attitude.roll)
//                self.yawHistory.append(motion.attitude.yaw)
//
//                let maxHistorySize = 1000
//                if self.pitchHistory.count > maxHistorySize {
//                    self.pitchHistory.removeFirst()
//                    self.rollHistory.removeFirst()
//                    self.yawHistory.removeFirst()
//                }
//            }
//        }
//    }
//
//    deinit {
//        motionManager.stopDeviceMotionUpdates()
//    }
//}
