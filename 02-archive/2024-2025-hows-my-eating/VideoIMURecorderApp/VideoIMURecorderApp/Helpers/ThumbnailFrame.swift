//
//  ThumbnailFrame.swift
//  VideoIMURecorderApp
//
//


import Foundation
import SwiftUI
import AVKit

struct ThumbnailFrame: Identifiable {
    let id: Int
    let time: CMTime
    let image: UIImage?
}
