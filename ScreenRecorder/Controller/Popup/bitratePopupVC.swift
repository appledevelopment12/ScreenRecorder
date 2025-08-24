//
//  bitratePopupVC.swift
//  ScreenRecorder
//
//  Created by Rohit on 12/07/25.
//

import UIKit
protocol Bitrate:NSObject{
    func bitrateValue(value:String)
}
class bitratePopupVC: UIViewController {

    @IBOutlet weak var popupView: UIView!
    @IBOutlet weak var tableView: UITableView!
    var arr = ["12 Mbps","10 Mbps","8 Mbps","7 Mbps","2 Mbps","1.5 Mbps"]
    var delegate:Bitrate?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.delegate = self
        tableView.dataSource = self
        tableView.isScrollEnabled = false
        tableView.register(UINib(nibName: "popupTableCell", bundle: nil), forCellReuseIdentifier: "popupTableCell")
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleTapOutsideFilterView(_:)))
        tapGesture.cancelsTouchesInView = false
        self.view.addGestureRecognizer(tapGesture)        // Do any additional setup after loading the view.
        let panGesture = UIPanGestureRecognizer(target: self, action: #selector(handlePanGesture(_:)))
                popupView.addGestureRecognizer(panGesture)
    }
    @IBAction func cancelBtn(_ sender: UIButton){
        self.dismiss(animated: false)
    }
    @objc private func handleTapOutsideFilterView(_ gesture: UITapGestureRecognizer) {
        let tapLocation = gesture.location(in: self.view)
        self.view.endEditing(true)
        if !popupView.frame.contains(tapLocation) {
            self.dismiss(animated: false, completion: nil)
        }
    }
    @objc private func handlePanGesture(_ gesture: UIPanGestureRecognizer) {
            let translation = gesture.translation(in: popupView)
            
            if gesture.state == .changed {
                if translation.y > 0 { // Swipe down
                    popupView.transform = CGAffineTransform(translationX: 0, y: translation.y)
                }
            } else if gesture.state == .ended {
                if translation.y > 100 { // threshold to dismiss
                    self.dismiss(animated: false, completion: nil)
                } else {
                    // Animate back if not passed threshold
                    UIView.animate(withDuration: 0.2) {
                        self.popupView.transform = .identity
                    }
                }
            }
        }
}
extension  bitratePopupVC:UITableViewDelegate,UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return arr.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "popupTableCell") as! popupTableCell
        cell.lbl.text = arr[indexPath.row]
        cell.selectionStyle = .none
        return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        print("hii")
        delegate?.bitrateValue(value: arr[indexPath.row])
        self.dismiss(animated: false)
    }
    
}
