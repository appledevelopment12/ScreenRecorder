//
//  AdsMob.swift
//  ScreenRecorder
//
//  Created by Rohit on 23/08/25.
//

import Foundation
import Foundation
import GoogleMobileAds
import UIKit

final class AdManager: NSObject, FullScreenContentDelegate {
    static let shared = AdManager()
    private override init() { super.init(); load() }

    private var interstitial: InterstitialAd?
    private var onDismiss: (() -> Void)?

    func load() {
        let request = Request()
        InterstitialAd.load(
            with: "ca-app-pub-3940256099942544/4411468910", // TEST interstitial
            request: request
        ) { [weak self] ad, error in
            guard let self = self else { return }
            if let error = error {
                print("❌ Interstitial load error:", error.localizedDescription)
                self.interstitial = nil
                return
            }
            self.interstitial = ad
            self.interstitial?.fullScreenContentDelegate = self
        }
    }

    /// Present ad from given root (if available). If not, call onDismiss immediately.
    func show(from root: UIViewController, onDismiss: (() -> Void)? = nil) {
        if let ad = interstitial {
            self.onDismiss = onDismiss
            ad.present(from: root)
        } else {
            onDismiss?()
            load() // next time ke liye preload
        }
    }

    // MARK: - GADFullScreenContentDelegate
    func adDidDismissFullScreenContent(_ ad: FullScreenPresentingAd) {
        interstitial = nil
        onDismiss?()
        onDismiss = nil
        load()
    }

    func ad(_ ad: FullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        print("❌ Interstitial failed to present:", error.localizedDescription)
        interstitial = nil
        onDismiss?()
        onDismiss = nil
        load()
    }
}
