//
//  ThumbnailFrame.swift
//  ChewSense_DataCollectionAndLabeling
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
