//
//  EmployeeDetailsVC.swift
//  SOP
//
//  Created by Ajay Kumar on 01/11/23.
//  Copyright © 2023 StarTrack. All rights reserved.
//

import UIKit
import DropDown


class EmployeeDetailsVC: UIViewController {
    
    var getEmpId = String()
    @IBOutlet var loaderView: UIView!
    
    @IBOutlet weak var employeeName: UITextField!
    @IBOutlet weak var fullname: UITextField!
    @IBOutlet weak var phoneTxt: UITextField!
    @IBOutlet weak var primaryStageText: UITextField!
    @IBOutlet weak var empIdText: UITextField!
    @IBOutlet weak var categoryId: UITextField!
    @IBOutlet weak var empypeText: UITextField!
    @IBOutlet weak var nextbtn: UIButton!

    @IBOutlet weak var selectDocText: UITextField!
    var joininglatterlist = [String]()
    var trainingrecordlist = [String]()
    var securitySlipList = [String]()
    var salarySlipList = [String]()
    var rfidList = [String]()
    var rentAggrement_List = [String]()
    var pancard_list = [String]()
    var govt_idlist = [String]()
    var esicList = [String]()
    var educate_cer_list = [String]()
    var bankproofList = [String]()
    
    let docDropDown = DropDown()
    
    let docArr = ["Joining Latter",
                  "ESIC Pehchan card",
                  "Govt ID card",
                  "Numbered Side Photo of RFID Card",
                  "Rent agreement",
                  "Salary Slip",
                  "Security Slip",
                  "Training Record",
                  "Pancard",
                  "Education Certificate",
                  "Bank Proof"]
    
    var getEmpDetails = [String : Any]()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        nextbtn.layer.cornerRadius = 5
        nextbtn.clipsToBounds = true
        
        employeeName.text = getEmpDetails["employerName"] as? String ?? ""
        fullname.text = getEmpDetails["fullName"] as? String ?? ""
        phoneTxt.text = getEmpDetails["phone"] as? String ?? ""
        primaryStageText.text = getEmpDetails["primary_stage"] as? String ?? ""
        empIdText.text = getEmpDetails["employeeId"] as? String ?? ""
        categoryId.text = getEmpDetails["category"] as? String ?? ""
        empypeText.text = getEmpDetails["employee_type"] as? String ?? ""
        showDropDown()
    }
    
    
    func showDropDown() {
        docDropDown.anchorView = selectDocText
        docDropDown.dataSource = docArr
        docDropDown.selectionAction = { [unowned self] (index: Int, item: String) in
            self.selectDocText.text = item
        }
        docDropDown.width = 250
    }
    
    
    override func viewWillAppear(_ animated: Bool) {
        self.getemployeeDetails(id: getEmpId)
    }
    
    
    func generateParams(id: String) -> Dictionary {
        return ["empId" : id]
    }
    
    
    @IBAction func Nextbtn(_ sender: Any) {
        
        if self.selectDocText.text ?? "" == "" {
            showAlertView(view: self, title: "Alert", msg: "Please select any one from dropdown")
            return
        }
        
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "EmpDocumentUploadVC") as! EmpDocumentUploadVC
        vc.emp_id = getEmpId
        vc.selectDropDownValue = self.selectDocText.text ?? ""
        if selectDocText.text == "Joining Latter" {
            vc.previousImages = self.joininglatterlist
        } else if selectDocText.text == "ESIC Pehchan card"  {
            vc.previousImages = self.esicList
        } else if selectDocText.text == "Govt ID card"  {
            vc.previousImages = self.govt_idlist
        } else if selectDocText.text == "Numbered Side Photo of RFID Card"  {
            vc.previousImages = self.rfidList
        } else if selectDocText.text == "Rent agreement"  {
            vc.previousImages = self.rentAggrement_List
        } else if selectDocText.text == "Salary Slip"  {
            vc.previousImages = self.salarySlipList
        } else if selectDocText.text == "Security Slip"  {
            vc.previousImages = self.securitySlipList
        } else if selectDocText.text == "Training Record"  {
            vc.previousImages = self.trainingrecordlist
        } else if selectDocText.text == "Pancard"  {
            vc.previousImages = self.pancard_list
        } else if selectDocText.text == "Education Certificate"  {
            vc.previousImages = self.educate_cer_list
        } else if selectDocText.text == "Bank Proof"  {
            vc.previousImages = self.bankproofList
        }
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    
    
    @IBAction func showDropDown(_ sender: Any) {
        docDropDown.show()
    }
    
    //MARK: GET EMPLOYEE DETAILS
    
    func getemployeeDetails(id: String) {
        self.loaderView.isHidden = false
        NetwokHandler.post(url: .getEmployeeDetails, object: generateParams(id: id), completion: { (response, error) in
            self.loaderView.isHidden = true
            if error != nil {
                showAlertView(view: self, title: "Server Alert", msg: error ?? "")
            }else {
                if let dataResponse = response {
                    print(dataResponse)
                    if let apiError = dataResponse["error"] as? Bool,
                        !apiError {
                        if let data = dataResponse["data"] as? [[String:Any]] {
                            if let joining = data[0]["joining_letter"] as? [String] {
                                self.joininglatterlist = joining
                            }
                            if let bank = data[0]["bank_proof"] as? [String] {
                                self.bankproofList = bank
                            }
                            if let bank = data[0]["bank_proof"] as? [String] {
                                self.bankproofList = bank
                            }
                            if let edutcate = data[0]["education_certificate"] as? [String] {
                                self.educate_cer_list = edutcate
                            }
                            if let esic = data[0]["esic_card"] as? [String] {
                                self.esicList = esic
                            }
                            if let govt = data[0]["govt_id"] as? [String] {
                                self.govt_idlist = govt
                            }
                            if let pancard = data[0]["pan_card"] as? [String] {
                                self.pancard_list = pancard
                            }
                            if let rent = data[0]["rent_agreement"] as? [String] {
                                self.rentAggrement_List = rent
                            }
                            if let rfid = data[0]["rfid_card"] as? [String] {
                                self.rfidList = rfid
                            }
                            if let salrty = data[0]["salary_slip"] as? [String] {
                                self.salarySlipList = salrty
                            }
                            if let sec_slip = data[0]["security_slip"] as? [String] {
                                self.securitySlipList = sec_slip
                            }
                            if let train = data[0]["training_record"] as? [String] {
                                self.trainingrecordlist = train
                            }
                            print("========= \(self.joininglatterlist)")
                        }
                    }else {
                        
                        showAlertView(view: self, title: "Server Alert", msg: dataResponse["message"] as? String ?? "Something went wrong, Please try again")
                    }
                }
            }
        })
    }
    

    //MARK: BACK ACTION
    @IBAction func backAction(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
 
}
