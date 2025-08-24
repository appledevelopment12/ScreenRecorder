//
//  MoreTabVC.swift
//  ScreenRecorder
//
//  Created by Rohit on 12/07/25.
//

import UIKit

class MoreTabVC: UIViewController {
    
    @IBOutlet weak var collectionView: UICollectionView!
        
        let data = ["Short", "A little longer text", "Really really long label text to test dynamic cell size", "Tiny"]

        override func viewDidLoad() {
            super.viewDidLoad()

            collectionView.delegate = self
            collectionView.dataSource = self

            collectionView.register(UINib(nibName: "CustomCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: "CustomCollectionViewCell")

            if let layout = collectionView.collectionViewLayout as? UICollectionViewFlowLayout {
                layout.minimumLineSpacing = 10
                layout.minimumInteritemSpacing = 10
                layout.sectionInset = UIEdgeInsets(top: 10, left: 10, bottom: 10, right: 10)
            }
        }
    }

    extension MoreTabVC: UICollectionViewDelegate, UICollectionViewDataSource {

        func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
            return data.count
        }

        func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CustomCollectionViewCell", for: indexPath) as! CustomCollectionViewCell
            cell.label.text = data[indexPath.row]
            return cell
        }
    }

    extension MoreTabVC: UICollectionViewDelegateFlowLayout {

        func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout,
                            sizeForItemAt indexPath: IndexPath) -> CGSize {

            let text = data[indexPath.row]
            let width = (collectionView.frame.width - 40) / 2 // 2 columns
            let dummyLabel = UILabel()
            dummyLabel.text = text
            dummyLabel.font = UIFont.systemFont(ofSize: 16)
            dummyLabel.numberOfLines = 0
            let estimatedSize = dummyLabel.sizeThatFits(CGSize(width: width, height: CGFloat.greatestFiniteMagnitude))
            return CGSize(width: width, height: estimatedSize.height + 20)
        }
    }
