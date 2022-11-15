//
//  TextFieldTableCell.swift
//  SOP
//
//  Created by Ajay kumar on 09/09/22.
//  Copyright © 2022 StarTrack. All rights reserved.
//

import UIKit

protocol updateTextDelegate : AnyObject {
    func sendDataofText(text : String, tag : Int)
}

class TextFieldTableCell: UITableViewCell, UITextFieldDelegate {
    
    @IBOutlet weak var textfield : UITextField!
    weak var delegate : updateTextDelegate?
        
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        
        textfield.addTarget(self, action: #selector(updateTextvalue), for: .editingChanged)
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    
    @objc func updateTextvalue() {
        delegate?.sendDataofText(text: textfield.text ?? "", tag: textfield.tag)
    }

    
    // UITextFieldDelegate
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        // User finished typing (hit return): hide the keyboard.
//        textField.resignFirstResponder()
        return true
    }
}
