//
//  QRCodeViewerVC.swift
//  SOP
//
//  Popup showing an invoice's QR image. Layout lives in Main.storyboard
//  ("QRCodeViewerVC"); presented over full screen from InvoiceListVC.
//

import UIKit
import SDWebImage

class QRCodeViewerVC: UIViewController {

    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var qrImageView: UIImageView!

    var invoiceNo = String()
    var imageURL: URL?

    override func viewDidLoad() {
        super.viewDidLoad()
        titleLbl.text = invoiceNo
        qrImageView.sd_imageIndicator = SDWebImageActivityIndicator.gray
        qrImageView.sd_setImage(with: imageURL)
    }

    @IBAction func closeAction(_ sender: UIButton) {
        dismiss(animated: true)
    }
}
