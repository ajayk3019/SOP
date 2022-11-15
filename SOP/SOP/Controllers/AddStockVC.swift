//
//  AddStockVC.swift
//  SOP
//
//  Created by Ajay kumar on 07/09/22.
//  Copyright © 2022 StarTrack. All rights reserved.
//

import UIKit
import DropDown

class AddStockVC: BaseViewController, SuccessFullyAddedDelegate {
    

    func send_confirmation() {
        self.selectfittingtypeField.text = ""
        self.selectRowTextField.text = ""
        self.selectVenderField.text = ""
        self.IncaseFittingHeightContraint.constant = 0
        self.topContraint.constant = 0
        self.selectsecondView.isHidden = true
    }
    

    
    @IBOutlet weak var nextBtn: UIButton!
    let selctrowDropDown = DropDown()
    let selectVenderDropDown = DropDown()
    let selectFittingsTypeDropDown = DropDown()
    @IBOutlet weak var selectRowTextField: UITextField!
    @IBOutlet weak var selectVenderField: UITextField!
    @IBOutlet weak var selectfittingtypeField: UITextField!
    @IBOutlet var loaderView: UIView!
    var getVenderList = [[String : Any]]()
    
    @IBOutlet weak var selectsecondView: CustomView!
    @IBOutlet weak var topContraint: NSLayoutConstraint!
    @IBOutlet weak var IncaseFittingHeightContraint: NSLayoutConstraint!
    var venderArr = [String]()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        nextBtn.layer.cornerRadius = 8
        nextBtn.clipsToBounds = true
        
        IncaseFittingHeightContraint.constant = 0
        topContraint.constant = 0
        selectsecondView.isHidden = true
        getVenderListAPI()
        self.showSelectDropDown()
    }
    
    
    func showSelectDropDown() {
        selctrowDropDown.anchorView = selectRowTextField
        selctrowDropDown.dataSource = ["Coil", "Primer", "Paint", "Pipe", "Stiffner", "Fittings"]
        selctrowDropDown.selectionAction = { [unowned self] (index: Int, item: String) in
            print("Selected item: \(item) at index: \(index)")
            if index == 0 {
                let arr = ["Jennex", "Posco"]
                self.showSelectVenderDropDown(arr: arr)
                self.selectRowTextField.text = item
                self.selectVenderField.text = ""
                self.selectfittingtypeField.text = ""
                IncaseFittingHeightContraint.constant = 0
                topContraint.constant = 0
                selectsecondView.isHidden = true
            } else if index == 5 {
                IncaseFittingHeightContraint.constant = 52
                topContraint.constant = 25
                selectsecondView.isHidden = false
                self.selectRowTextField.text = item
                self.selectVenderField.text = ""
                self.selectfittingtypeField.text = ""
                self.showSelectFittingTypeDropDown()
            } else {
                IncaseFittingHeightContraint.constant = 0
                topContraint.constant = 0
                selectsecondView.isHidden = true
                self.selectRowTextField.text = item
                self.selectVenderField.text = ""
                self.selectfittingtypeField.text = ""
                self.showSelectVenderDropDown(arr: venderArr)
            }
        }
        selctrowDropDown.width = 250
    }
    
    
    
    func showSelectVenderDropDown(arr : [String]) {
        selectVenderDropDown.anchorView = selectVenderField
        selectVenderDropDown.dataSource = arr
        selectVenderDropDown.selectionAction = { [unowned self] (index: Int, item: String) in
            print("Selected item: \(item) at index: \(index)")
            self.selectVenderField.text = item
        }
        selectVenderDropDown.width = 250
    }
    
    
    func showSelectFittingTypeDropDown() {
        selectFittingsTypeDropDown.anchorView = selectfittingtypeField
        selectFittingsTypeDropDown.dataSource = ["End Plate", "HR Plate", "Weldable Sockets round bar 36mm", "Hex Bar 30mm"]
        selectFittingsTypeDropDown.selectionAction = { [unowned self] (index: Int, item: String) in
            print("Selected item: \(item) at index: \(index)")
            self.selectfittingtypeField.text = item
            self.showSelectVenderDropDown(arr: venderArr)
        }
        selectFittingsTypeDropDown.width = 250
    }
    

    
    //MARK: SHOW SELECT ROW MATERIAL
    @IBAction func selectRowMaterial(_ sender: UIButton) {
           selctrowDropDown.show()
    }
    
    
    //MARK: SHOW SELECT ROW MATERIAL
    @IBAction func selectFittingType(_ sender: UIButton) {
        selectFittingsTypeDropDown.show()
    }

    
    //MARK: NEXT ACTION
    @IBAction func selectVenderAction(_ sender: UIButton) {
        selectVenderDropDown.show()
    }
    
    
    //MARK: LOGOUT FROM APP
    @IBAction func logoutAction(_ sender: UIButton) {
        UserDefaults.standard.removeObject(forKey: "stageName")
        UserDefaults.standard.removeObject(forKey: "kUserId")
        APPDELEGATE.goBackOnLOgin()
    }
    
    
    //MARK: NEXT ACTION
    @IBAction func nextAction(_ sender: UIButton) {
        if selectRowTextField.text == "" || selectVenderField.text == "" {
            if selectRowTextField.text == "" {
                self.show(alertWithTitle: "SOP", message: "Please select row material")
                return
            }
            if selectVenderField.text == "" {
                self.show(alertWithTitle: "SOP", message: "Please select Vender")
                return
            }
        } else {
            let nextvc = self.storyboard?.instantiateViewController(withIdentifier: "UpdateStockDetailsVC") as! UpdateStockDetailsVC
            nextvc.selectvender = selectVenderField.text ?? ""
            nextvc.selectRowmaterial = selectRowTextField.text ?? ""
            nextvc.fittingType = selectfittingtypeField.text ?? ""
            nextvc.delegate = self
            self.navigationController?.pushViewController(nextvc, animated: true)
        }
    }
    

    
    
    //MARK: GET VENDER LIST FROM API
    func getVenderListAPI() {
        self.loaderView.isHidden = false
         NetwokHandler.get(url: .getVenderApi) { (response, error) in
            self.loaderView.isHidden = true
            if error != nil {
                self.show(alertWithTitle: "Server Alert", message: error ?? "")
            }else {
                // SafeCasting Response
                if let dataResponse = response {
//                    print(dataResponse)
                    if let apiError = dataResponse["error"] as? Bool,
                        !apiError {
                        if let data = dataResponse["data"] as? [String:Any] {
                            if let supplierList = data["supplier_list"] as? [[String : Any]] {
                                self.getVenderList = supplierList
                                print(self.getVenderList)
                                var arrList = [String]()
                                for list in self.getVenderList {
                                    arrList.append(list["name"] as? String ?? "")
                                }
                                self.venderArr = arrList
                            }
                        }
                    }else {
                        self.show(alertWithTitle: "Server Alert",
                                  message: dataResponse["message"] as? String ?? "Something went wrong, Please try again")
                    }
                }
            }
        }
    }

    
}
