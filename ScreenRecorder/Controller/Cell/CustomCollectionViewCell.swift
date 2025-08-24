//
//  CustomCollectionViewCell.swift
//  ScreenRecorder
//
//  Created by Rohit on 12/07/25.
//

import UIKit

class CustomCollectionViewCell: UICollectionViewCell {
    @IBOutlet weak var label: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        contentView.backgroundColor = .systemTeal
        contentView.layer.cornerRadius = 10
    }
}
