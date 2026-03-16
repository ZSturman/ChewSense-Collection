//
//  LineGraph.swift
//  ChewTracker
//
//  Created by Zachary Sturman on 10/16/23.
//

import Foundation
import SwiftUI

struct LineGraph: View {
    var data: [Double]
    var color: Color
    
    private var normalizedData: [Double] {
        guard let maxVal = data.max(), let minVal = data.min(), maxVal != minVal else {
            return data
        }
        return data.map { ($0 - minVal) / (maxVal - minVal) }
    }
    
    var body: some View {
        GeometryReader { geometry in
            Path { path in
                for i in normalizedData.indices {
                    let xPosition = geometry.size.width * CGFloat(i) / CGFloat(normalizedData.count)
                    let yPosition = geometry.size.height * CGFloat(1 - normalizedData[i])
                    if i == 0 {
                        path.move(to: CGPoint(x: xPosition, y: yPosition))
                    } else {
                        path.addLine(to: CGPoint(x: xPosition, y: yPosition))
                    }
                }
            }
            .stroke(color)
        }
    }
}
