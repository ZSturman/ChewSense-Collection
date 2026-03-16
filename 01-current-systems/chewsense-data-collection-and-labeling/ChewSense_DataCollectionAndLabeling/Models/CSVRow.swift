//
//  CSVRow.swift
//  ChewSense_DataCollectionAndLabeling
//
//


import Foundation

    struct CSVRow: Identifiable {
        let id = UUID()
        let timestamp: Double
        var fieldsWithoutLabel: [String]
        var label: Bool?
    }

    struct LabelMarker: Identifiable {
        let id = UUID()
        var time: Double
        var labelForNext: Bool
    }
