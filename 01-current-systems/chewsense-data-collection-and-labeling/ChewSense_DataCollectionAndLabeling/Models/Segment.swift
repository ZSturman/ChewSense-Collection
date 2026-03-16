//
//  Segment.swift
//  ChewSense_DataCollectionAndLabeling
//
//

import Foundation
import SwiftUI

struct Segment: Identifiable, Hashable {
    let id = UUID()
    var startTime: Double
    var endTime: Double
    var isChewing: Bool
}
