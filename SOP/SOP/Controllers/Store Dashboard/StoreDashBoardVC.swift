//
//  StoreDashBoardVC.swift
//  SOP
//
//  Created by Ajay Kumar on 03/02/24.
//  Copyright © 2024 StarTrack. All rights reserved.
//

import UIKit


class StoreDashBoardVC: UIViewController, UISearchBarDelegate, BackAction {
    
    func callapi() {
        self.getConsumableDropDownLsitAPI()
    }
    

    
    @IBOutlet weak var searchBar: UISearchBar!
    @IBOutlet weak var tableview: UITableView!
    @IBOutlet var loaderView: UIView!
    
    var allConsumableList = [[String: Any]]()
    var filterList = [[String: Any]]()
    var consuableList = [String]()
   
    
    override func viewDidLoad() {
        super.viewDidLoad()

        tableview.delegate = self
        
            //tableView.register(EmployeetableCell.self, forCellReuseIdentifier: "EmployeetableCell")

        tableview.dataSource = self
        searchBar.delegate = self
        getConsumableDropDownLsitAPI()
        
    }
    

    @IBAction func logout(_ sender: UIButton) {
        
        UserDefaults.standard.removeObject(forKey: "stageName")
        UserDefaults.standard.removeObject(forKey: "kUserId")
        UserDefaults.standard.removeObject(forKey: "kUserStage")
        APPDELEGATE.goBackOnLOgin()
    }
    

    
    
    //MARK: GET VENDER LIST FROM API
    func getConsumableDropDownLsitAPI() {
        self.loaderView.isHidden = false
         NetwokHandler.get(url: .getConsumableList) { (response, error) in
            debugPrint(response)
            self.loaderView.isHidden = true
            if error != nil {
                showAlertView(view: self, title: "Server Alert", msg: error ?? "")
            } else {
                if let dataResponse = response {
                    if let apiError = dataResponse["error"] as? Bool,
                        !apiError {
                        if let data = dataResponse["data"] as? [String:Any] {
                            self.allConsumableList = data["raw_material_list"] as? [[String:Any]] ?? []
                            self.filterList = self.allConsumableList
                            DispatchQueue.main.async {
                                self.tableview.reloadData()
                            }
                        }
                    } else {
                        showAlertView(view: self, title: "Server Alert", msg: dataResponse["message"] as? String ?? "Something went wrong, Please try again")
                    }
                }
            }
        }
    }
    
    
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
//          if searchText
        print(searchText)
        if searchText == "" {
            filterList = allConsumableList
        } else {
            filterList = allConsumableList.filter { ($0["name"] as? String ?? "").lowercased().contains(searchText.lowercased()) || ($0["item_code"] as? String ?? "").lowercased().contains(searchText.lowercased()) }
        }
        tableview.reloadData()
    }
    
    
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
          self.view.endEditing(true)
    }
    
    
    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        searchBar.text = "" // Clear the search text
        searchBar.resignFirstResponder() // Hide the keyboard
    }
    
    
    
    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        view.endEditing(true) // Hide the keyboard
    }
    

    @objc func clickOnAssign(sender: UIButton) {
        let dict = filterList[sender.tag]
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "SubmitStoreInfoVC") as! SubmitStoreInfoVC
        vc.getDict = dict
        vc.delegate = self
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    
    
}



extension StoreDashBoardVC : UITableViewDelegate, UITableViewDataSource  {
    
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return filterList.count
    }
    
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableview.dequeueReusableCell(withIdentifier: "StoreTableCell", for: indexPath) as! StoreTableCell
        let dict = filterList[indexPath.row]
        cell.nameLbl.text = dict["name"] as? String ?? ""
        cell.qtyLbl.text = dict["quantity"] as? String ?? ""
        cell.itemcodeLbl.text = dict["item_code"] as? String ?? ""
        cell.assignBtn.tag = indexPath.row
        cell.assignBtn.addTarget(self, action: #selector(clickOnAssign), for: .touchUpInside)
        return cell
    }

    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let cell = tableView.dequeueReusableCell(withIdentifier: "EmployeetableCell1") as! EmployeetableCell
        return cell
        
    }
    
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 51
    }
    
    
}
