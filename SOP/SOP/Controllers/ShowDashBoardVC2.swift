//
//  ShowDashBoardVC2.swift
//  SOP
//
//  Created by Ajay kumar on 27/04/23.
//  Copyright © 2023 StarTrack. All rights reserved.
//

import UIKit

class ShowDashBoardVC2: UIViewController {
    
    var scanHistory:[[String:Any]] = []

    @IBOutlet var scanTableView: UITableView!
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.automaticallyAdjustsScrollViewInsets = false


        scanTableView.delegate = self
        scanTableView.dataSource = self
        scanTableView.reloadData()
        
    }

    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        self.navigationController?.isNavigationBarHidden = false
    }
    
    
    override func viewWillAppear(_ animated: Bool) {
        self.navigationController?.isNavigationBarHidden = true
    }
   
    
    @IBAction func backbtn(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }

}



extension ShowDashBoardVC2 : UITableViewDataSource, UITableViewDelegate {
    
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let cell = tableView.dequeueReusableCell(withIdentifier: "DashboardHeaderCell") as! DashboardHeaderCell
         return cell
    }
    
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 35
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.scanHistory.count
    }


    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "DashboardHeaderCell1",
                                                 for: indexPath) as! DashboardHeaderCell
        let currentItem = self.scanHistory[indexPath.row]
        let jobItem = currentItem["job_item"] as? [String:Any]
        cell.jobidLbl.text = jobItem?["serial_no"] as? String ?? ""
        cell.timeinLbl.text = currentItem["time_in"] as? String ?? ""
        cell.timeoutlbl.text = currentItem["show_out_time"] as? String ?? ""
        return cell
    }

    
    
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        0.1
    }

    
    
    
}


