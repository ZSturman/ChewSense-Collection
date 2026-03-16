//
//  MarkerKind.swift
//  ChewSense_DataCollectionAndLabeling
//
//


enum MarkerKind: String, Codable {
    case startChewing
    case stopChewing
}

enum ChewingState {
    case chewing
    case notChewing
}
