//
//  itemsViewModel.swift
//  ScreenRecorder
//
//  Created by Rohit on 12/07/25.
//

import Foundation
import UIKit
import AVFAudio
import AVFoundation
import ReplayKit


class RecorderViewModel: NSObject, RPScreenRecorderDelegate, RPPreviewViewControllerDelegate {

    var selectedBitrate: String?
    var selectedFrameRate: String?
    var selectedPixel: String?
    var selectedProPixel: String?

    private let recorder = RPScreenRecorder.shared()

    var recordingCompleted: ((Recording) -> Void)?
    var isRecording = false

    func startRecording() {
        guard recorder.isAvailable else {
            print("Recording not available")
            return
        }

        recorder.delegate = self
        recorder.isMicrophoneEnabled = false // or true, if needed

        recorder.startRecording { error in
            if let error = error {
                print("Failed to start recording: \(error)")
            } else {
                self.isRecording = true
                print("Started recording")
            }
        }
    }

    func stopRecording() {
        let customPreview = CustomPreviewViewController()
        UIApplication.shared.windows.first?.rootViewController?.present(customPreview, animated: true)

//        print("call stop")
//
//        recorder.stopRecording { previewVC, error in
//            if let error = error {
//                print("Stop recording error: \(error)")
//                return
//            }
//
//            print("Stop recording closure called")
//            self.isRecording = false
//
//            previewVC?.previewControllerDelegate = self
//
//            if let vc = previewVC {
//                print("Preview VC received, presenting...")
//                UIApplication.shared.windows.first?.rootViewController?.present(vc, animated: true)
//            } else {
//                print("Preview VC is nil")
//            }
//        }
    }

    func screenRecorderDidStopRecording(_ screenRecorder: RPScreenRecorder, error: Error?) {
        print("Delegate: Recording stopped with error: \(String(describing: error))")
    }


}
