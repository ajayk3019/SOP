//
//  SelectStage1Option.swift
//  SOP
//
//  Created by Ajay Kumar on 07/01/24.
//  Copyright © 2024 StarTrack. All rights reserved.
//

import UIKit

class SelectStage1Option: UIViewController {
    
    @IBOutlet weak var view1: UIView!
    @IBOutlet weak var view2: UIView!
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view1.layer.cornerRadius = 8
        view1.clipsToBounds = true
        view2.layer.cornerRadius = 8
        view2.clipsToBounds = true
    }
    
    

    @IBAction func rawMaterialAction(_ sender: Any) {
         let vc = self.storyboard?.instantiateViewController(withIdentifier: "AddStockVC") as! AddStockVC
         self.navigationController?.pushViewController(vc, animated: true)
    }
    

    @IBAction func consumnableAction(_ sender: Any) {
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "ConsumableInsertVC") as! ConsumableInsertVC
        self.navigationController?.pushViewController(vc, animated: true)
        
    }
}
