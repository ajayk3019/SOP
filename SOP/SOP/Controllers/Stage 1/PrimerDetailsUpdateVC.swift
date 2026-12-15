//
//  PrimerDetailsUpdateVC.swift
//  SOP
//
//  Created by Ajay Kumar on 24/09/24.
//  Copyright © 2024 StarTrack. All rights reserved.
//

import UIKit


protocol PrimerDetailsDelegate: AnyObject {
    func sendDataonBack(batch: [String], qtyArr: [String], datearr: [String])
}




class PrimerDetailsUpdateVC: UIViewController, updateBatchTextDelegate, updateQtyTextDelegate {
  
    

    @IBOutlet weak var tableview: UITableView!
    @IBOutlet var loaderView: UIView!
    @IBOutlet weak var date_picker_view: UIView!
    @IBOutlet weak var date_picker: UIDatePicker!
    var delegate : PrimerDetailsDelegate?
    
    var batchnumArr = [String]()
    var quantityArr = [String]()
    var dateArr = [String]()
    var select_for_date = Int()
    var temp_select_date = ""
    
    
    override func viewDidLoad() {
        super.viewDidLoad()

        tableview.dataSource = self
        tableview.delegate = self
        tableview.reloadData()
        
        batchnumArr.append("")
        quantityArr.append("")
        dateArr.append("")
        date_picker_view.isHidden = true
        date_picker.addTarget(self, action: #selector(dateChanged(_:)), for: .valueChanged)
        date_picker.datePickerMode = .date
        if #available(iOS 13.4, *) {
            date_picker.preferredDatePickerStyle = .wheels
        } else {
            // Fallback on earlier versions
        }  // Set wheel style
    }
    
    
    @objc func dateChanged(_ sender: UIDatePicker) {
        let components = Calendar.current.dateComponents([.year, .month, .day], from: sender.date)
        if let day = components.day, let month = components.month, let year = components.year {
            print("\(day) \(month) \(year)")
        }
        // Create a DateFormatter
        let dateFormatter = DateFormatter()
        // Set the date format to MM/dd/yyyy
        dateFormatter.dateFormat = "MM/dd/yyyy"

        // Convert the date to the string format
        let dateString = dateFormatter.string(from: sender.date)
        temp_select_date = dateString
    }
    
    
    @IBAction func bckAction(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
    
    
    
    @IBAction func add_moreAction(_ sender: UIButton) {
        batchnumArr.append("")
        quantityArr.append("")
        dateArr.append("")
        tableview.reloadData()
    }
    
    
    @IBAction func doneAction(_ sender: UIButton) {
        date_picker_view.isHidden = true
        dateArr[select_for_date] = temp_select_date
        tableview.reloadData()
    }
    
    @IBAction func cancelAction(_ sender: UIButton) {
        date_picker_view.isHidden = true
    }
    
    
    @IBAction func submit(_ sender: UIButton) {
        for i in 0..<batchnumArr.count {
            if batchnumArr[i] == "" || quantityArr[i] == "" || dateArr[i] == "" {
                showAlertView(view: self, title: "Alert", msg: "Please enter all fields.")
                return
            }
        }
        self.navigationController?.popViewController(animated: true)
        delegate?.sendDataonBack(batch: batchnumArr, qtyArr: quantityArr, datearr: dateArr)
    }
    
    
    
    @objc func crossAction(sender: UIButton) {
        batchnumArr.remove(at: sender.tag)
        quantityArr.remove(at: sender.tag)
        dateArr.remove(at: sender.tag)
        tableview.reloadData()
    }
    
    
    @objc func openDatePicker(sender: UIButton) {
          date_picker_view.isHidden = false
          select_for_date = sender.tag
    }
    
    
}



extension PrimerDetailsUpdateVC : UITableViewDelegate, UITableViewDataSource {
    
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return batchnumArr.count
    }
    
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        let cell = tableview.dequeueReusableCell(withIdentifier: "PrimerTableCell", for: indexPath) as! PrimerTableCell
        cell.crossbtn.addTarget(self, action: #selector(crossAction), for: .touchUpInside)
        cell.crossbtn.tag = indexPath.row
        cell.select_date_btn.addTarget(self, action: #selector(openDatePicker), for: .touchUpInside)
        cell.select_date_btn.tag = indexPath.row
        cell.date_text_field.text = dateArr[indexPath.row]
        cell.batch_delegate = self
        cell.qty_delegate = self
        cell.batch_no_text_field.tag = indexPath.row
        cell.qty_text_field.tag = indexPath.row
        
        return cell
    }
    
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 288
    }
    
    
}


extension PrimerDetailsUpdateVC {
    func sendQtyofText(text: String, tag: Int) {
          quantityArr[tag] = text
       //   tableview.reloadData()
    }
    
    func sendbatchText(text: String, tag: Int) {
        batchnumArr[tag] = text
      //  tableview.reloadData()
    }
}
