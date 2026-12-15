//
//  DropdownTableCell.swift
//  SOP
//
//  Created by Ajay kumar on 11/09/22.
//  Copyright © 2022 StarTrack. All rights reserved.
//

import UIKit
import DropDown

protocol SelectFromDropdownDelegate : AnyObject {
    func sendData(stringVal : String, tag : Int)
}


class DropdownTableCell: UITableViewCell {
    
    
    let selectDropDown = DropDown()
    @IBOutlet weak var selectTextField: UITextField!
    var getrowMaterialType = ""
    weak var delegate : SelectFromDropdownDelegate?

    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

    
    func setData(selectmaterial : String) {
        getrowMaterialType = selectmaterial
        showSelectDropDown()
    }
    

    func showSelectDropDown() {
        selectDropDown.anchorView = selectTextField
        if getrowMaterialType == "Thickness" {
            selectDropDown.dataSource = ["3", "10", "12", "16", "18", "20"]
        } else if getrowMaterialType == "Pipe Wall Thickness" {
            selectDropDown.dataSource = ["2", "3", "3.5", "4.2"]
        } else if getrowMaterialType == "Stage" {
            selectDropDown.dataSource = ["12", "13", "14", "15", "16", "18"]
        } else if getrowMaterialType == "Diameter" {
            selectDropDown.dataSource = ["1", "2", "3", "4", "5","10"]
        }
        
        selectDropDown.selectionAction = { [unowned self] (index: Int, item: String) in
            print("Selected item: \(item) at index: \(index)", selectTextField.tag)
              selectTextField.text = item
              self.delegate?.sendData(stringVal: item, tag: selectTextField.tag)
        }
        selectDropDown.width = 250
    }
    
    
    @IBAction func openDropDown(_ sender : UIButton) {
          selectDropDown.show()
    }
}
