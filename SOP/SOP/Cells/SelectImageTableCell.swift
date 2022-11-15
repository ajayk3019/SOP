//
//  SelectImageTableCell.swift
//  SOP
//
//  Created by Ajay kumar on 09/09/22.
//  Copyright © 2022 StarTrack. All rights reserved.
//

import UIKit

class SelectImageTableCell: UITableViewCell {
    
    @IBOutlet weak var titleLbl : UILabel!
    @IBOutlet weak var imagePathLbl : UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
   

}
