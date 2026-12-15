//
//  SubmitStoreInfoVC.swift
//  SOP
//
//  Created by Ajay Kumar on 03/02/24.
//  Copyright © 2024 StarTrack. All rights reserved.
//

import UIKit
import DropDown

protocol BackAction: AnyObject {
     func callapi()
}

class SubmitStoreInfoVC: BaseViewController {
    
    
    @IBOutlet var loaderView: UIView!

    @IBOutlet weak var uploadbtn: UIButton!
    @IBOutlet weak var stageText: UITextField!
  //  @IBOutlet weak var consuableText: UITextField!
    @IBOutlet weak var idLbl: UILabel!
    @IBOutlet weak var nameLbl: UILabel!
    @IBOutlet weak var qtyTextFeild: UITextField!
    
    let stageDropDown = DropDown()
    let emplistDropDown = DropDown()
    var getDict = [String: Any]()
   // var employeeList = [[String: Any]]()
    var stageLists = [[String: Any]]()
    weak var delegate: BackAction?
    
    var stagearr = [String]()
    var empArr = [String]()
   // var selectEmpId = String()
    var selectStageId = String()
    
    
    override func viewDidLoad() {
        super.viewDidLoad()

        nameLbl.text = getDict["name"] as? String ?? ""
        idLbl.text = "\(getDict["id"] as? Int ?? 0)"
        uploadbtn.layer.cornerRadius = 8
        self.getSatgeList(itemCode: getDict["item_code"] as? String ?? "")
    }
    
    
    func showStageDropDown() {
        stageDropDown.anchorView = stageText
        stageDropDown.dataSource = stagearr
        stageDropDown.selectionAction = { [unowned self] (index: Int, item: String) in
            print("Selected item: \(item) at index: \(index)")
            self.stageText.text = item
            self.selectStageId = stageLists[index]["id"] as? String ?? ""
            print("dsfd====", self.selectStageId)
            self.updateEmpty()
           // self.getEmployeeListAPI()
        }
        stageDropDown.width = 250
    }
    
    
    func updateEmpty() {
       // self.consuableText.text = ""
       // self.selectEmpId = ""
    }
    
    
    
//    func showEmpDropDown() {
//        emplistDropDown.anchorView = consuableText
//        emplistDropDown.dataSource = empArr
//        emplistDropDown.selectionAction = { [unowned self] (index: Int, item: String) in
//            print("Selected item: \(item) at index: \(index)")
//            self.consuableText.text = item
//            self.selectEmpId = employeeList[index]["id"] as? String ?? ""
//            print("=====",self.selectEmpId)
//        }
//        emplistDropDown.width = 250
//    }
    
    
    
//    //MARK: GET EMPLOYEE LSIT
//    func getEmployeeListAPI() {
//        
//        self.employeeList = []
//        self.empArr.removeAll()
//        let params = ["stage_id" : selectStageId]
//        self.loaderView.isHidden = false
//        NetwokHandler.post(url: .getuserByStageAPI, object: params, completion: { (response, error) in
//            print(response as Any)
//            self.loaderView.isHidden = true
//            if error != nil {
//                self.show(alertWithTitle: "Server Alert", message: error ?? "")
//            }else {
//                if let dataResponse = response {
//                    if let apiError = dataResponse["error"] as? Bool,
//                        !apiError {
//                        if let data = dataResponse["data"] as? [[String:Any]] {
//                            self.employeeList = data
//                        }
//                        for dict in self.employeeList {
//                            let name = dict["fullName"] as? String ?? ""
//                            self.empArr.append(name)
//                        }
//                        self.showEmpDropDown()
//                    } else {
//                        showAlertView(view: self, title: "Server Alert", msg: dataResponse["message"] as? String ?? "Something went wrong, Please try again")
//                    }
//                }
//            }
//        })
//    }

    
    //MARK: GET Stage LIst
    func getSatgeList(itemCode: String) {
        let params = ["item_code" : itemCode]
        self.loaderView.isHidden = false
        NetwokHandler.post(url: .getStageByItemCodeAPI, object: params, completion: { (response, error) in
            self.loaderView.isHidden = true
            if error != nil {
                self.show(alertWithTitle: "Server Alert", message: error ?? "")
            }else {
                if let dataResponse = response {
                    if let apiError = dataResponse["error"] as? Bool,
                        !apiError {
                        if let data = dataResponse["data"] as? [[String:Any]] {
                            self.stageLists = data
                        }
                        for dict in self.stageLists {
                            let name = dict["alias"] as? String ?? ""
                            self.stagearr.append(name)
                        }
                        self.showStageDropDown()
                    } else {
                        showAlertView(view: self, title: "Server Alert", msg: dataResponse["message"] as? String ?? "Something went wrong, Please try again")
                    }
                }
            }
        })
    }
    
    
    func generateParams() -> Dictionary {
        //return ["stage_id" : selectStageId, "assign_value": qtyTextFeild.text ?? "", "employee_id": selectEmpId, "consumable_id" : getDict["id"] as? Int ?? 0]
        return ["stage_id" : selectStageId, "assign_value": qtyTextFeild.text ?? "", "item_code" : getDict["item_code"] as? String ?? ""]
    }
    
    
    
    
    //MARK: GET VENDER LIST FROM API
    func submitData() {
        self.loaderView.isHidden = false
        debugPrint("PARAM== \(generateParams())")
        NetwokHandler.post(url: .addStoreItemAPI, object: generateParams(), completion: { (response, error) in
            self.loaderView.isHidden = true
            if error != nil {
                self.show(alertWithTitle: "Server Alert", message: error ?? "")
            } else {
                if let dataResponse = response {
                    print(dataResponse)
                    if let apiError = dataResponse["error"] as? Bool,
                        !apiError {
                        if let dsatamsg = dataResponse["message"] as? String {
                            showAlertViewWithCompletion(view: self, title: "Alert", msg: "\(dsatamsg)", acceptBlock:  { () in
                                self.delegate?.callapi()
                                self.navigationController?.popViewController(animated: true)
                                
                            })
                        }
                    }else {
                        self.show(alertWithTitle: "Server Alert",
                                  message: dataResponse["message"] as? String ?? "Something went wrong, Please try again")
                    }
                }
            }
        })
    }
    
    

    @IBAction func uplaodAction(_ sender: UIButton) {
        
        if self.selectStageId == "" {
            showAlertView(view: self, title: "Alert", msg: "Please select stage")
        } 
//        else if selectEmpId == "" {
//            showAlertView(view: self, title: "Alert", msg: "Please select user")
//        }
        else if qtyTextFeild.text == "" {
            showAlertView(view: self, title: "Alert", msg: "Please enter quantity.")
        } else if (Double(qtyTextFeild.text ?? "") ?? 0) == 0 {
            showAlertView(view: self, title: "Alert", msg: "Please enter valid quantity")
        } else if Double(getDict["quantity"] as? String ?? "") ?? 0 < (Double(qtyTextFeild.text ?? "") ?? 0) {
            showAlertView(view: self, title: "Alert", msg: "Please enter valid quantity")
        } else {
            submitData()
        }
        
    }
    
    
    @IBAction func backAction(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    
    @IBAction func stageAction(_ sender: UIButton) {
         stageDropDown.show()
    }
    
    
    @IBAction func conusmableAction(_ sender: UIButton) {
        if selectStageId == "" {
            showAlertView(view: self, title: "Alert", msg: "Please select stage first")
            return
        }
        if empArr.count == 0 {
            showAlertView(view: self, title: "Alert", msg: "No user available for selected stage")
        }
        emplistDropDown.show()
    }
}
