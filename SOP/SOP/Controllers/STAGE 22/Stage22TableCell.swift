//
//  Stage22TableCell.swift
//  SOP
//
//  Created by Ajay kumar on 02/01/23.
//  Copyright © 2023 StarTrack. All rights reserved.
//

import UIKit

class Stage22TableCell: UITableViewCell {
    
    @IBOutlet weak var codeLbl: UILabel!
    @IBOutlet weak var in_dateLbl: UILabel!
    @IBOutlet weak var out_dateLbl: UILabel!
    

    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

}
