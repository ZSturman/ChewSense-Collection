//
//  VideoMarker.swift
//  ChewSense_DataCollectionAndLabeling
//
//

import Foundation
import SwiftUI

struct VideoMarker: Identifiable, Hashable {
    let id: UUID
    var time: Double
    var kind: MarkerKind
}
