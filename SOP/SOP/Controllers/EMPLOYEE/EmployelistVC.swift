//
//  EmployelistVC.swift
//  SOP
//
//  Created by Ajay Kumar on 01/11/23.
//  Copyright © 2023 StarTrack. All rights reserved.
//

import UIKit

class EmployelistVC: UIViewController {
    
    @IBOutlet var loaderView: UIView!
    var employeeList = [[String: Any]]()
    @IBOutlet weak var tableview: UITableView!
    
    
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
        
        tableview.delegate = self
        tableview.dataSource = self
        getEmployeeListAPI()
    }
    
    
    //MARK: GET EMPLOYEE LSIT
    func getEmployeeListAPI() {
        self.loaderView.isHidden = false
         NetwokHandler.get(url: .getEmployeeListAPI) { (response, error) in
            self.loaderView.isHidden = true
            if error != nil {
                showAlertView(view: self, title: "Server Alert", msg: error ?? "")
            } else {
                if let dataResponse = response {
                    if let apiError = dataResponse["error"] as? Bool,
                        !apiError {
                        if let data = dataResponse["data"] as? [[String:Any]] {
                            self.employeeList = data
                        }
                        self.tableview.reloadData()
                    } else {
                        showAlertView(view: self, title: "Server Alert", msg: dataResponse["message"] as? String ?? "Something went wrong, Please try again")
                    }
                }
            }
        }
    }

    
    //MARK: BACK ACTION
    @IBAction func backAction(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }

    
    @objc func clickOnButton(sender: UIButton) {
        let dict = employeeList[sender.tag]
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "EmployeeDetailsVC") as! EmployeeDetailsVC
        vc.getEmpId = dict["id"] as? String ?? ""
        vc.getEmpDetails = dict
        self.navigationController?.pushViewController(vc, animated: true)
    }
}



extension EmployelistVC : UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return employeeList.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "EmployeetableCell", for: indexPath) as! EmployeetableCell
        let dict = employeeList[indexPath.row]
        cell.namelbl.text = dict["fullName"] as? String ?? ""
        cell.emp_idLbl.text = dict["employeeId"] as? String ?? ""
        cell.actionBtn.layer.cornerRadius = 5
        cell.actionBtn.clipsToBounds = true
        cell.actionBtn.addTarget(self, action: #selector(clickOnButton), for: .touchUpInside)
        cell.actionBtn.tag = indexPath.row
        
        return cell
    }
    
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let cell = tableView.dequeueReusableCell(withIdentifier: "EmployeetableCell1") as! EmployeetableCell
        return cell
    }
    
   
}



