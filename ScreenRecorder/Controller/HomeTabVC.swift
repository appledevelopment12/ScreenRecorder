//
//  HomeTabVC.swift
//  ScreenRecorder
//
//  Created by Rohit on 12/07/25.
//



import UIKit
import GoogleMobileAds

class HomeTabVC: UIViewController, Bitrate, FrameRateProtocol, PixelProtocol, ProPixelProtocol {
   
    @IBOutlet weak var bitrateBtn: UIButton!
    @IBOutlet weak var frameRateBtn: UIButton!
    @IBOutlet weak var pixelBtn: UIButton!
    @IBOutlet weak var proPixelBtn: UIButton!
    @IBOutlet weak var startButton: UIButton!
    
    let viewModel = CustomAVRecorder()
    var isRecording = false
    var interstitial: InterstitialAd?

    override func viewDidLoad() {
        super.viewDidLoad()
        startButton.setTitle("Start Recording", for: .normal)
        viewModel.navigationDelegate = self
        loadInterstitialAd()
    }
    
    // MARK: - Load Interstitial Ad
    func loadInterstitialAd() {
        let request = Request()
        InterstitialAd.load(with: "ca-app-pub-3940256099942544/4411468910", request: request) { [weak self] ad, error in
            if let error = error {
                print("❌ Failed to load interstitial ad: \(error.localizedDescription)")
                return
            }
            self?.interstitial = ad
            self?.interstitial?.fullScreenContentDelegate = self
        }
    }

    // MARK: - Bitrate Delegate
    func bitrateValue(value: String) {
        bitrateBtn.setTitle(value, for: .normal)
        viewModel.selectedBitrate = Int(value.replacingOccurrences(of: "Mbps", with: "")) ?? 4 * 1000 * 1000
    }
    
    // MARK: - ProPixel Delegate
    func proPixelValue(value: String) {
        proPixelBtn.setTitle(value, for: .normal)
        viewModel.selectedFrameRate = Int(value)!
    }
    
    // MARK: - Pixel Delegate
    func pixelValue(value: String) {
        pixelBtn.setTitle(value, for: .normal)
        if value == "720p" {
            viewModel.selectedPixelSize = CGSize(width: 1280, height: 720)
        } else if value == "1080p" {
            viewModel.selectedPixelSize = CGSize(width: 1920, height: 1080)
        }
    }
    
    // MARK: - FrameRate Delegate
    func frameValue(value: String) {
        frameRateBtn.setTitle(value, for: .normal)
        viewModel.selectedFrameRate = Int(value.replacingOccurrences(of: "fps", with: "")) ?? 30
    }
    
    // MARK: - Saved File Button
    @IBAction func savedFileActionBtn(_ sender: UIButton){
        if let ad = interstitial {
            ad.present(from: self)
        } else {
            navigateToSavedFileVC()
        }
    }

    // MARK: - Navigate to SavedFileVC
    func navigateToSavedFileVC() {
        if let vc = storyboard?.instantiateViewController(withIdentifier: "SavedFileVC") as? SavedFileVC {
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }

    // MARK: - Bitrate Popup
    @IBAction func bitrateFileActionBtn(_ sender: UIButton){
        let customAlert = self.storyboard?.instantiateViewController(withIdentifier: "bitratePopupVC") as! bitratePopupVC
        customAlert.delegate = self
        self.present(customAlert, animated: false)
    }
    
    // MARK: - FrameRate Popup
    @IBAction func frameRateActionBtn(_ sender: UIButton){
        let customAlert = self.storyboard?.instantiateViewController(withIdentifier: "frameRatePopupVC") as! frameRatePopupVC
        customAlert.delegate = self
        self.present(customAlert, animated: false)
    }
    
    // MARK: - Pixel Popup
    @IBAction func pixelActionBtn(_ sender: UIButton){
        let customAlert = self.storyboard?.instantiateViewController(withIdentifier: "pixelPopupVC") as! pixelPopupVC
        customAlert.delegate = self
        self.present(customAlert, animated: false)
    }
    
    // MARK: - ProPixel Popup
    @IBAction func pixelProActionBtn(_ sender: UIButton){
        let customAlert = self.storyboard?.instantiateViewController(withIdentifier: "proPixelPopupVC") as! proPixelPopupVC
        customAlert.delegate = self
        self.present(customAlert, animated: false)
    }
    
    // MARK: - Start Recording
    @IBAction func startRecordingActionBtn(_ sender: UIButton){
        if isRecording {
            viewModel.stopRecording { url in
                print("Saved to: \(url?.absoluteString ?? "N/A")")
            }
            sender.setTitle("Start Recording", for: .normal)
            isRecording = false
        } else {
            viewModel.startRecording()
            sender.setTitle("Stop Recording", for: .normal)
            isRecording = true
        }
    }
}

// MARK: - Navigation Delegate
extension HomeTabVC: RecorderNavigationDelegate {
    func showPreview(url: URL) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        if let vc = storyboard.instantiateViewController(withIdentifier: "CustomPreviewViewController") as? CustomPreviewViewController {
            vc.videoURL = url
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
}

// MARK: - Interstitial Delegate
extension HomeTabVC: FullScreenContentDelegate {
    func adDidDismissFullScreenContent(_ ad: any FullScreenPresentingAd) {
        // ✅ Ad dismiss hone ke turant baad next VC push hoga
        navigateToSavedFileVC()
        // ✅ Fir se agla ad load kar le
        loadInterstitialAd()
    }
}
