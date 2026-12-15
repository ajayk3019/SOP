//
//  ViewController.swift
//  SOP
//
//  Created by Shivam Saini on 04/10/18.
//  Copyright © 2018 StarTrack. All rights reserved.
//

import UIKit

class LoginViewController: BaseViewController, UITextFieldDelegate {

    @IBOutlet var nameStackView: UIStackView!
    @IBOutlet var emailTextField: UITextField!
    @IBOutlet var passwordTextField: UITextField!
    @IBOutlet var loadingView: UIView!
    var isforStage22 = Bool()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        nameStackView.alpha = 0
        startAnimation()
        
        // Do any additional setup after loading the view, typically from a nib.
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        emailTextField.delegate = self
        passwordTextField.delegate = self
    }
    
    private func startAnimation() {
        UIView.animate(withDuration: 1) {
            self.nameStackView.alpha = 1.0
        }
    }

    @IBAction func signIn(buttonDidPressed sender: UIButton) {
        if validate() {
            self.loadingView.isHidden = false
            print("PARAM: == \(generateParams())")
            NetwokHandler.post(url: .login,
                               object: generateParams()) { (response, error) in
                self.loadingView.isHidden = true
                if error != nil {
                    self.show(alertWithTitle: "Server Alert",
                              message: error ?? "")
                }else {
                    // SafeCating reponse
                    if let dataResponse = response {
                        print(response!)
                        if let apiError = dataResponse["error"] as? Bool,
                           !apiError {
                            if self.isforStage22 {
                                self.responseHandlerStage22(data: dataResponse)
                            } else {
                                self.responseHandler(data: dataResponse)
                            }
                        }else {
                            // if error == true
                            self.show(alertWithTitle: "Server Alert",
                                      message: dataResponse["message"] as? String ?? "Something went wrong, Please try again")
                        }
                    }
                }
            }
        }
    }
    
    //MARK:- Supporting Functions
    
    func validate() -> Bool {
        guard self.emailTextField.text!.count > 0 else {
            self.show(alertWithTitle: "SOP Alert",
                      message: "Please Enter Email/User-ID")
            return false
        }
        guard self.passwordTextField.text!.count > 0 else {
            self.show(alertWithTitle: "SOP Alert",
                      message: "Please Enter Password")
            return false
        }
        
        return true
    }
    
    
    func generateParams() -> Dictionary {
        if (self.emailTextField.text ?? "") != "storeuserone" {
            
            return ["email"    : self.emailTextField.text ?? "",
                    "password" : self.passwordTextField.text ?? "",
                      "from_stage_1_to_21" : (isforStage22 == false ? "true" : "false"),
            ]
            
        } else {
            return ["email"    : self.emailTextField.text ?? "",
                    "password" : self.passwordTextField.text ?? ""
            ]
        }
    }
    
    
    func responseHandler(data: JSON) {
        if let data = data["data"] as? Dictionary {
            if let userId = data["id"] as? Int {
                let stageName = data["name"] as? String
                let user_role = data["role"] as? String ?? ""
                if user_role == "storeuser" {
                    UserDefaults.standard.set("\(user_role)", forKey: "kUserStage")
                    UserDefaults.standard.set("\(userId)", forKey: "kUserId")
                    let vc = self.storyboard?.instantiateViewController(withIdentifier: "StoreDashBoardVC") as! StoreDashBoardVC
                    self.navigationController?.isNavigationBarHidden = true
                    self.navigationController?.pushViewController(vc, animated: true)
                    
                } else {
                    let stage = data["stages"] as? [[String:Any]] ?? []
                    var prioritystage = Int()
                    if stage.count > 0  {
                        let priority = stage[0]["priority"] as? Int ?? 0
                        prioritystage = priority
                          UserDefaults.standard.set("\(priority)", forKey: "kUserStage")
                          UserDefaults.standard.set("\(userId)", forKey: "kUserId")
                          UserDefaults.standard.set(stageName, forKey: "stageName")
                    } else {
                        prioritystage = 1
                        UserDefaults.standard.set("1", forKey: "kUserStage")
                        UserDefaults.standard.set("\(userId)", forKey: "kUserId")
                    }
                    if prioritystage == 1 {
                                            
                        let vc = self.storyboard?.instantiateViewController(withIdentifier: "SelectStage1Option") as! SelectStage1Option
                        self.navigationController?.pushViewController(vc, animated: true)
                    } else {
                        showAlertForSelectPlant(from: self,
                        oldplantSelect: {
                            UserDefaults.standard.setValue("oldplant", forKey: "selectedPlant")
                            self.performSegue(withIdentifier: "LoginToHome",
                                              sender: nil)
                        },
                        newPlantSelect: {
                            UserDefaults.standard.setValue("newplant", forKey: "selectedPlant")
                            self.performSegue(withIdentifier: "LoginToHome",
                                              sender: nil)
                       })
                    }
                }
            }
        }
    }
    
    
    func responseHandlerStage22(data: JSON) {
        if let data = data["data"] as? Dictionary {
            if let userId = data["id"] as? Int {
                let stageName = data["name"] as? String
//                let role = data["role"] as? String
                UserDefaults.standard.set("22", forKey: "kUserStage")
                UserDefaults.standard.set("\(userId)", forKey: "kUserId")
                let vc = self.storyboard?.instantiateViewController(withIdentifier: "Stage22DashBoardVC") as! Stage22DashBoardVC
                self.navigationController?.isNavigationBarHidden = true
                self.navigationController?.pushViewController(vc, animated: true)
                
            }
        }
    }
    
    
    
    //MARK:- TextField Delegate
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField.tag == 1 {
            self.passwordTextField.becomeFirstResponder()
        }else {
            textField.resignFirstResponder()
            self.signIn(buttonDidPressed: UIButton())
        }
        return false
    }
    
}

