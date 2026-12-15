//
//  ConsumableInsertVC.swift
//  SOP
//
//  Created by Ajay Kumar on 07/01/24.
//  Copyright © 2024 StarTrack. All rights reserved.
//

import UIKit
import DropDown


class ConsumableInsertVC:  BaseViewController {
    
    
    @IBOutlet var loaderView: UIView!
    @IBOutlet weak var invoiceTxt: UITextField!
    @IBOutlet weak var qtyText: UITextField!
    @IBOutlet weak var consumableText: UITextField!
    
    @IBOutlet weak var vendarText: UITextField!
    @IBOutlet weak var uploadbtn: UIButton!
    
    var allConsumableList = [[String: Any]]()
    var allvendarList = [[String: Any]]()
    let selctConsuableDropDown = DropDown()
    let selctVendarDropDown = DropDown()
    var consuableList = [String]()
    var vendarlistDrop = [String]()
    var selectVendarid = String()
    var selectConsuableaid = String()

    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        uploadbtn.layer.cornerRadius = 8
        uploadbtn.clipsToBounds = true
        
        getConsumableDropDownLsitAPI()
        getVendarDropDownLsitAPI()
    }
    
    
    
    //MARK: GET VENDER LIST FROM API
    func getConsumableDropDownLsitAPI() {
        self.loaderView.isHidden = false
         NetwokHandler.get(url: .getConsumableList) { (response, error) in
            self.loaderView.isHidden = true
            if error != nil {
                showAlertView(view: self, title: "Server Alert", msg: error ?? "")
            } else {
                if let dataResponse = response {
                    if let apiError = dataResponse["error"] as? Bool,
                        !apiError {
                        if let data = dataResponse["data"] as? [String:Any] {
                            self.allConsumableList = data["raw_material_list"] as? [[String:Any]] ?? []
                            for data in self.allConsumableList {
                                let name = data["name"] as? String ?? ""
                                self.consuableList.append(name)
                            }
                            print(self.consuableList)
                            self.showSelectDropDown()
                        }
                    } else {
                        showAlertView(view: self, title: "Server Alert", msg: dataResponse["message"] as? String ?? "Something went wrong, Please try again")
                    }
                }
            }
        }
    }
    
    
    //MARK: GET VENDER LIST FROM API
    func getVendarDropDownLsitAPI() {
        self.loaderView.isHidden = false
         NetwokHandler.get(url: .getAllVendarList) { (response, error) in
            self.loaderView.isHidden = true
            if error != nil {
                showAlertView(view: self, title: "Server Alert", msg: error ?? "")
            } else {
                if let dataResponse = response {
                    if let apiError = dataResponse["error"] as? Bool,
                        !apiError {
                        if let data = dataResponse["data"] as? [String:Any] {
                            self.allvendarList = data["vendor_list"] as? [[String:Any]] ?? []
                            for data in self.allvendarList {
                                let name = data["name"] as? String ?? ""
                                self.vendarlistDrop.append(name)
                            }
                            print(self.vendarlistDrop)
                            self.showVendarSelectDropDown()
                        }
                    } else {
                        showAlertView(view: self, title: "Server Alert", msg: dataResponse["message"] as? String ?? "Something went wrong, Please try again")
                    }
                }
            }
        }
    }


    
    func showSelectDropDown() {
        selctConsuableDropDown.anchorView = consumableText
        selctConsuableDropDown.dataSource = consuableList
        selctConsuableDropDown.selectionAction = { [unowned self] (index: Int, item: String) in
            print("Selected item: \(item) at index: \(index)")
            print(allConsumableList[index]["id"] as? Int ?? 0)
            selectConsuableaid = "\(allConsumableList[index]["id"] as? Int ?? 0)"
            consumableText.text = item
        }
        selctConsuableDropDown.width = 250
    }
    

    
    func showVendarSelectDropDown() {
        selctVendarDropDown.anchorView = vendarText
        selctVendarDropDown.dataSource = vendarlistDrop
        selctVendarDropDown.selectionAction = { [unowned self] (index: Int, item: String) in
            print("Selected item: \(item) at index: \(index)")
            print(allvendarList[index]["id"] as? Int ?? 0)
            selectVendarid = "\(allvendarList[index]["id"] as? Int ?? 0)"
            vendarText.text = item
        }
        selctVendarDropDown.width = 250
    }
    
    
    
    //MARK: LOGOUT FROM APP
    @IBAction func logoutAction(_ sender: UIButton) {
        UserDefaults.standard.removeObject(forKey: "stageName")
        UserDefaults.standard.removeObject(forKey: "kUserId")
        UserDefaults.standard.removeObject(forKey: "kUserStage")
        APPDELEGATE.goBackOnLOgin()
    }
    
    
    @IBAction func backAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
   
    
    @IBAction func selectVendarAction(_ sender: Any) {
          selctVendarDropDown.show()
    }
    
    
    @IBAction func selectConsumableAction(_ sender: Any) {
         selctConsuableDropDown.show()
    }
    
    
    @IBAction func insertDataAction(_ sender: Any) {
        
        if consumableText.text == "" {
            showAlertView(view: self, title: "Alert", msg: "Please select consumable")
        } else if vendarText.text == "" {
            showAlertView(view: self, title: "Alert", msg: "Please select vendar")
        } else if qtyText.text == "" {
            showAlertView(view: self, title: "Alert", msg: "Please enter quantity number")
        } else if invoiceTxt.text == "" {
            showAlertView(view: self, title: "Alert", msg: "Please enter invoice number")
        } else {
            insertConsumable()
        }
    }
    
    
    func generateParams() -> Dictionary {
        return ["quantity" : qtyText.text ?? "", "invoice_no": invoiceTxt.text ?? "", "vendor": selectVendarid, "id" : selectConsuableaid]
    }
    
    
    
    //MARK: GET VENDER LIST FROM API
    func insertConsumable() {
        self.loaderView.isHidden = false
        NetwokHandler.post(url: .insertConsumableInputRaw, object: generateParams(), completion: { (response, error) in
            self.loaderView.isHidden = true
            if error != nil {
                self.show(alertWithTitle: "Server Alert", message: error ?? "")
            }else {
                if let dataResponse = response {
                    print(dataResponse)
                    if let apiError = dataResponse["error"] as? Bool,
                        !apiError {
                        if let dsatamsg = dataResponse["message"] as? String {
                            showAlertView(view: self, title: "Alert", msg: "\(dsatamsg)")
                            self.emptyall()
                        }
                    }else {
                        self.show(alertWithTitle: "Server Alert",
                                  message: dataResponse["message"] as? String ?? "Something went wrong, Please try again")
                    }
                }
            }
        })
    }
    
    
    func emptyall() {
        invoiceTxt.text = ""
        qtyText.text = ""
        consumableText.text = ""
        vendarText.text = ""
        selectVendarid = ""
        selectConsuableaid = ""
    }
    
    
}
