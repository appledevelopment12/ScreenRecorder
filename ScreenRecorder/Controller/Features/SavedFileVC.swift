//
//  SavedFileVC.swift
//  ScreenRecorder
//
//  Created by Rohit on 12/07/25.
//

import UIKit
import AVFoundation

class SavedFileVC: UIViewController {

    @IBOutlet weak var listTable: UITableView!
    var recordings: [URL] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        listTable.delegate = self
        listTable.dataSource = self
        listTable.register(UINib(nibName: "historyCell", bundle: nil), forCellReuseIdentifier: "historyCell")
        listTable.separatorStyle = .none
        loadRecordings()
    }
    private func loadRecordings() {
        let tempDir = FileManager.default.temporaryDirectory
        do {
            let files = try FileManager.default.contentsOfDirectory(at: tempDir, includingPropertiesForKeys: nil, options: [])
            recordings = files.filter { $0.pathExtension == "mov" }.sorted { $0.lastPathComponent > $1.lastPathComponent }
            listTable.reloadData()
        } catch {
            print("❌ Failed to fetch recordings: \(error)")
        }
    }

    
}
extension SavedFileVC:UITableViewDelegate,UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return recordings.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = listTable.dequeueReusableCell(withIdentifier: "historyCell", for: indexPath) as! historyCell
        let fileURL = recordings[indexPath.row]
        
        cell.recordedTitleLbl.text = fileURL.lastPathComponent
        // Optional: Thumbnail
        cell.videoView.layer.sublayers?.forEach { $0.removeFromSuperlayer() }
        let player = AVPlayer(url: fileURL)
        let playerLayer = AVPlayerLayer(player: player)
        playerLayer.frame = cell.videoView.bounds
        playerLayer.videoGravity = .resizeAspect
        cell.videoView.layer.addSublayer(playerLayer)
        cell.selectionStyle = .none
        return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let previewVC = storyboard?.instantiateViewController(withIdentifier: "CustomPreviewViewController") as! CustomPreviewViewController
        previewVC.videoURL = recordings[indexPath.row]
        self.navigationController?.pushViewController(previewVC, animated: true)
    }
}
