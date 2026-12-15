//
//  DashboardHeaderCell.swift
//  SOP
//
//  Created by Ajay kumar on 27/04/23.
//  Copyright © 2023 StarTrack. All rights reserved.
//

import UIKit

class DashboardHeaderCell: UITableViewCell {
    
    @IBOutlet weak var jobidLbl : UILabel!
    @IBOutlet weak var timeinLbl : UILabel!
    @IBOutlet weak var timeoutlbl : UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

}
