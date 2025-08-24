//
//  TabVC.swift
//  ScreenRecorder
//
//  Created by Rohit on 12/07/25.
//

import UIKit

class TabVC: UIViewController {

    @IBOutlet weak var moreContainerView: UIView!
    @IBOutlet weak var homeContainerView: UIView!
    @IBOutlet weak var settingContainerView: UIView!

    
    override func viewDidLoad() {
        super.viewDidLoad()
        moreContainerView.alpha = 0
        homeContainerView.alpha = 1
        settingContainerView.alpha = 0

    }
    @IBAction func tabActionBtn(_ sender: UIButton){
        switch sender.tag {
            
        case 1:
            moreContainerView.alpha = 1
            homeContainerView.alpha = 0
            settingContainerView.alpha = 0
        case 2:
            moreContainerView.alpha = 0
            homeContainerView.alpha = 1
            settingContainerView.alpha = 0
        case 3:
            moreContainerView.alpha = 0
            homeContainerView.alpha = 0
            settingContainerView.alpha = 1
        default:
            print("d")

        }
    }
   
}
