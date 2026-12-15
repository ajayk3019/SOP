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

func showAlertViewWithCompletion(view : UIViewController, title : String, msg: String, acceptBlock: @escaping () -> ()) {
       let alert = UIAlertController(title: title, message: msg, preferredStyle: UIAlertController.Style.alert)
       // add an action (button)
       alert.addAction(UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler: { (action: UIAlertAction) in
           acceptBlock()
       }))
       // show the alert
       view.present(alert, animated: true, completion: nil)
}


func showYesNoAlert(title:String, message:String, yesTitle: String, noTitle:String,  controller: UIViewController, acceptBlock: @escaping (Bool) -> ()){

    let alertController = UIAlertController(title: title, message: message, preferredStyle: .alert)
    let acceptButton = UIAlertAction(title: yesTitle, style: .default, handler: { (action: UIAlertAction) in
        acceptBlock(true)
    })
    alertController.addAction(acceptButton)
    let acceptButton1 = UIAlertAction(title: noTitle, style: .cancel, handler: { (action: UIAlertAction) in
        acceptBlock(false)
    })
    alertController.addAction(acceptButton1)
   
    DispatchQueue.main.async {
        controller.present(alertController, animated: true, completion: nil)
    }
}



func showAlertForSelectPlant(from viewController: UIViewController,
               button1Title: String = "Old Plant",
               button2Title: String = "New Plant",
               oldplantSelect: @escaping () -> Void,
               newPlantSelect: @escaping () -> Void) {
    // Create the alert controller
    let alertController = UIAlertController(
        title: "Please select plant",
        message: "",
        preferredStyle: .alert
    )
    // Add the first button
    let firstAction = UIAlertAction(title: button1Title, style: .default) { _ in
        oldplantSelect()
    }
    alertController.addAction(firstAction)
    // Add the second button
    let secondAction = UIAlertAction(title: button2Title, style: .default) { _ in
        newPlantSelect()
    }
    alertController.addAction(secondAction)
    // Present the alert
    viewController.present(alertController, animated: true, completion: nil)
}
