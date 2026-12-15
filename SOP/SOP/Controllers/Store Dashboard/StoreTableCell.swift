//
//  StoreTableCell.swift
//  SOP
//
//  Created by Ajay Kumar on 03/02/24.
//  Copyright © 2024 StarTrack. All rights reserved.


import UIKit

class StoreTableCell: UITableViewCell {
    
    
    @IBOutlet weak var qtyLbl: UILabel!
    @IBOutlet weak var nameLbl: UILabel!
    @IBOutlet weak var itemcodeLbl: UILabel!
    @IBOutlet weak var assignBtn: UIButton!
    

    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        
        assignBtn.layer.cornerRadius = 8
        assignBtn.clipsToBounds = true
        
    }
    
    

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

}
