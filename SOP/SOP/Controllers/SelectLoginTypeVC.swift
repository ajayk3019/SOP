//
//  SelectLoginTypeVC.swift
//  SOP
//
//  Created by Ajay kumar on 30/12/22.
//  Copyright © 2022 StarTrack. All rights reserved.
//

import UIKit

class SelectLoginTypeVC: UIViewController {

    @IBOutlet weak var view1: UIView!
    @IBOutlet weak var view2: UIView!
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view1.layer.cornerRadius = 8
        view1.clipsToBounds = true
        view2.layer.cornerRadius = 8
        view2.clipsToBounds = true
    }
    

    @IBAction func tillStage21(_ sender: UIButton) {
        gotoLoginScreen(tag: false)
    }
    
    @IBAction func stage22Login(_ sender: UIButton) {
        gotoLoginScreen(tag: true)
    }
    
    
    func gotoLoginScreen(tag: Bool) {
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "LoginViewController") as! LoginViewController
        vc.isforStage22 = tag
        self.navigationController?.pushViewController(vc, animated: true)
    }
}
