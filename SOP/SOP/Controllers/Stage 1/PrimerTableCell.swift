//
//  PrimerTableCell.swift
//  SOP
//
//  Created by Ajay Kumar on 24/09/24.
//  Copyright © 2024 StarTrack. All rights reserved.
//

import UIKit

protocol updateBatchTextDelegate : AnyObject {
    func sendbatchText(text : String, tag : Int)
}

protocol updateQtyTextDelegate : AnyObject {
    func sendQtyofText(text : String, tag : Int)
}


class PrimerTableCell: UITableViewCell {
    
    @IBOutlet weak var crossbtn: UIButton!
    @IBOutlet weak var batch_no_text_field: UITextField!
    @IBOutlet weak var qty_text_field: UITextField!
    @IBOutlet weak var date_text_field: UITextField!
    @IBOutlet weak var select_date_btn: UIButton!
    weak var batch_delegate : updateBatchTextDelegate?
    weak var qty_delegate : updateQtyTextDelegate?


    override func awakeFromNib() {
        super.awakeFromNib()
        
        batch_no_text_field.addTarget(self, action: #selector(updateBatchTextvalue), for: .editingChanged)
        qty_text_field.addTarget(self, action: #selector(updateQtyTextvalue), for: .editingChanged)
    }

    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    
    @objc func updateBatchTextvalue() {
        batch_delegate?.sendbatchText(text: batch_no_text_field.text ?? "", tag: batch_no_text_field.tag)
    }
    
    
    @objc func updateQtyTextvalue() {
        qty_delegate?.sendQtyofText(text: qty_text_field.text ?? "", tag: qty_text_field.tag)
    }

    
    // UITextFieldDelegate
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        return true
    }
}
