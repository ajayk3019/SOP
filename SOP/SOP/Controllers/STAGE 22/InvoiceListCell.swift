//
//  InvoiceListCell.swift
//  SOP
//
//  Prototype cell "InvoiceListCell" in the InvoiceListVC scene of Main.storyboard.
//

import UIKit

class InvoiceListCell: UITableViewCell {

    @IBOutlet weak var invoiceNoLbl: UILabel!
    @IBOutlet weak var dateLbl: UILabel!
    @IBOutlet weak var viewQRBtn: UIButton!

    var onViewQR: (() -> Void)?

    func configure(invoiceNo: String, dateTime: String, showQRButton: Bool) {
        invoiceNoLbl.text = invoiceNo
        dateLbl.text = dateTime
        viewQRBtn.isHidden = !showQRButton
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        onViewQR = nil
    }

    @IBAction func viewQRAction(_ sender: UIButton) {
        onViewQR?()
    }
}
