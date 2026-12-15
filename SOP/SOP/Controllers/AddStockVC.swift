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
    @IBOutlet weak var upload_doc: UIButton!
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
    var selectVenderType = ""
    
    var rawMaterialList = [String]()
    var allRawMaterialList = [[String: Any]]()
    var selectRawMaterialID = ""
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        nextBtn.layer.cornerRadius = 8
        nextBtn.clipsToBounds = true
        upload_doc.layer.cornerRadius = 8
        upload_doc.clipsToBounds = true
        
        IncaseFittingHeightContraint.constant = 0
        topContraint.constant = 0
        selectsecondView.isHidden = true
        self.navigationController?.setNavigationBarHidden(true, animated: true)

        //getVenderListAPI()
//        self.showSelectDropDown()
        
        self.getRawMaterialDropDownLsitAPI()
    }
    
    
    @IBAction func backAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    
    //MARK: GET VENDER LIST FROM API
    func getRawMaterialDropDownLsitAPI() {
        self.loaderView.isHidden = false
         NetwokHandler.get(url: .getRawMaterialDropDownList) { (response, error) in
            self.loaderView.isHidden = true
            if error != nil {
                showAlertView(view: self, title: "Server Alert", msg: error ?? "")
            } else {
                if let dataResponse = response {
                    if let apiError = dataResponse["error"] as? Bool,
                        !apiError {
                        if let data = dataResponse["data"] as? [String:Any] {
                            debugPrint(data)
                            self.allRawMaterialList = data["raw_material_list"] as? [[String:Any]] ?? []
                            for data in self.allRawMaterialList {
                                let name = data["name"] as? String ?? ""
                                self.rawMaterialList.append(name)
                            }
                            print(self.rawMaterialList)
                            self.showSelectDropDown()
                        }
                    } else {
                        showAlertView(view: self, title: "Server Alert", msg: dataResponse["message"] as? String ?? "Something went wrong, Please try again")
                    }
                }
            }
        }
    }
    
    
    func showSelectDropDown() {
        selctrowDropDown.anchorView = selectRowTextField
    //  selctrowDropDown.dataSource  = ["Coil", "Primer", "Paint", "Pipe", "Stiffner", "Fittings"]
        selctrowDropDown.dataSource = rawMaterialList
        selctrowDropDown.selectionAction = { [unowned self] (index: Int, item: String) in
            print("Selected item: \(item) at index: \(index)")
            self.getRowID(index: index)
            let value = allRawMaterialList[index]["type"] as? String ?? ""
            self.selectVenderType = value
            self.selectRawMaterialID = "\(allRawMaterialList[index]["id"] as? Int ?? 0)"
            if value.capitalized != "Fittings" && value.capitalized != "Flange" {
               // let arr = ["Jennex", "Posco"]
                self.selectRowTextField.text = item
                self.selectVenderField.text = ""
                self.selectfittingtypeField.text = ""
                IncaseFittingHeightContraint.constant = 0
                topContraint.constant = 0
                selectsecondView.isHidden = true
            }
            else  {  //if index == 5 {
                IncaseFittingHeightContraint.constant = 52
                topContraint.constant = 25
                selectsecondView.isHidden = false
                self.selectRowTextField.text = item
                if value.capitalized == "Flange" {
                    self.selectfittingtypeField.placeholder = "Select Flange type"
                } else {
                    self.selectfittingtypeField.placeholder = "Select fittings type"
                }
                self.selectVenderField.text = ""
                self.showSelectFittingTypeDropDown()
            }
//        else {
//                IncaseFittingHeightContraint.constant = 0
//                topContraint.constant = 0
//                selectsecondView.isHidden = true
//                self.selectRowTextField.text = item
//                self.selectVenderField.text = ""
//                self.selectfittingtypeField.text = ""
//                self.showSelectVenderDropDown(arr: venderArr)
//            }
        }
        selctrowDropDown.width = 250
    }
    
    
    @IBAction func uplaodDocumentAction(_ sender: Any) {
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "EmployelistVC") as! EmployelistVC
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    
    
    func showSelectVenderDropDown() {
        selectVenderDropDown.anchorView = selectVenderField
        selectVenderDropDown.dataSource = venderArr
        selectVenderDropDown.selectionAction = { [unowned self] (index: Int, item: String) in
            print("Selected item: \(item) at index: \(index)")
            self.selectVenderField.text = item
        }
        selectVenderDropDown.width = 250
    }
    
    
    func getRowID(index: Int) {
          print("ID====INT \(allRawMaterialList[index]["id"] as? Int ?? 0)")
          self.getVenderListAPI(id: "\(allRawMaterialList[index]["id"] as? Int ?? 0)")
    }
    
    
    func showSelectFittingTypeDropDown() {
        selectFittingsTypeDropDown.anchorView = selectfittingtypeField
        selectFittingsTypeDropDown.dataSource = ["End Plate", "HR Plate", "Weldable Sockets round bar 36mm", "Hex Bar 30mm"]
        selectFittingsTypeDropDown.selectionAction = { [unowned self] (index: Int, item: String) in
            print("Selected item: \(item) at index: \(index)")
            self.selectfittingtypeField.text = item
            self.showSelectVenderDropDown()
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
        UserDefaults.standard.removeObject(forKey: "kUserStage")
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
            if (selectVenderType.capitalized == "Fittings" || selectVenderType.lowercased() == "flange" ) && selectfittingtypeField.text ?? "" == ""  {
                self.show(alertWithTitle: "SOP", message: "Please select fitting type")
                return
            }
            let nextvc = self.storyboard?.instantiateViewController(withIdentifier: "UpdateStockDetailsVC") as! UpdateStockDetailsVC
            nextvc.selectvender = selectVenderField.text ?? ""
            //nextvc.selectRowmaterial = selectRowTextField.text ?? ""
            if selectVenderType.lowercased() == "flange" {
                nextvc.selectRowmaterial = "Fittings"
            } else {
                nextvc.selectRowmaterial = selectVenderType.capitalized
            }
            nextvc.fittingType = selectfittingtypeField.text ?? ""
            nextvc.delegate = self
            nextvc.selectRawMaterialID = self.selectRawMaterialID
            self.navigationController?.pushViewController(nextvc, animated: true)
        }
    }
    
    
    func generateParams(id: String) -> Dictionary {
        return ["raw_id" : id]
    }
    
    
    
    //MARK: GET VENDER LIST FROM API
    func getVenderListAPI(id: String) {
        self.loaderView.isHidden = false
        NetwokHandler.post(url: .getVenderApi, object: generateParams(id: id), completion: { (response, error) in
         //NetwokHandler.get(url: .getVenderApi) { (response, error) in
            self.loaderView.isHidden = true
            if error != nil {
                self.show(alertWithTitle: "Server Alert", message: error ?? "")
            }else {
                if let dataResponse = response {
                    print(dataResponse)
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
                                self.showSelectVenderDropDown()
                            }
                        }
                    }else {
                        self.show(alertWithTitle: "Server Alert",
                                  message: dataResponse["message"] as? String ?? "Something went wrong, Please try again")
                    }
                }
            }
        })
    }

    
}
