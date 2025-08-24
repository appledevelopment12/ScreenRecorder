import UIKit
import AVFoundation
import AVKit


class CustomPreviewViewController: UIViewController {

    @IBOutlet weak var initialVideoTimelbl: UILabel!
    @IBOutlet weak var endVideoTimelbl: UILabel!
    @IBOutlet weak var slider: UISlider!
    @IBOutlet weak var pausePlaybtn: UIButton!
    @IBOutlet weak var videoView: UIView!

    var videoURL: URL?
    private var player: AVPlayer?
    private var playerLayer: AVPlayerLayer?
    private var timeObserverToken: Any?
    private var isPlaying = false

    override func viewDidLoad() {
        super.viewDidLoad()

        guard let url = videoURL else {
            print("❌ videoURL is nil")
            return
        }

        print("🎥 Video URL: \(url.path)")
        if FileManager.default.fileExists(atPath: url.path) {
            print("✅ File exists at path")
            setupPlayer(with: url)
        } else {
            print("❌ File does not exist at path")
        }
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        player?.play()
        isPlaying = true
        pausePlaybtn.setTitle("Pause", for: .normal)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        playerLayer?.frame = videoView.bounds
    }

    private func setupPlayer(with url: URL) {
        player = AVPlayer(url: url)
        playerLayer = AVPlayerLayer(player: player)
        playerLayer?.videoGravity = .resizeAspect // or .resizeAspectFill

        if let layer = playerLayer {
            videoView.layer.sublayers?.forEach { $0.removeFromSuperlayer() }
            videoView.layer.addSublayer(layer)
        }

        addTimeObserver()
        updateEndTime()
    }

   

    private func addTimeObserver() {
        guard let player = player else { return }
        let interval = CMTime(seconds: 0.5, preferredTimescale: CMTimeScale(NSEC_PER_SEC))

        timeObserverToken = player.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
            guard let self = self else { return }
            let seconds = CMTimeGetSeconds(time)
            self.slider.value = Float(seconds)
            self.initialVideoTimelbl.text = self.formatTime(seconds)
        }
    }

    private func updateEndTime() {
        guard let duration = player?.currentItem?.asset.duration else { return }
        let seconds = CMTimeGetSeconds(duration)
        endVideoTimelbl.text = formatTime(seconds)
        slider.maximumValue = Float(seconds)
    }

    private func formatTime(_ seconds: Float64) -> String {
        let mins = Int(seconds) / 60
        let secs = Int(seconds) % 60
        return String(format: "%02d:%02d", mins, secs)
    }

    @IBAction func pausePlayActionBtn(_ sender: UIButton) {
        guard let player = player else { return }
        if isPlaying {
            player.pause()
            pausePlaybtn.setTitle("Play", for: .normal)
        } else {
            player.play()
            pausePlaybtn.setTitle("Pause", for: .normal)
        }
        isPlaying.toggle()
    }

    @IBAction func videoInfoActionBtn(_ sender: UIButton) {
        if let url = videoURL {
            print("ℹ️ Video URL: \(url)")
        }
    }

    @IBAction func editActionBtn(_ sender: UIButton) {
        // You can implement video trimming/editor here
        print("✂️ Edit button tapped")
    }

    @IBAction func shareActionBtn(_ sender: UIButton) {
        if let url = videoURL {
            let activityVC = UIActivityViewController(activityItems: [url], applicationActivities: nil)
            present(activityVC, animated: true)
        }
    }

    @IBAction func deleteActionBtn(_ sender: UIButton) {
        if let url = videoURL {
            try? FileManager.default.removeItem(at: url)
            navigationController?.popViewController(animated: true)
        }
    }

    deinit {
        if let token = timeObserverToken {
            player?.removeTimeObserver(token)
        }
    }
}
