//
//  EmployeetableCell.swift
//  SOP
//
//  Created by Ajay Kumar on 01/11/23.
//  Copyright © 2023 StarTrack. All rights reserved.
//

import UIKit

class EmployeetableCell: UITableViewCell {
    
    @IBOutlet weak var namelbl: UILabel!
    @IBOutlet weak var emp_idLbl: UILabel!
    @IBOutlet weak var statusLbl: UILabel!
    @IBOutlet weak var actionBtn: UIButton!

    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }

}
