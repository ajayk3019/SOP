//
//  UpdateStage8VC.swift
//  SOP
//
//  Created by Ajay Kumar on 01/07/25.
//  Copyright © 2025 StarTrack. All rights reserved.
//

import UIKit
import DropDown


class UpdateStage8VC: BaseViewController {
    
    
    @IBOutlet weak var selectDrawingText: UITextField!
    let selectDropDown = DropDown()
    @IBOutlet var loaderView: UIView!
    let drawingArr = ["Customer",
              "SMPL Std"]
    
    weak var delegate : ApICallOnHomePage?
    
    var code = String()
    var latitutude = String()
    var longitude = String()

    override func viewDidLoad() {
        super.viewDidLoad()

        showSelectVenderDropDown()
    }
    
    
    override func viewWillDisappear(_ animated: Bool) {
        self.navigationController?.setNavigationBarHidden(false, animated: animated);
        super.viewWillDisappear(animated)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.navigationController?.setNavigationBarHidden(true, animated: animated)
    }

    
    
    @IBAction func openRawDropDown(_ sender : UIButton) {
           selectDropDown.show()
    }
    
    
    
    //MARK: BACK ACTION
    @IBAction func backAction(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    

    
    @IBAction func submit(_ sender: UIButton) {
        
        if selectDrawingText.text == "" {
            showAlertView(view: self, title: "SOP", msg: "Please select one option")
        } else {
            uploadScan(code: code, WeightofStiffner: "", Weightoffin: "", Weightofpipe: "")
        }

    }
    
    
    func showSelectVenderDropDown() {
        selectDropDown.anchorView = selectDrawingText
        selectDropDown.dataSource = drawingArr
        selectDropDown.selectionAction = { [unowned self] (index: Int, item: String) in
            print("Selected item: \(item) at index: \(index)")
            self.selectDrawingText.text = item
        }
        selectDropDown.width = 250
    }
    
    
    func getRmatrValue() {
        NetwokHandler.get(url: .radioRmtrCountS8) { (response, error) in
            self.loaderView.isHidden = true
            if error != nil {
                self.show(alertWithTitle: "Server Alert",
                          message: error ?? "")
            }else {
                // SafeCasting Response
                if let dataResponse = response {
                    print("Oopppp ====", dataResponse)
                    if let apiError = dataResponse["error"] as? Bool,
                        !apiError {
                        print("RMTR ==", dataResponse["rmtr_total"] as? String ?? "")
                        if let data = dataResponse["rmtr_total"] as? String {
                            let doublermtr_total = Double(data) ?? 0
                            if (doublermtr_total >= 228) {
                                self.showOkAlert(
                                    title: "Alert",
                                    message: "Grind wheels at stage 5"
                                )
                            } else {
                                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                                       //call any function
                                     self.navigationController?.popViewController(animated: true)
                                     self.delegate?.callapi()
                                }
                            }
                        } else {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                                   //call any function
                                 self.navigationController?.popViewController(animated: true)
                                 self.delegate?.callapi()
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
    
    
    func showOkAlert(
        title: String,
        message: String,
        okTitle: String = "OK"
    ) {
        let alert = UIAlertController(
            title: title,
            message: message,
            preferredStyle: .alert
        )
        let okAction = UIAlertAction(title: okTitle, style: .default) { _ in
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                 self.navigationController?.popViewController(animated: true)
                 self.delegate?.callapi()
            }
        }
        alert.addAction(okAction)
        self.present(alert, animated: true)
    }
    
    
    
    func uploadScan(code: String, withWeight weight:String = "",  WeightofStiffner: String, Weightoffin: String, Weightofpipe: String) {
        self.loaderView.isHidden = false
        let param:[String:Any] = [
            "serial_no" : code,
            "user_id"   : UserDefaults.standard.object(forKey: "kUserId") ?? "",
            "latitude"  : self.latitutude,
            "longitude" : self.longitude,
            "weightofStiffner": WeightofStiffner,
            "Weightoffin": Weightoffin,
            "Weightofpipe": Weightofpipe,
            "stage_priority"   : UserDefaults.standard.object(forKey: "kUserStage") as? String ?? "",
            "batch_plant": plant_type,
            "drawing_reference": selectDrawingText.text ?? ""
        ]
        
      
        print("params>>>>",param)
        NetwokHandler.post(url: .uploadBarcode, object: param) { (response, error) in
//            self.loaderView.isHidden = true
            if error != nil {
                self.show(alertWithTitle: "Server Alert",
                          message: error ?? "")
            }else {
                // SafeCasting Response
                if let dataResponse = response {
                    print(dataResponse)
                   
                    if let apiError = dataResponse["error"] as? Bool,
                        !apiError {
                        self.getRmatrValue()
                        //                        self.loadScanHistory()
//                        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
//                               //call any function
//                             self.navigationController?.popViewController(animated: true)
//                             self.delegate?.callapi()
//                        }
                    }else {
                        //                   if error == true
                        self.show(alertWithTitle: "Server Alert",
                                  message: dataResponse["message"] as? String ?? "Something went wrong, Please try again")
                    }
                    
                }
            }
        }
    }
    
    


}
