//
//  CommonClass.swift
//  SOP
//
//  Created by Ajay kumar on 11/09/22.
//  Copyright © 2022 StarTrack. All rights reserved.
//

import Foundation
import UIKit


func showAlertView(view : UIViewController, title : String, msg: String) {
       let alert = UIAlertController(title: title, message: msg, preferredStyle: UIAlertController.Style.alert)
       // add an action (button)
       alert.addAction(UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler: nil))
       // show the alert
       view.present(alert, animated: true, completion: nil)
}
