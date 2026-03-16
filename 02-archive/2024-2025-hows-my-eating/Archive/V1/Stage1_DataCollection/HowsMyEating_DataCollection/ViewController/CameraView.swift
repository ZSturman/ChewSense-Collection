//
//  CameraView.swift
//  HowsMyEating_DataCollection
//
//

import Foundation
import SwiftUI

struct CameraView: UIViewControllerRepresentable {
    @ObservedObject var cameraManager = CameraManager()

    
    func makeUIViewController(context: Context) -> UIViewController {
        let viewController = UIViewController()
        cameraManager.setupCamera()
        cameraManager.startPreview(in: viewController.view)
        return viewController
    }
    
    func updateUIViewController(_ uiViewController: UIViewController, context: Context) { }
}
