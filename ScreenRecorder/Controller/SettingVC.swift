//
//  SettingVC.swift
//  ScreenRecorder
//
//  Created by Rohit on 12/07/25.
//
import UIKit
import GoogleMobileAds

class SettingVC: UIViewController {

    // MARK: - Properties
    var bannerView: BannerView!
    var interstitial: InterstitialAd?

    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupBannerAd()
        loadInterstitialAd()
    }

    // MARK: - Setup Banner Ad
    func setupBannerAd() {
        bannerView = BannerView(adSize: AdSizeBanner)
        bannerView.adUnitID = "ca-app-pub-3940256099942544/2934735716" // ✅ Test Banner Ad Unit ID
        bannerView.rootViewController = self
        bannerView.load(Request())
        
        bannerView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(bannerView)
        
        // Constraints: bottom center
        NSLayoutConstraint.activate([
            bannerView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            bannerView.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }

    // MARK: - Load Interstitial Ad
    func loadInterstitialAd() {
        let request = Request()
        InterstitialAd.load(with: "ca-app-pub-3940256099942544/4411468910", request: request) { [weak self] ad, error in
            if let error = error {
                print("❌ Failed to load interstitial: \(error.localizedDescription)")
                return
            }
            self?.interstitial = ad
            self?.interstitial?.fullScreenContentDelegate = self
            print("✅ Interstitial ad loaded.")
        }
    }

    // MARK: - Button Action (e.g., Logout or Settings Option)
    @IBAction func logoutButtonTapped(_ sender: UIButton) {
        if let interstitial = interstitial {
            interstitial.present(from: self)
        } else {
            print("ℹ️ Ad not ready. Logging out directly.")
            performLogout()
        }
    }

    func performLogout() {
        // Your logout logic here
        print("🚪 User logged out")
        // Optionally pop or dismiss the VC
        navigationController?.popViewController(animated: true)
    }
}

// MARK: - GADFullScreenContentDelegate
extension SettingVC: FullScreenContentDelegate {
    func adDidDismissFullScreenContent(_ ad: FullScreenPresentingAd) {
        print("✅ Interstitial dismissed")
        performLogout()
        loadInterstitialAd() // Load next one
    }

    func ad(_ ad: FullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        print("❌ Ad failed to present: \(error.localizedDescription)")
        performLogout()
        loadInterstitialAd()
    }

//    func adDidPresentFullScreenContent(_ ad: GADFullScreenPresentingAd) {
//        print("📢 Interstitial presented")
//    }
}
