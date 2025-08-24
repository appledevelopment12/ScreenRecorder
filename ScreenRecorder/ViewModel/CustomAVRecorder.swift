//
//  CustomAVRecorder.swift
//  ScreenRecorder
//
//  Created by Rohit on 12/07/25.
//

import UIKit
import AVFoundation
protocol RecorderNavigationDelegate: AnyObject {
    func showPreview(url: URL)
}

class CustomAVRecorder: NSObject {

    private var displayLink: CADisplayLink?
    private var assetWriter: AVAssetWriter?
    private var videoInput: AVAssetWriterInput?
    private var pixelBufferAdaptor: AVAssetWriterInputPixelBufferAdaptor?
    private var frameCount: Int64 = 0
    private var startTime: CFAbsoluteTime = 0
    
    weak var navigationDelegate: RecorderNavigationDelegate?

    

    // Settings
    var selectedBitrate: Int = 4_000_000 // Default: 4 Mbps
    var selectedFrameRate: Int = 30      // Default: 30 FPS
    var selectedPixelSize: CGSize = CGSize(width: 1280, height: 720) // Default: 720p

    func startRecording() {
        guard let url = createOutputURL() else { return }

        do {
            assetWriter = try AVAssetWriter(outputURL: url, fileType: .mov)
        } catch {
            print("❌ Failed to create AVAssetWriter: \(error)")
            return
        }

        let outputSettings: [String: Any] = [
            AVVideoCodecKey: AVVideoCodecType.h264,
            AVVideoWidthKey: selectedPixelSize.width,
            AVVideoHeightKey: selectedPixelSize.height,
            AVVideoCompressionPropertiesKey: [
                AVVideoAverageBitRateKey: selectedBitrate,
                AVVideoMaxKeyFrameIntervalKey: selectedFrameRate
            ]
        ]

        videoInput = AVAssetWriterInput(mediaType: .video, outputSettings: outputSettings)
        videoInput?.expectsMediaDataInRealTime = true

        let sourcePixelBufferAttributes: [String: Any] = [
            kCVPixelBufferPixelFormatTypeKey as String: Int(kCVPixelFormatType_32ARGB),
            kCVPixelBufferWidthKey as String: selectedPixelSize.width,
            kCVPixelBufferHeightKey as String: selectedPixelSize.height
        ]

        if let writer = assetWriter, let input = videoInput {
            if writer.canAdd(input) {
                writer.add(input)
                pixelBufferAdaptor = AVAssetWriterInputPixelBufferAdaptor(
                    assetWriterInput: input,
                    sourcePixelBufferAttributes: sourcePixelBufferAttributes
                )
            }

            writer.startWriting()
            writer.startSession(atSourceTime: .zero)
            frameCount = 0
            startTime = CFAbsoluteTimeGetCurrent()
            startDisplayLink()
            print("✅ Custom recording started")
        }
    }

    func stopRecording(completion: ((URL?) -> Void)? = nil) {
        displayLink?.invalidate()
        videoInput?.markAsFinished()
        
        assetWriter?.finishWriting { [weak self] in
            guard let self = self else { return }
            DispatchQueue.main.async {
                if let url = self.assetWriter?.outputURL {
                    self.navigationDelegate?.showPreview(url: url)
                    }
                completion?(self.assetWriter?.outputURL)
            }
        }
    }


    private func startDisplayLink() {
        displayLink = CADisplayLink(target: self, selector: #selector(captureFrame))
        displayLink?.preferredFramesPerSecond = selectedFrameRate
        displayLink?.add(to: .main, forMode: .default)
    }

    @objc private func captureFrame() {
        guard let pixelBufferPool = pixelBufferAdaptor?.pixelBufferPool else { return }
        guard let pixelBuffer = createPixelBuffer(from: UIApplication.shared.windows.first?.layer, using: pixelBufferPool) else { return }

        let time = CMTimeMake(value: frameCount, timescale: Int32(selectedFrameRate))
        pixelBufferAdaptor?.append(pixelBuffer, withPresentationTime: time)
        frameCount += 1
    }

    private func createPixelBuffer(from layer: CALayer?, using pool: CVPixelBufferPool) -> CVPixelBuffer? {
        guard let layer = layer else { return nil }
        var pixelBufferOut: CVPixelBuffer?
        CVPixelBufferPoolCreatePixelBuffer(nil, pool, &pixelBufferOut)

        guard let pixelBuffer = pixelBufferOut else { return nil }

        CVPixelBufferLockBaseAddress(pixelBuffer, [])
        let context = CGContext(
            data: CVPixelBufferGetBaseAddress(pixelBuffer),
            width: Int(selectedPixelSize.width),
            height: Int(selectedPixelSize.height),
            bitsPerComponent: 8,
            bytesPerRow: CVPixelBufferGetBytesPerRow(pixelBuffer),
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue
        )

        if let ctx = context {
            if Thread.isMainThread {
                layer.render(in: ctx)
            } else {
                DispatchQueue.main.sync {
                    layer.render(in: ctx)
                }
            }
        }

        CVPixelBufferUnlockBaseAddress(pixelBuffer, [])
        return pixelBuffer
    }

    private func createOutputURL() -> URL? {
        let fileName = "custom_recording_\(Int(Date().timeIntervalSince1970)).mov"
        let tempDir = FileManager.default.temporaryDirectory
        return tempDir.appendingPathComponent(fileName)
    }
//    private func navigateToPreview(url: URL) {
//        let storyboard = UIStoryboard(name: "Main", bundle: nil)
//        if let vc = storyboard.instantiateViewController(withIdentifier: "CustomPreviewViewController") as? CustomPreviewViewController {
//            vc.videoURL = url
//            if let topVC = UIApplication.shared.windows.first?.rootViewController as? UINavigationController {
//                topVC.pushViewController(vc, animated: true)
//            } else {
//                self.navigationController?.pushViewController(vc, animated: true)
//            }
//        }
//    }


}
