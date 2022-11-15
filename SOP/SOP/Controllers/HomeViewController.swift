//
//  HomeViewController.swift
//  SOP
//
//  Created by Shivam Saini on 06/10/18.
//  Copyright © 2018 StarTrack. All rights reserved.
//

import UIKit
import CoreLocation
import BarcodeScanner
import SwiftMoment
import Alamofire



var isWeightStage:Bool {
    if let stage = UserDefaults.standard.object(forKey: "kUserStage") as? String {
        return ["10","14", "20"].contains(stage.lowercased())
    }else {
        return false
    }
}

var isstageg9:Bool {
    if let stage = UserDefaults.standard.object(forKey: "kUserStage") as? String {
        return ["9"].contains(stage.lowercased())
    } else {
        return false
    }
}

var isPacking:Bool {
    let stage = UserDefaults.standard.object(forKey: "kUserStage") as? String ?? ""
    return ["20"].contains(stage.lowercased())
}

var isWeightScanInAndOut: Bool {
    let stage = UserDefaults.standard.object(forKey: "kUserStage") as? String ?? ""
    return ["10","14"].contains(stage.lowercased())
}

var isWeightAirAndWaterStage: Bool {
    let stage = UserDefaults.standard.object(forKey: "kUserStage") as? String ?? ""
    return ["3","14","4","5","6","7","8"].contains(stage.lowercased())
}



var isStage1: Bool {
    return "stage 1" == (UserDefaults.standard.object(forKey: "kUserStage") as? String ?? "").lowercased()
}

var isBucketStage: Bool {
    let stage = (UserDefaults.standard.object(forKey: "kUserStage") as? String ?? "").lowercased()
    return ["18"].contains(stage.lowercased())
}

var isPriority6: Bool {
    let stage = (UserDefaults.standard.object(forKey: "kUserStage") as? String ?? "").lowercased()
    return ["21"].contains(stage.lowercased())
}

var checkTimePriority: Bool {
    let stage = (UserDefaults.standard.object(forKey: "kUserStage") as? String ?? "").lowercased()
    return ["17"].contains(stage.lowercased())
}

var checkYESNOPriority:Bool {
    let stage = (UserDefaults.standard.object(forKey: "kUserStage") as? String ?? "").lowercased()
    return ["16"].contains(stage.lowercased())
}

var SecondStagePriority: Bool {
    let stage = (UserDefaults.standard.object(forKey: "kUserStage") as? String ?? "").lowercased()
    return ["2"].contains(stage.lowercased())
}

var isStage12: Bool {
    let stage = (UserDefaults.standard.object(forKey: "kUserStage") as? String ?? "").lowercased()
    return ["12"].contains(stage.lowercased())
}



class HomeViewController: BaseViewController, UITableViewDelegate, UITableViewDataSource, CLLocationManagerDelegate {
    
    @IBOutlet var barcodeTextField: UITextField!
    @IBOutlet var scanTableView: UITableView!
    @IBOutlet var stageTitleLabel: UILabel!
    @IBOutlet var loaderView: UIView!
    @IBOutlet var totalCount: UILabel!
    @IBOutlet var rmtrLbl: UILabel!
    
    @IBOutlet var totalMeters: UILabel!
    @IBOutlet weak var logutBtn: UIBarButtonItem!
    @IBOutlet weak var addRadiatorButton: UIBarButtonItem!
    
    @IBOutlet weak var viewheightContraint: NSLayoutConstraint!
//    var
    var option = String()
    var savedserial = [String]()
    
    // get the current date and time
    let currentDateTime = Date()
    
    // initialize the date formatter and set the style
    let formatter = DateFormatter()
    let timeformatter = DateFormatter()
    
    let CELL_IDENTIFIRE = "ScanHistoryCell"
    
    let locationManager = CLLocationManager()
    
    var scanHistory:[[String:Any]] = []
    
    var latitutude = String()
    var longitude = String()
    var totalRunningMeter = Double()
    var currentLotNo = Int()
    var currentRMtr = ""
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setupLocationManager()
        self.scanTableView.delegate = self
        self.scanTableView.dataSource = self
        print("datetime:-\(self.GetCurrentdate()):\(self.GetCurrenttime())")
                
        if isStage12 || checkYESNOPriority || checkTimePriority  {
//            if isStage12 {
                rmtrLbl.isHidden = false
                viewheightContraint.constant = 55
//            }
//            else {
//                rmtrLbl.isHidden = true
//                viewheightContraint.constant = 40
//            }
            let addRadiatorButton = UIBarButtonItem(title: "Add Thinner", style: .plain, target: self, action: #selector(self.addRadiatorButtonDidPressed))
            addRadiatorButton.tintColor = UIColor.white
            addRadiatorButton.customView?.layer.borderWidth = 1
            addRadiatorButton.customView?.layer.borderColor = UIColor.white.cgColor
            addRadiatorButton.title = "Add Thinner"
            navigationItem.leftBarButtonItem = addRadiatorButton
        } else {
            rmtrLbl.isHidden = true
            viewheightContraint.constant = 40
            let addRadiatorButton = UIBarButtonItem(barButtonSystemItem: .add,
                                                    target: self,
                                                    action: #selector(self.addRadiatorButtonDidPressed))
            addRadiatorButton.tintColor = UIColor.white
            addRadiatorButton.title = "Add"
            if isStage1 {
                self.navigationItem.leftBarButtonItem = addRadiatorButton
            }
        }

        // get Scan Histories
        self.loadScanHistory()
//        self.checkpriority(code: "520-1600-13-16-10-aer")
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(getRadiatorScanHostory),
                                               name: NSNotification.Name("ReloadScanHistoryNotification"),
                                               object: nil)
        
        // Do any additional setup after loading the view.
//        checkstage16priority(code: "")
//        checkstage16priority(code: "520-1600-13-16-8-aer")
//        checkpriority(code: "520-1600-13-16-10-aer")
    }
    
    @objc func getRadiatorScanHostory() {
        self.loadScanHistory()
    }
    
    
    
    @objc func addRadiatorButtonDidPressed() {
        
        if isStage12 || checkYESNOPriority || checkTimePriority {
            addThinnerINStage12()
        } else {
            performSegue(withIdentifier: "PresentAddRadiator",
                         sender: nil)
        }
    }
    
    
    
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        //Request Location
        self.navigationController?.navigationBar.barTintColor = #colorLiteral(red: 0.222776711, green: 0.5253188014, blue: 0.6992447376, alpha: 1)
    }
    
    
    override func viewWillDisappear(_ animated: Bool) {
        self.navigationController?.navigationBar.barTintColor = UIColor.black
    }
    
    
    
    @IBAction func barcodeButtonDidPressed(_ sender: UIButton) {
        let barCodeViewController = BarcodeScannerViewController()
        barCodeViewController.codeDelegate = self
        navigationController?.pushViewController(barCodeViewController, animated: true)
    }
    
    
    @IBAction func logoutButtonDidPressed(_ sender: UIBarButtonItem) {
        UserDefaults.standard.removeObject(forKey: "stageName")
        UserDefaults.standard.removeObject(forKey: "kUserId")
        self.performSegue(withIdentifier: "HomeToLogin", sender: nil)
    }
    
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        if segue.identifier == "qualityCheck" {
            if let desitnationVC = segue.destination as? QualityCheckViewController {
                desitnationVC.code = self.barcodeTextField.text ?? ""
                desitnationVC.latitutude = self.latitutude
                desitnationVC.longitude = self.longitude
            }
        }
    }
    
    
    //MARK:- Table-View Delegate and DataSource
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        if isStage1 {
            return tableView.dequeueReusableCell(withIdentifier: "stage1HeaderCell")!
        }else if isWeightAirAndWaterStage {
            return tableView.dequeueReusableCell(withIdentifier: "stage14headerCell")!
        }else {
            let header =  tableView.dequeueReusableCell(withIdentifier: "headerCell")!
            if let containerView = header.viewWithTag(2),
                let weightHeaderLabel = containerView.viewWithTag(123) as? UILabel {
                weightHeaderLabel.text = isWeightStage ? "Weight" : "R.Mtr"
            }
            if let containerView = header.viewWithTag(2),
                let weightHeaderLabel = containerView.viewWithTag(100) as? UILabel{
                weightHeaderLabel.text = (isStage12 || checkYESNOPriority || checkTimePriority) ? "Lot No." : "Time Out"
            }
            return header
        }
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.scanHistory.count
    }
    
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: CELL_IDENTIFIRE,
                                                 for: indexPath) as! ScanHistoryTableViewCell
        let currentItem = self.scanHistory[indexPath.row]
        let jobItem = currentItem["job_item"] as? [String:Any]
        if isStage1 {
            cell.jobNumber.text = String((currentItem["date"] as? String)?.prefix(10) ?? "")
            cell.date.text = "\(currentItem["id"] ?? "")"
            cell.timeIn.text = "\(currentItem["coil_weight"] ?? "")"
            cell.timeOut.text = String(("\(currentItem["coil_thickness"] ?? "")").prefix(3))
            cell.RMeter.text = "\(currentItem["width"] ?? "")"
        }else if isWeightAirAndWaterStage {
            cell.jobNumber.text = jobItem?["serial_no"] as? String ?? ""
            cell.date.text = String((currentItem["created"] as? String)?.prefix(10) ?? "")
            cell.timeIn.text = String(format: "%.1f", jobItem?["weight_in_air"] as? Double ?? 0.0)
            cell.timeOut.text = String(format: "%.1f", jobItem?["weight_in_water"] as? Double ?? 0.0)
            cell.RMeter.text = ""
        }else {
            cell.jobNumber.text = jobItem?["serial_no"] as? String ?? ""
            cell.date.text = String((currentItem["created"] as? String)?.prefix(10) ?? "")
            cell.timeIn.text = currentItem["time_in"] as? String ?? ""
            if isStage12 || checkYESNOPriority || checkTimePriority  {
                cell.timeOut.text = jobItem?["lot_no"] as? String ?? ""
            } else {
                cell.timeOut.text = currentItem["time_out"] as? String ?? ""
            }
            
            cell.RMeter.text = isWeightStage ? "\(jobItem!["weight"]!)" : "\(currentItem["running_meter"]!)"
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
    }
    
    
    
    //MARK:- API Calls
    func loadScanHistory() {
        if let userId = UserDefaults.standard.object(forKey: "kUserId") as? String,
            let id = Int(userId) {
            self.loaderView.isHidden = false
            if isStage1 {
                NetwokHandler.get(url: .radiatorList) { (response, error) in
                    self.loaderView.isHidden = true
                    if error != nil {
                        self.show(alertWithTitle: "Server Alert",
                                  message: error ?? "")
                    }else {
                        // SafeCasting Response
                        if let dataResponse = response {
                            print(dataResponse)
                            if let apiError = dataResponse["error"] as? Bool,
                                !apiError {
                                if let data = dataResponse["data"] as? [[String:Any]] {
                                    self.scanHistory = data
                                    self.scanTableView.reloadData()
                                }
                            }else {
                                //                            if error == true
                                self.show(alertWithTitle: "Server Alert",
                                          message: dataResponse["message"] as? String ?? "Something went wrong, Please try again")
                            }
                            
                        }
                        
                    }
                }
            }else {
                NetwokHandler.get(url: .scanHistory(id)) { (response, error) in
                    self.loaderView.isHidden = true
                    if error != nil {
                        self.show(alertWithTitle: "Server Alert",
                                  message: error ?? "")
                    }else {
                        // SafeCasting Response
                        if let dataResponse = response {
                            print(dataResponse)
                            if let apiError = dataResponse["error"] as? Bool,
                                !apiError {
                                self.responseHandler(data: dataResponse)
                            }else {
                                //                            if error == true
                                self.show(alertWithTitle: "Server Alert",
                                          message: dataResponse["message"] as? String ?? "Something went wrong, Please try again")
                            }
                            
                        }
                        
                    }
                }
            }
            
        }
    }
    
    func isAlreadyScanned(code: String) -> Bool {
        var alreadyScaned = false
        
        for item in self.scanHistory {
            if let jobItem = item["job_item"] as? [String:Any] {
                if jobItem["serial_no"] as! String == code {
                    alreadyScaned = true
                    break
                }
            }
        }
        return alreadyScaned
    }
    
    func uploadScan(code:String, withWeight weight:String = "", isStage14: Bool, WeightofStiffner:String, Weightoffin:String, Weightofpipe:String) {
        self.loaderView.isHidden = false
        var param:[String:Any] = [
            "serial_no" : code,
            "user_id"   : UserDefaults.standard.object(forKey: "kUserId") ?? "",
            "latitude"  : self.latitutude,
            "longitude" : self.longitude,
            "weightofStiffner": WeightofStiffner,
            "Weightoffin": Weightoffin,
            "Weightofpipe": Weightofpipe,
            "stage_priority"   : UserDefaults.standard.object(forKey: "kUserStage") as? String ?? ""
        ]
        
        if weight != "" {
            param[isAlreadyScanned(code: code) ? "weight_out" : "weight_in"] = weight
        }
        
        print("params>>>>",param)
        
        NetwokHandler.post(url: .uploadBarcode, object: param) { (response, error) in
            self.loaderView.isHidden = true
            if error != nil {
                self.show(alertWithTitle: "Server Alert",
                          message: error ?? "")
            }else {
                // SafeCasting Response
                if let dataResponse = response {
                    print(dataResponse)
                    self.loadScanHistory()
                    if let apiError = dataResponse["error"] as? Bool,
                        !apiError {
                        //                        self.loadScanHistory()
                    }else {
                        //                   if error == true
                        self.show(alertWithTitle: "Server Alert",
                                  message: dataResponse["message"] as? String ?? "Something went wrong, Please try again")
                    }
                    
                }
            }
        }
    }
    
    

    
    
    
    func showSuccessMsg(msg : String) {
         let alert = UIAlertController(title: "SOP Alert", message: msg, preferredStyle: .alert)
         let ok = UIAlertAction(title: "OK", style: .default, handler: nil)
         alert.addAction(ok)
         DispatchQueue.main.async(execute: {
            self.present(alert, animated: true)
        })
    }
    
    
    
    
    //MARK:- Supporting Function
    func responseHandler(data: JSON) {
        let jsonData = data["data"] as! Dictionary
        if let jobItemHistories = jsonData["jobItemHistories"] as? [[String:Any]] {
            self.scanHistory = jobItemHistories
            self.scanTableView.reloadData()
            self.totalCount.text = "Total Count - \(jobItemHistories.count)"
            if jobItemHistories.count > 0,
                let stage = jobItemHistories[0]["stage"] as? JSON {
                let stageName = UserDefaults.standard.string(forKey: "stageName")
                print("st:- \(stageName)")
                let setTitle = stageName?.uppercased() ?? "" + " "
                self.stageTitleLabel.text = setTitle + ": \(stage["name"]!)"
                
                self.totalRunningMeter = 0.0
                for item in jobItemHistories {
                    if let meter = item["running_meter"] as? String {
                        self.totalRunningMeter += Double(meter) ?? 0.0
                    }
                }
                self.totalMeters.text = "R.Mtr - \(self.totalRunningMeter)"
            }
        }
        
        //Stage 12
        if isStage12 {
            if let lotDetails = jsonData["lot_details"] as? [String:Any] {
                if let lotno = lotDetails["lot_no"] as? String {
                    print("Lot: \(lotno)")
                    currentLotNo = Int(lotno) ?? 0
                }
                if let runingRmtr = lotDetails["total_rmtr"] as? String {
                        self.rmtrLbl.text = "R.Mtr in current lot(\(currentLotNo)): " + "\(runingRmtr)"
                        self.currentRMtr = runingRmtr
                 }
            }
        }
        
        //Stage 16
        if checkYESNOPriority {
            if let lotDetails = jsonData["lot_details_16"] as? [String:Any] {
                if let lotno = lotDetails["lot_no_16"] as? String {
                    print("Lot: \(lotno)")
                    currentLotNo = Int(lotno) ?? 0
                }
                if let runingRmtr = lotDetails["total_rmtr_16"] as? String {
                        self.rmtrLbl.text = "R.Mtr in current lot(\(currentLotNo)): " + "\(runingRmtr)"
                        self.currentRMtr = runingRmtr
                 }
            }
        }
        
        //Stage 17
        if checkTimePriority {
            if let lotDetails = jsonData["lot_details_17"] as? [String:Any] {
                if let lotno = lotDetails["lot_no_17"] as? String {
                    print("Lot: \(lotno)")
                    currentLotNo = Int(lotno) ?? 0
                }
                if let runingRmtr = lotDetails["total_rmtr_17"] as? String {
                        self.rmtrLbl.text = "R.Mtr in current lot(\(currentLotNo)): " + "\(runingRmtr)"
                        self.currentRMtr = runingRmtr
                 }
            }
        }
        
    }
    
    func setupLocationManager() {
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        // Ask for Authorisation from the User.
        self.locationManager.requestAlwaysAuthorization()
        
        // For use in foreground
        self.locationManager.requestWhenInUseAuthorization()
        locationManager.requestLocation()
    }
    
}

//MARK:- Barcode Delegate
extension HomeViewController: BarcodeScannerCodeDelegate {
    
    func scanner(_ controller: BarcodeScannerViewController, didCaptureCode code: String, type: String) {
        print(code)
            let refreshAlert = UIAlertController(title: "CODE\n\(code)", message: "", preferredStyle: UIAlertController.Style.alert)
            refreshAlert.addAction(UIAlertAction(title: "Accept", style: .default, handler: { (action: UIAlertAction!) in
                var alreadyScaned = false
                for item in self.scanHistory {
                    if let jobItem = item["job_item"] as? [String:Any] {
                        if jobItem["serial_no"] as! String == code {
                            alreadyScaned = true
                            break
                        }
                    }
                }
                
                if isPriority6 {
                    if alreadyScaned {
                        self.normalScanWithoutWeight(code: code)
                    }else {
                        self.navigationController?.popViewController(animated: true)
                        self.barcodeTextField.text = code
                        self.performSegue(withIdentifier: "qualityCheck", sender: nil)
                    }
                }else if isBucketStage {
                    self.bucketAlert(code: code)
                }
                else if checkYESNOPriority { // After scan // STAGE 16
                    // self.yesnowstate(code: code)
                    self.checkstage16priority(code: code)
                }
                else if isStage12 {
                    self.checkStage12Priority(code: code)
                }
                else if checkTimePriority { // After scan // STAGE 17
                    self.checkpriority(code: code)
                } else if SecondStagePriority {
                    self.SecondStageCoil(code: code)
                }else if isstageg9 {
                    if alreadyScaned {
                        self.normalScanWithoutWeight(code: code)
                    } else {
                        self.showstage9alerts(code: code)
                    }
                } else {
                    if isWeightStage {
                        self.showWeightAlert(code: code)
                    }else {
                        self.normalScanWithoutWeight(code: code)
                    }
                }
            }))
            refreshAlert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: { (_) in
                    self.navigationController?.popViewController(animated: true)
            }))
            present(refreshAlert, animated: true, completion: nil)
    }
    
    
    
    func normalScanWithoutWeight(code: String) {
        self.navigationController?.popViewController(animated: false)
        if isPriority6 {
            let vc = self.storyboard?.instantiateViewController(withIdentifier: "UploadInspectionReportVC") as! UploadInspectionReportVC
            vc.code = code
            vc.longitude = longitude
            vc.latitutude = latitutude
            self.navigationController?.pushViewController(vc, animated: false)
        } else {
            self.barcodeTextField.text = code
            self.uploadScan(code: code, withWeight: "", isStage14: isWeightAirAndWaterStage, WeightofStiffner: "", Weightoffin: "", Weightofpipe: "")
        }
        
    }
}


//MARK:- Location Delegate

extension HomeViewController {
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("error:: \(error.localizedDescription)")
    }
    
    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        if status == .authorizedWhenInUse {
            locationManager.requestLocation()
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        let cordinates = manager.location?.coordinate
        print(cordinates!.longitude)
        print(cordinates!.latitude)
        self.latitutude = String(describing: cordinates!.latitude)
        self.longitude = String(describing: cordinates!.longitude)
    }
}


extension HomeViewController {
    
    func showstage9alerts(code:String) {
        let alertController = UIAlertController(title: "Plese Enter Below Details", message: "", preferredStyle: UIAlertController.Style.alert)
        alertController.addTextField { (textField : UITextField!) -> Void in
            textField.placeholder = "Enter Weight of Stiffner"
            textField.keyboardType = .decimalPad
        }
        let saveAction = UIAlertAction(title: "Save", style: UIAlertAction.Style.default, handler: { alert -> Void in
            let weightofsnif = alertController.textFields![0] as UITextField
            let weightoffin = alertController.textFields![1] as UITextField
            let weightofpipeinclude = alertController.textFields![2] as UITextField
            if weightofsnif.text?.isEmpty == true ||  weightoffin.text?.isEmpty == true || weightofpipeinclude.text?.isEmpty == true {
                self.navigationController?.popViewController(animated: true)
            } else {
                self.navigationController?.popViewController(animated: true)
                self.barcodeTextField.text = code
                self.uploadScan(code: code, withWeight: "", isStage14: isWeightAirAndWaterStage, WeightofStiffner: weightofsnif.text ?? "", Weightoffin: weightoffin.text ?? "", Weightofpipe: weightofpipeinclude.text ?? "")
            }
            //
            
        })
        let cancelAction = UIAlertAction(title: "Cancel", style: UIAlertAction.Style.default, handler: {
            (action : UIAlertAction!) -> Void in
            self.navigationController?.popViewController(animated: true)
        })
        alertController.addTextField { (textField : UITextField!) -> Void in
            textField.placeholder = "Weight of 1 fin"
            textField.keyboardType = .decimalPad
        }
        alertController.addTextField { (textField : UITextField!) -> Void in
            textField.placeholder = "Weight of pipe (including accessories)"
            textField.keyboardType = .decimalPad
        }
        
        alertController.addAction(saveAction)
        alertController.addAction(cancelAction)
        
        self.present(alertController, animated: true, completion: nil)
    }
    
    
    func showWeightAlert(code:String) {
        var alreadyScaned = false
        
        for item in self.scanHistory {
            if let jobItem = item["job_item"] as? [String:Any] {
                
                if jobItem["serial_no"] as! String == code {
                    alreadyScaned = true
                    break
                }
                print("codes:-\(jobItem["serial_no"]):\(code)")
            }
        }
        
        alreadyScaned = isWeightAirAndWaterStage ? false : alreadyScaned
        
        let weightAlert = UIAlertController(title: "Your code is: \(code) \n Enter Weight",
                                            message: nil,
                                            preferredStyle: .alert)
            weightAlert.addTextField { (textField) in
            textField.placeholder = "Enter Weight"
            textField.keyboardType = .decimalPad
        }
        
        weightAlert.addAction(UIAlertAction(title: "OK", style: .default,
                                            handler: { [weak weightAlert] (sender) in
                                                let weightTextField = (weightAlert?.textFields?[0])!
                                                let weight = weightTextField.text ?? ""
                                                if weight != "" {
                                                    self.navigationController?.popViewController(animated: true)
                                                    self.barcodeTextField.text = code
                                                    self.uploadScan(code: code, withWeight: weight, isStage14: isWeightAirAndWaterStage, WeightofStiffner: "", Weightoffin: "", Weightofpipe: "")
                                                }else {
                                                    self.navigationController?.popViewController(animated: true)
                                                }
        }))
        weightAlert.addAction(UIAlertAction(title: "Cancel",
                                            style: .cancel,
                                            handler: { (_) in
                                            self.navigationController?.popViewController(animated: true)
        }))
        
        if isWeightScanInAndOut {
            self.present(weightAlert,
                         animated: true,
                         completion: nil)
        }
        else if alreadyScaned && isPacking{
            self.navigationController?.popViewController(animated: true)
            self.barcodeTextField.text = code
             self.uploadScan(code: code, withWeight: "", isStage14: isWeightAirAndWaterStage, WeightofStiffner: "", Weightoffin: "", Weightofpipe: "")
//            self.present(weightAlert,
//                         animated: true,
//                         completion: nil)
            
        }else{
            if alreadyScaned || isPacking {
                print("well:-\(alreadyScaned)")
//                self.navigationController?.popViewController(animated: true)
//                self.barcodeTextField.text = code
                self.present(weightAlert,
                animated: true,
                completion: nil)
//                self.uploadScan(code: code, withWeight: "", isStage14: isWeightAirAndWaterStage, WeightofStiffner: "", Weightoffin: "", Weightofpipe: "")
            }else {
                self.navigationController?.popViewController(animated: true)
                self.barcodeTextField.text = code
                 self.uploadScan(code: code, withWeight: "", isStage14: isWeightAirAndWaterStage, WeightofStiffner: "", Weightoffin: "", Weightofpipe: "")
//                self.present(weightAlert,
//                             animated: true,
//                             completion: nil)
            }
        }
    }
    
    
    
    func checkstage16priority(code: String){
        var alreadyScaned = false
        var option = String()
        var weight = ""
        var bucketNumber = ""
        var prime = ""
        for item in self.scanHistory {
            let primerapply = item["primar_repply"] as? String
            if let jobItem = item["job_item"] as? [String:Any] {
                print("mycode:-\(jobItem["serial_no"] as! String):\(code)")
                if jobItem["serial_no"] as! String == code {
                    alreadyScaned = true
                    prime = primerapply!
                    break
                }
            }
        }
        
        var bucketAlert = UIAlertController(title: "Enter Bucket Number", message: nil, preferredStyle: .alert)
        if !alreadyScaned {
            self.yesnowstate(code: code)
            return
            
//            bucketAlert.addTextField { (textField) in
//                textField.placeholder = "Enter Bucket Number"
//            }
        }
        else {
            
            bucketAlert = UIAlertController(title: "Enter DFT", message: nil, preferredStyle: .alert)
            bucketAlert.addTextField { (textField) in
                textField.placeholder = "Enter DFT"
            }
            
            var bucketAlert = UIAlertController()
            bucketAlert = UIAlertController(title: "Enter DFT", message: nil, preferredStyle: .alert)
            bucketAlert.addTextField { (textField) in
                textField.placeholder = "Enter DFT"
            }
            bucketAlert.addAction(UIAlertAction(title: "OK", style: .default,
                                                handler: { [weak bucketAlert] (sender) in
//                self.barcodeTextField.text = code
//                let bucketTextField = (bucketAlert?.textFields?[0])!
//                let dft = bucketTextField.text ?? ""
//                self.uploadForBucket(alreadyScanned: alreadyScaned, code: code, weigth: "", bucketNumber: "", coil_no: "", primerreapply: "", dft: dft)
                
                if prime == "Yes" {
                    if self.validateTimeDifference(code: code) {
                        let weightTextField = (bucketAlert?.textFields?[0])!
                        let weight = weightTextField.text ?? ""
                        if weight != "" {
//                                                                self.navigationController?.popViewController(animated: true)
                            self.barcodeTextField.text = code
                            self.uploadForBucket(alreadyScanned: alreadyScaned, code: code, weigth: weight, bucketNumber: "", coil_no: "", primerreapply: "", dft: weight)
                        }
                    }
                } else {
                    //  if self.validateTimeDifference(code: code) {
                    let weightTextField = (bucketAlert?.textFields?[0])!
                    let weight = weightTextField.text ?? ""
                    if weight != "" {
//                                                            self.navigationController?.popViewController(animated: true)
                        self.barcodeTextField.text = code
                        self.uploadForBucket(alreadyScanned: alreadyScaned, code: code, weigth: weight, bucketNumber: "", coil_no: "", primerreapply: "", dft: weight)
                    }
                    // }
                }
            
            }))
            bucketAlert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: nil))
            self.navigationController?.popViewController(animated: true)
            present(bucketAlert, animated: true, completion: nil)
            
//            bucketAlert = UIAlertController(title: "Enter DFT", message: nil, preferredStyle: .alert)
//            bucketAlert.addTextField { (textField) in
//                textField.placeholder = "Enter DFT"
//            }
            
        }
        
        //        bucketAlert.addTextField { (textField) in
        //            textField.placeholder = "Enter Weight"
        //            textField.keyboardType = .decimalPad
        //        }
        
//        bucketAlert.addAction(UIAlertAction(title: "OK", style: .default,
//                                            handler: { [weak bucketAlert] (sender) in
//                                                if alreadyScaned {
//                                                    if prime == "Yes" {
//                                                        if self.validateTimeDifference(code: code) {
//                                                            let weightTextField = (bucketAlert?.textFields?[0])!
//                                                            let weight = weightTextField.text ?? ""
//                                                            if weight != "" {
////                                                                self.navigationController?.popViewController(animated: true)
//                                                                self.barcodeTextField.text = code
//                                                                self.uploadForBucket(alreadyScanned: alreadyScaned, code: code, weigth: weight, bucketNumber: "", coil_no: "", primerreapply: "")
//                                                            }else {
////                                                                self.navigationController?.popViewController(animated: true)
//                                                            }
//                                                        }
//                                                    } else {
//                                                        //  if self.validateTimeDifference(code: code) {
//                                                        let weightTextField = (bucketAlert?.textFields?[0])!
//                                                        let weight = weightTextField.text ?? ""
//                                                        if weight != "" {
////                                                            self.navigationController?.popViewController(animated: true)
//                                                            self.barcodeTextField.text = code
//                                                            self.uploadForBucket(alreadyScanned: alreadyScaned, code: code, weigth: weight, bucketNumber: "", coil_no: "", primerreapply: "")
//                                                        }else {
////                                                            self.navigationController?.popViewController(animated: true)
//                                                        }
//                                                        // }
//                                                    }
//                                                } else {
//
//
//                                                }
//                                                //                                                }else {
//                                                //                                                   // self.yesnowstate()
//                                                //                                                    if self.option == "Yes" {
//                                                //                                                        let bucketTextField = (bucketAlert?.textFields?[0])!
//                                                //                                                        bucketNumber = bucketTextField.text ?? ""
//                                                //                                                        if bucketNumber != "" {
//                                                //                                                            self.barcodeTextField.text = code
//                                                //                                                            self.uploadForBucket(alreadyScanned: alreadyScaned, code: code, weigth: "", bucketNumber: bucketNumber, coil_no: "", primerreapply: self.option)
//                                                //                                                            self.navigationController?.popViewController(animated: true)
//                                                //
//                                                //                                                        } else {
//                                                //                                                            self.navigationController?.popViewController(animated: true)
//                                                //                                                        }
//                                                //                                                    } else {
//                                                //
//                                                //                                                        let bucketTextField = (bucketAlert?.textFields?[0])!
//                                                //                                                        bucketNumber = bucketTextField.text ?? ""
//                                                //                                                        if bucketNumber != "" {
//                                                //                                                            self.barcodeTextField.text = code
//                                                //                                                            self.uploadForBucket(alreadyScanned: alreadyScaned, code: code, weigth: weight, bucketNumber: bucketNumber, coil_no: "", primerreapply: self.option)
//                                                //                                                            self.navigationController?.popViewController(animated: true)
//                                                //
//                                                //                                                        } else {
//                                                //                                                            self.navigationController?.popViewController(animated: true)
//                                                //                                                        }
//                                                //                                                    }
//                                                //
//                                                //                                                }
//        }))
//
//        bucketAlert.addAction(UIAlertAction(title: "Cancel", style: .cancel,handler: { (_) in
//        }))
//        self.navigationController?.popViewController(animated: true)
//        self.present(bucketAlert, animated: true,completion: nil)
        
    }
    
    
    
    func yesnowstate(code: String) {
        var alreadyScaned = false
        var option = String()
        var weight = ""
        var bucketNumber = ""
        var prime = ""
        for item in self.scanHistory {
            let primerapply = item["primar_repply"] as? String
            if let jobItem = item["job_item"] as? [String:Any] {
                print("mycode:-\(jobItem["serial_no"] as! String):\(code)")
                if jobItem["serial_no"] as! String == code {
                    alreadyScaned = true
                    prime = primerapply!
                    break
                }
            }
        }
        
        let refreshAlert = UIAlertController(title: "SOP Alert", message: "Do you want to apply primer", preferredStyle: UIAlertController.Style.alert)
        refreshAlert.addAction(UIAlertAction(title: "Yes", style: .default, handler: { (action: UIAlertAction!) in
            print("Handle Ok logic here")
            self.option = action.title!
            print("option:-\(self.option)")
            
            self.checkandGet_CurrentRMtr(code: code, alreadyScaned: false)
//            let bucketAlert = UIAlertController(title: "Enter Bucket Number",
//                                                message: nil,
//                                                preferredStyle: .alert)
//            bucketAlert.addTextField { (textField) in
//                textField.placeholder = "Enter Bucket Number"
//            }
            
//            bucketAlert.addTextField { (textField) in
//                textField.placeholder = "Enter Temp"
//            }
//
//            bucketAlert.addTextField { (textField) in
//                textField.placeholder = "Enter Humidity"
//            }
//            bucketAlert.addTextField { (textField) in
//                textField.placeholder = "Enter Primer Ltr"
//            }
//
//            bucketAlert.addTextField { (textField) in
//                textField.placeholder = "Enter Thinner Ltr before 180"
//            }
//
//            bucketAlert.addTextField { (textField) in
//                textField.placeholder = "Enter Thinner Ltr"
//            }
//
//            bucketAlert.addTextField { (textField) in
//                textField.placeholder = "Enter Balance Ltr"
//            }
//
//            bucketAlert.addTextField { (textField) in
//                textField.placeholder = "DFT - Min/ Max"
//            }
//
            
//            bucketAlert.addAction(UIAlertAction(title: "OK", style: .default,
//                                                handler: { [weak bucketAlert] (sender) in
//
//                                                    // self.yesnowstate()
//
//                                                    let bucketTextField = (bucketAlert?.textFields?[0])!
//                                                    bucketNumber = bucketTextField.text ?? ""
//                                                    if bucketNumber != "" {
//                                                        self.barcodeTextField.text = code
//                                                        self.uploadForBucket(alreadyScanned: alreadyScaned, code: code, weigth: "", bucketNumber: bucketNumber, coil_no: "", primerreapply: self.option)
//                                                        self.navigationController?.popViewController(animated: true)
//                                                    } else {
//                                                        self.navigationController?.popViewController(animated: true)
//                                                    }
//        }))
//            bucketAlert.addAction(UIAlertAction(title: "Cancel",
//                                                style: .cancel,
//                                                handler: { (_) in
//                                                    self.navigationController?.popViewController(animated: true)
//            }))
//
//            self.present(bucketAlert,
//                         animated: true,
//                         completion: nil)
            
        }))
        refreshAlert.addAction(UIAlertAction(title: "No", style: .cancel, handler: { (action: UIAlertAction!) in
            print("Handle Cancel Logic here")
            self.option = action.title!
            self.checkandGet_CurrentRMtr(code: code, alreadyScaned: false)
//            self.uploadForBucket(alreadyScanned: alreadyScaned, code: code, weigth: "", bucketNumber: "", coil_no: "", primerreapply: self.option)
        }))
        self.navigationController?.popViewController(animated: true)
        self.present(refreshAlert, animated: true, completion: nil)
    }
    
    
    
    func bucketAlert(code: String) {
        var alreadyScaned = false
        
        for item in self.scanHistory {
            if let jobItem = item["job_item"] as? [String:Any] {
                if jobItem["serial_no"] as! String == code {
                    alreadyScaned = true
                    break
                }
            }
        }
        
        let bucketAlert = UIAlertController(title: "Enter Bucket Number and Weight",
                                            message: nil,
                                            preferredStyle: .alert)
        if !alreadyScaned {
            bucketAlert.addTextField { (textField) in
                textField.placeholder = "Enter Bucket Number"
            }
        }
        bucketAlert.addTextField { (textField) in
            textField.placeholder = "Enter Weight"
            textField.keyboardType = .decimalPad
        }
        
        bucketAlert.addAction(UIAlertAction(title: "OK", style: .default,
                                            handler: { [weak bucketAlert] (sender) in
                                                if alreadyScaned {
                                                    let weightTextField = (bucketAlert?.textFields?[0])!
                                                    let weight = weightTextField.text ?? ""
                                                    if weight != "" {
                                                        self.navigationController?.popViewController(animated: true)
                                                        self.barcodeTextField.text = code
                                                        self.uploadForBucket(alreadyScanned: alreadyScaned, code: code, weigth: weight, bucketNumber: "", coil_no: "", primerreapply: "")
                                                    }else {
                                                        self.navigationController?.popViewController(animated: true)
                                                    }
                                                }else {
                                                    let bucketTextField = (bucketAlert?.textFields?[0])!
                                                    let bucketNumber = bucketTextField.text ?? ""
                                                    let weightTextField = (bucketAlert?.textFields?[1])!
                                                    let weight = weightTextField.text ?? ""
                                                    if bucketNumber != "" && weight != "" {
                                                        self.navigationController?.popViewController(animated: true)
                                                        self.barcodeTextField.text = code
                                                        self.uploadForBucket(alreadyScanned: alreadyScaned, code: code, weigth: weight, bucketNumber: bucketNumber, coil_no: "", primerreapply: "")
                                                    }else {
                                                        self.navigationController?.popViewController(animated: true)
                                                    }
                                                }
        }))
        
        bucketAlert.addAction(UIAlertAction(title: "Cancel",
                                            style: .cancel,
                                            handler: { (_) in
                                                self.navigationController?.popViewController(animated: true)
        }))
        
        self.present(bucketAlert,
                     animated: true,
                     completion: nil)
        
    }
    
    
    
    func SecondStageCoil(code: String) {
        
        var alreadyScaned = false
        
        for item in self.scanHistory {
            if let jobItem = item["job_item"] as? [String:Any] {
                if jobItem["serial_no"] as! String == code {
                    alreadyScaned = true
                    break
                }
            }
        }
        
        if alreadyScaned {
            self.navigationController?.popViewController(animated: true)
            self.barcodeTextField.text = code
            self.uploadForBucket(alreadyScanned: alreadyScaned, code: code, weigth: "", bucketNumber: "", coil_no: "", primerreapply: "")
        } else {
            let bucketAlert = UIAlertController(title: "Enter Coil Number",
                                                message: nil,
                                                preferredStyle: .alert)
            
            bucketAlert.addTextField { (textField) in
                textField.placeholder = "Enter Coil Number"
            }
            bucketAlert.addAction(UIAlertAction(title: "OK", style: .default,
                                                handler: { [weak bucketAlert] (sender) in
                                                    
                                                    let bucketTextField = (bucketAlert?.textFields?[0])!
                                                    let bucketNumber = bucketTextField.text ?? ""
                                                    
                                                    if bucketNumber != ""{
                                                        self.navigationController?.popViewController(animated: true)
                                                        self.barcodeTextField.text = code
                                                        self.uploadForBucket(alreadyScanned: alreadyScaned, code: code, weigth: "", bucketNumber: "", coil_no: bucketNumber, primerreapply: "")
                                                    }else {
                                                        self.navigationController?.popViewController(animated: true)
                                                    }
                                                    
            }))
            
            bucketAlert.addAction(UIAlertAction(title: "Cancel",
                                                style: .cancel,
                                                handler: { (_) in
                                                    self.navigationController?.popViewController(animated: true)
            }))
            
            self.present(bucketAlert,
                         animated: true,
                         completion: nil)
            
            
        }
    }
    
    
    
    func uploadForBucket(alreadyScanned: Bool, code: String, weigth: String, bucketNumber:String, coil_no:String, primerreapply: String,
                         batchNo : String = "", temp : String = "", humidity : String = "", primerLtr : String = "", thinnerLtrBefore : String = "", thinnerAfter60 : String = "", balanceLtr : String = "", psrMtr : String = "", lotno : String = "", dft : String = "") {
        self.loaderView.isHidden = false
        let priority = UserDefaults.standard.object(forKey: "kUserStage") as? String ?? ""
        var param:[String:Any] = [String:Any]()
        if priority == "16" ||  priority == "17" {
            param = [
                "serial_no" : code,
                "user_id"   : UserDefaults.standard.object(forKey: "kUserId") ?? "",
                "latitude"  : self.latitutude,
                "longitude" : self.longitude,
                "coil_no" : coil_no,
                "bucket_no_\(priority)" : bucketNumber,
                alreadyScanned ? "weight_out" : "weight_in" : weigth,
                "stage_priority"   : priority,
                "primer_reapply": primerreapply,
                "dft_\(priority)" : dft,
                "lot_no_\(priority)" : lotno,
                "batch_no_\(priority)" : batchNo,
                "temp_\(priority)" : temp,
                "humidity_\(priority)" : humidity
            ]
        } else {
            param = [
                "serial_no" : code,
                "user_id"   : UserDefaults.standard.object(forKey: "kUserId") ?? "",
                "latitude"  : self.latitutude,
                "longitude" : self.longitude,
                "coil_no" : coil_no,
                "bucket_no_\(priority)" : bucketNumber,
                alreadyScanned ? "weight_out" : "weight_in" : weigth,
                "stage_priority"   : priority,
                "primer_reapply": primerreapply,
                "dft" : dft,
                "lot_no" : lotno,
                "batch_no" : batchNo,
                "temp" : temp,
                "humidity" : humidity
            ]
        }
        
        
        print("params:-\(param)")
        NetwokHandler.post(url: .uploadBarcode, object: param) { (response, error) in
            self.loaderView.isHidden = true
            if error != nil {
                self.show(alertWithTitle: "Server Alert",
                          message: error ?? "")
            }else {
                // SafeCasting Response
                if let dataResponse = response {
                    print(dataResponse)
                    self.loadScanHistory()
                    if let apiError = dataResponse["error"] as? Bool,
                        !apiError {
                        //                        self.loadScanHistory()
                    }else {
                        //                   if error == true
                        self.show(alertWithTitle: "Server Alert",
                                  message: dataResponse["message"] as? String ?? "Something went wrong, Please try again")
                    }
                    
                }
            }
        }
    }
    
    //MARK:- Difference between two times
    func findDateDiff(time1Str: String, time2Str: String) -> String {
        let timeformatter = DateFormatter()
        timeformatter.dateFormat = "yyyy-MM-dd hh:mm a" //"hh:mm a"
        print("chlal:-\(time1Str):\(time2Str)")
        guard let time1 = timeformatter.date(from: time1Str),
            let time2 = timeformatter.date(from: time2Str) else { return "" }
        
        //You can directly use from here if you have two dates
        
        let interval = time2.timeIntervalSince(time1)
        let hour = interval / 3600;
        _ = interval.truncatingRemainder(dividingBy: 3600) / 60
        _ = Int(interval)
        return "\(Int(hour))"
    }
    //MARK:- Supporting Functions
    
    func GetCurrenttime() -> String {
        timeformatter.timeStyle = .short
        // get the date time String from the date object
        let cu = timeformatter.string(from: currentDateTime)
        print("timecur:-\(cu)")
        return cu
    }
    
    func GetCurrentdate() -> String {
        //  formatter.dateStyle = .medium
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        // get the date time String from the date object
        let cu = formatter.string(from: currentDateTime)
        print("timecur:-\(cu)")
        return cu
    }
    
    func getFullcurrent() -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd hh:mm a"
        let x = f.string(from: currentDateTime)
        return x
    }
    
    func findDateDiff2(time1Str: String, time2Str: String) -> String {
        let timeformatter = DateFormatter()
        timeformatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        
        guard let time1 = timeformatter.date(from: time1Str),
            let time2 = timeformatter.date(from: time2Str) else { return "" }
        
        //You can directly use from here if you have two dates
        
        let interval = time2.timeIntervalSince(time1)
        let hour = interval / 3600;
        let minute = interval.truncatingRemainder(dividingBy: 3600) / 60
        _ = Int(interval)
        return "\(Int(hour)) Hours \(Int(minute)) Minutes"
    }
    
    
    
    func validateTimeDifference(code:String) -> Bool {
        for i in self.scanHistory {
            let ser = i["job_item"]as? [String:Any]
            print("print;\(ser?["serial_no"] as? String ?? "")")
            let currentserialno = ser?["serial_no"] as? String ?? ""
            if code == currentserialno {
                let data = String((i["created"] as? String)?.prefix(10) ?? "")
                print("dt:-\(data)")
                let currentdate = self.GetCurrentdate()
                //   if data == currentdate {
                
                let time = i["time_in"] as? String ?? ""
                print("tt:-\(time)")
                
                //MARK:- Merge Time & Date
                let dateFormatter = DateFormatter()
                dateFormatter.locale = Locale(identifier: "en_US_POSIX")
                dateFormatter.dateFormat = "yyyy-MM-dd hh:mm a"
                let string = data + " " + time
                let cpr = self.getFullcurrent()
                print("march:-\(string):cur:-\(cpr)")// "March 24, 2017 at 7:00 AM"
                let finalDate = dateFormatter.date(from: string)
                _ = finalDate?.description ?? ""
                let co = dateFormatter.string(from: finalDate!)
                
                let dated = moment(finalDate!)
                print("finest:-\(co):\(dated + 6.hours):\(currentdate)")
                let added = dated + 6.hours
                _ = "2020-02-20 01:20 PM"
                let currenttime = self.GetCurrenttime()
                
                let diff = self.findDateDiff(time1Str: string, time2Str: cpr)
                print("yo:-\(diff)")
                print("time:-\(time): \(currenttime)")
                let conver = Int(diff)
                let timeformatter = DateFormatter()
                timeformatter.dateFormat = "yyyy-MM-dd hh:mm a" //"hh:mm a"
                
                let timee = timeformatter.date(from: string)
                let mhour = moment(timee!)
                
                _ = Calendar.current.date(byAdding: .minute, value: 360, to: timee!)
                print("addhour:-\(mhour + 6.hours)")
                let prefix = mhour + 6.hours
                let changestringprefix = "\(prefix)"
                let hardestprefix = changestringprefix.prefix(16)
                
                let mess = hardestprefix.suffix(5)
                print("print:-\(mess.description)")
                let changestring = "\(added)".prefix(19)
                print("tiert:-\(changestring):cure:\(currentdate)")
                let messagetime = self.findDateDiff2(time1Str: currentdate, time2Str: String(changestring))
                print("lefthours:-\(messagetime)")
                guard conver! >= 6 else {
                    // Create the alert controller
                    let alertController = UIAlertController(title: "SOP Alert", message: "Please wait till " + mess.description + " before you can time out", preferredStyle: .alert)
                    // Create the actions
                    let okAction = UIAlertAction(title: "OK", style: UIAlertAction.Style.default) {
                        UIAlertAction in
                        self.navigationController?.popViewController(animated: true)
                    }
                    // Add the actions
                    alertController.addAction(okAction)
                    // Present the controller
                    self.present(alertController, animated: true, completion: nil)
                    return false
                }
            }
        }
        return true
    }
    
    
    
    func checkpriority(code: String) {
        
        var alreadyScaned = false
        var bucketAlert = UIAlertController()
        for item in self.scanHistory {
            if let jobItem = item["job_item"] as? [String:Any] {
                print("mycode:-\(jobItem["serial_no"] as! String):\(code)")
                if jobItem["serial_no"] as! String == code {
                    alreadyScaned = true
                    break
                }
            }
        }
        
        self.navigationController?.popViewController(animated: true)
        if !alreadyScaned {
            
//            self.navigationController?.popViewController(animated: true)
            self.checkandGet_CurrentRMtr(code: code, alreadyScaned: alreadyScaned)
            
            
//            return
//            bucketAlert = UIAlertController(title: "Enter Bucket Number and Weight",  message: nil, preferredStyle: .alert)
//            bucketAlert.addTextField { (textField) in
//                textField.placeholder = "Enter Bucket Number"
//            }
//            bucketAlert.addTextField { (textField) in
//                textField.placeholder = "Enter Weight"
//                textField.keyboardType = .decimalPad
//            }
        } else {
            
            var bucketAlert = UIAlertController()
            bucketAlert = UIAlertController(title: "Enter DFT", message: nil, preferredStyle: .alert)
            bucketAlert.addTextField { (textField) in
                textField.placeholder = "Enter DFT"
            }
            bucketAlert.addAction(UIAlertAction(title: "OK", style: .default,
                                                handler: { [weak bucketAlert] (sender) in
                self.barcodeTextField.text = code
                let bucketTextField = (bucketAlert?.textFields?[0])!
                let dft = bucketTextField.text ?? ""
                self.uploadForBucket(alreadyScanned: alreadyScaned, code: code, weigth: "", bucketNumber: "", coil_no: "", primerreapply: "", dft: dft)
            
            }))
            bucketAlert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: nil))
            present(bucketAlert, animated: true, completion: nil)
        }
        
//        bucketAlert.addAction(UIAlertAction(title: "OK", style: .default,
//                                            handler: { [weak bucketAlert] (sender) in
//                                                if alreadyScaned {
//                                                    if self.validateTimeDifference(code: code) {
//                                                        let bucketTextField = (bucketAlert?.textFields?[0])!
//                                                        let dft = bucketTextField.text ?? ""
//                                                        //  if weight != "" {
//                                                        self.navigationController?.popViewController(animated: true)
//                                                        self.barcodeTextField.text = code
//                                                        self.uploadForBucket(alreadyScanned: alreadyScaned, code: code, weigth: "", bucketNumber: "", coil_no: "", primerreapply: "", dft: dft)
//                                                        //                                                        }else {
//                                                        //                                                            self.navigationController?.popViewController(animated: true)
//                                                        //                                                        }
//                                                    }
//                                                }
//            else {
//
//                return
//
////                                                    let bucketTextField = (bucketAlert?.textFields?[0])!
////                                                    let bucketNumber = bucketTextField.text ?? ""
////                                                    let weightTextField = (bucketAlert?.textFields?[1])!
////                                                    let weight = weightTextField.text ?? ""
////                                                    if bucketNumber != "" && weight != "" {
////                                                        self.navigationController?.popViewController(animated: true)
////                                                        self.barcodeTextField.text = code
////                                                        self.uploadForBucket(alreadyScanned: alreadyScaned, code: code, weigth: weight, bucketNumber: bucketNumber, coil_no: "", primerreapply: "")
////                                                    }else {
////                                                        self.navigationController?.popViewController(animated: true)
////                                                    }
//                                                }
//        }))
//
//        bucketAlert.addAction(UIAlertAction(title: "Cancel",  style: .cancel, handler: { (_) in
//        }))
//        self.navigationController?.popViewController(animated: true)
//        self.present(bucketAlert,animated: true, completion: nil)
        
    }
    
    
    //
    func checkStage12Priority(code: String) {
        
        var alreadyScaned = false
        var bucketAlert = UIAlertController()
        for item in self.scanHistory {
            if let jobItem = item["job_item"] as? [String:Any] {
                print("mycode:-\(jobItem["serial_no"] as! String):\(code)")
                if jobItem["serial_no"] as! String == code {
                    alreadyScaned = true
                    break
                }
            }
        }
        
        if !alreadyScaned {
            self.navigationController?.popViewController(animated: true)
            checkandGet_CurrentRMtr(code: code, alreadyScaned: alreadyScaned)
            return
        } else {
            bucketAlert = UIAlertController(title: "Enter DFT", message: nil, preferredStyle: .alert)
            bucketAlert.addTextField { (textField) in
                textField.placeholder = "Enter DFT"
            }
            
            var bucketAlert = UIAlertController()
            bucketAlert = UIAlertController(title: "Enter DFT", message: nil, preferredStyle: .alert)
            bucketAlert.addTextField { (textField) in
                textField.placeholder = "Enter DFT"
            }
            bucketAlert.addAction(UIAlertAction(title: "OK", style: .default,
                                                handler: { [weak bucketAlert] (sender) in
                self.barcodeTextField.text = code
                let bucketTextField = (bucketAlert?.textFields?[0])!
                let dft = bucketTextField.text ?? ""
                self.uploadForBucket(alreadyScanned: alreadyScaned, code: code, weigth: "", bucketNumber: "", coil_no: "", primerreapply: "", dft: dft)
            
            }))
            bucketAlert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: nil))
            self.navigationController?.popViewController(animated: true)
            present(bucketAlert, animated: true, completion: nil)
        }
        
        //                bucketAlert.addTextField { (textField) in
        //                    textField.placeholder = "Enter Weight"
        //                    textField.keyboardType = .decimalPad
        //                }
        
//        bucketAlert.addAction(UIAlertAction(title: "OK", style: .default,
//                                            handler: { [weak bucketAlert] (sender) in
//                                                if alreadyScaned {
//                                                    if self.validateTimeDifference(code: code) {
//                                                        let bucketTextField = (bucketAlert?.textFields?[0])!
//                                                        let dft = bucketTextField.text ?? ""
//
//                                                        //                                                        let weightTextField = (bucketAlert?.textFields?[0])!
//                                                        //                                                        let weight = weightTextField.text ?? ""
//                                                        //                                                        if weight != "" {
//                                                        self.navigationController?.popViewController(animated: true)
//                                                        self.barcodeTextField.text = code
//                                                        self.uploadForBucket(alreadyScanned: alreadyScaned, code: code, weigth: "", bucketNumber: "", coil_no: "", primerreapply: "", dft: dft)
//                                                        //                                                        }else {
//                                                        //                                                            self.navigationController?.popViewController(animated: true)
//                                                        //                                                        }
//                                                    }
//                                                } else {
//                                                    let bucketTextField = (bucketAlert?.textFields?[0])!
//                                                    let bucketNumber = bucketTextField.text ?? ""
//                                                    let batchNo = (bucketAlert?.textFields?[1])!.text ?? ""
//                                                    let temp = (bucketAlert?.textFields?[2])!.text ?? ""
//                                                    let humidity = (bucketAlert?.textFields?[3])!.text ?? ""
//
//                                                    // let weightTextField = (bucketAlert?.textFields?[1])!
//                                                    //  let weight = weightTextField.text ?? ""
//                                                    if bucketNumber != "" {
//                                                        self.navigationController?.popViewController(animated: true)
//                                                        self.barcodeTextField.text = code
//                                                        self.uploadForBucket(alreadyScanned: alreadyScaned, code: code, weigth: "", bucketNumber: bucketNumber, coil_no: "", primerreapply: "", batchNo: batchNo, temp: temp, humidity: humidity, lotno: "\((self.currentLotNo+1))")
//                                                    }else {
//                                                        self.navigationController?.popViewController(animated: true)
//                                                    }
//                                                }
//        }))
//
//        bucketAlert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: { (_) in
//                self.navigationController?.popViewController(animated: true)
//        }))
//        self.present(bucketAlert, animated: true, completion: nil)
//
    }
    
    
    
    func createNewOrExitingLotNumber(isnew : Bool, code: String, alreadyScaned : Bool) {
        
        if !isnew {
            self.navigationController?.popViewController(animated: true)
            self.barcodeTextField.text = code
            self.uploadForBucket(alreadyScanned: alreadyScaned, code: code, weigth: "", bucketNumber: "", coil_no: "", primerreapply: self.option, lotno: "\((self.currentLotNo))")
        } else {
            var bucketAlert = UIAlertController()
            bucketAlert = UIAlertController(title: "Enter below Details", message: nil, preferredStyle: .alert)
            bucketAlert.addTextField { (textField) in
                textField.placeholder = "Enter Batch Number"
            }
            bucketAlert.addTextField { (textField) in
                textField.placeholder = "Enter Temp"
            }
            bucketAlert.addTextField { (textField) in
                textField.placeholder = "Enter Humidity"
            }
            
            bucketAlert.addTextField { (textField) in
                textField.placeholder = "Enter Thinner Value"
            }
            
            bucketAlert.addAction(UIAlertAction(title: "OK", style: .default,
                                                handler: { [weak bucketAlert] (sender) in
                
                let batchNo = (bucketAlert?.textFields?[0])!.text ?? ""
                let temp = (bucketAlert?.textFields?[1])!.text ?? ""
                let humidity = (bucketAlert?.textFields?[2])!.text ?? ""
                let enterthinnerValue = (bucketAlert?.textFields?[3])!.text ?? ""
                
                if batchNo != "" && temp != "" && humidity != "" && enterthinnerValue != "" {
                    self.navigationController?.popViewController(animated: true)
                    DispatchQueue.global(qos: .background).async {
                      self.addThinnerAPICall(thinnerVal: enterthinnerValue, isfromCreateLoad: true)
                    }
                    self.barcodeTextField.text = code
                    self.uploadForBucket(alreadyScanned: alreadyScaned, code: code, weigth: "", bucketNumber: "", coil_no: "", primerreapply:  self.option, batchNo: batchNo, temp: temp, humidity: humidity, lotno: "\((self.currentLotNo+1))")
                }else {
                    self.navigationController?.popViewController(animated: true)
                }
//            })
                
            }))
            bucketAlert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: { (_) in
                    self.navigationController?.popViewController(animated: true)
            }))
            self.present(bucketAlert, animated: true, completion: nil)
            
        }
    }
    

    
    func createNewOrExitingLotNumberStage17(isnew : Bool, code: String, alreadyScaned : Bool) {
        if !isnew {
            self.navigationController?.popViewController(animated: true)
            var bucketAlert = UIAlertController()
            bucketAlert = UIAlertController(title: "Enter Weight", message: nil, preferredStyle: .alert)
            bucketAlert.addTextField { (textField) in
                textField.placeholder = "Enter Weight"
                textField.keyboardType = .decimalPad
            }
            bucketAlert.addAction(UIAlertAction(title: "OK", style: .default, handler: { [weak bucketAlert] (sender) in
                let weight = (bucketAlert?.textFields?[0])!.text ?? ""
                self.barcodeTextField.text = code
                 self.uploadForBucket(alreadyScanned: alreadyScaned, code: code, weigth: weight, bucketNumber: "", coil_no: "", primerreapply: "", lotno: "\((self.currentLotNo))")
            }))
            bucketAlert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: nil))
            self.present(bucketAlert, animated: true, completion: nil)
    
        } else {
            var bucketAlert = UIAlertController()
            bucketAlert = UIAlertController(title: "Enter below Details", message: nil, preferredStyle: .alert)
            bucketAlert.addTextField { (textField) in
                textField.placeholder = "Enter Weight"
                textField.keyboardType = .decimalPad
            }
            bucketAlert.addTextField { (textField) in
                textField.placeholder = "Enter Batch Number"
                textField.keyboardType = .default
            }
            bucketAlert.addTextField { (textField) in
                textField.placeholder = "Enter Temp"
                textField.keyboardType = .default
            }
            bucketAlert.addTextField { (textField) in
                textField.placeholder = "Enter Humidity"
                textField.keyboardType = .default
            }
            bucketAlert.addTextField { (textField) in
                textField.placeholder = "Enter Thinner Value"
                textField.keyboardType = .default
            }
            
            
            bucketAlert.addAction(UIAlertAction(title: "OK", style: .default, handler: { [weak bucketAlert] (sender) in
                
                let weight = (bucketAlert?.textFields?[0])!.text ?? ""
                let batchNo = (bucketAlert?.textFields?[1])!.text ?? ""
                let temp = (bucketAlert?.textFields?[2])!.text ?? ""
                let humidity = (bucketAlert?.textFields?[3])!.text ?? ""
                let enterthinner = (bucketAlert?.textFields?[4])!.text ?? ""

                if batchNo != "" && temp != "" && humidity != "" && weight != "" && enterthinner != "" {
                    self.navigationController?.popViewController(animated: true)
                    self.barcodeTextField.text = code
                    DispatchQueue.global(qos: .background).async {
                      self.addThinnerAPICall(thinnerVal: enterthinner, isfromCreateLoad: true)
                    }
                    self.uploadForBucket(alreadyScanned: alreadyScaned, code: code, weigth: weight, bucketNumber: "", coil_no: "", primerreapply: "", batchNo: batchNo, temp: temp, humidity: humidity, lotno: "\((self.currentLotNo+1))")
                }else {
                    self.navigationController?.popViewController(animated: true)
                }
//            })
                
            }))
            bucketAlert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: { (_) in
                    self.navigationController?.popViewController(animated: true)
            }))
            self.present(bucketAlert, animated: true, completion: nil)
            
        }
    }
    
    
    //MARK: ADD THINNER AT STAGE 12
    func addThinnerINStage12() {
        let alertController = UIAlertController(title: "Enter Thinner value", message: "", preferredStyle: UIAlertController.Style.alert)
        alertController.addTextField { (textField : UITextField!) -> Void in
             textField.placeholder = "Enter Thinner Value"
             textField.keyboardType = .numberPad
         }
        let saveAction = UIAlertAction(title: "Save", style: UIAlertAction.Style.default, handler: { alert -> Void in
             let firstTextField = alertController.textFields![0] as UITextField
             if firstTextField.text != "" {
                 self.addThinnerAPICall(thinnerVal: firstTextField.text ?? "")
             } else {
                 self.present(alertController, animated: true, completion: nil)
             }
        })
        let cancelAction = UIAlertAction(title: "Cancel", style: UIAlertAction.Style.default, handler: {
             (action : UIAlertAction!) -> Void in })
         
        alertController.addAction(cancelAction)
        alertController.addAction(saveAction)
        self.present(alertController, animated: true, completion: nil)
    }
    
    
    
    
    //MARK: ADD THINNER API CALL
    func addThinnerAPICall(thinnerVal : String, isfromCreateLoad : Bool = false) {
        
            var curentRmtrvalue = ""
            var cuurentLot = 0
            if !isfromCreateLoad {
                self.loaderView.isHidden = false
                curentRmtrvalue = currentRMtr
                cuurentLot = currentLotNo
            } else {
                curentRmtrvalue = "0"
                cuurentLot = (currentLotNo+1)
            }
    
            var param = ["thinner_ltr" : thinnerVal, "lot_no"  : cuurentLot, "current_rmtr" : curentRmtrvalue] as [String : Any]
            var urlStr = UrlPaths.addThinner
            if checkYESNOPriority {
                urlStr = UrlPaths.addThinnerfor16Stage
                param = ["thinner_ltr_16" : thinnerVal, "lot_no_16"  : cuurentLot, "current_rmtr_16" : curentRmtrvalue] as [String : Any]
            } else if checkTimePriority {
                urlStr = UrlPaths.addThinnerfor17Stage
                param = ["thinner_ltr_17" : thinnerVal, "lot_no_17"  : cuurentLot, "current_rmtr_17" : curentRmtrvalue] as [String : Any]
            }
            print("params:-\(param)")
            print("Add thinner api name :",urlStr )
            NetwokHandler.post(url: urlStr, object: param) { (response, error) in
                if !isfromCreateLoad {
                    self.loaderView.isHidden = true
                }
                if error != nil {
                    DispatchQueue.main.async {
                        self.show(alertWithTitle: "Server Alert", message: error ?? "")
                    }
                }else {
                    if let dataResponse = response {
                        print(dataResponse)
                        if !isfromCreateLoad {
                            self.loadScanHistory()
                        } else {
                            print("IS FROM CREATE NEW LOT")
                        }
//                        self.show(alertWithTitle: "Server Alert",
//                                  message: dataResponse["message"] as? String ?? "Successfully added.")
                        if let apiError = dataResponse["error"] as? Bool,
                            !apiError {
                        }else {
                            DispatchQueue.main.async {
                            self.show(alertWithTitle: "Server Alert",
                                      message: dataResponse["message"] as? String ?? "Something went wrong, Please try again")
                            }
                        }
                    }
                }
            }
        }
    
    
    
    func CheckCurrentRMtrAndShowBothButtons(showBothButton : Bool,alreadyScaned : Bool, code : String, rmtr : String, shade : String = "") {
        
        if isStage12 || checkYESNOPriority {
            let refreshAlert = UIAlertController(title: "R.Mtr in Current Lot: \(rmtr)", message: "", preferredStyle: UIAlertController.Style.alert)
            refreshAlert.addAction(UIAlertAction(title: "Create New Lot", style: .default, handler: { (action: UIAlertAction!) in
                  print("Handle Ok logic here")
                    self.createNewOrExitingLotNumber(isnew: true, code: code, alreadyScaned: alreadyScaned)
            }))
            if showBothButton {
                refreshAlert.addAction(UIAlertAction(title: "Use Existing Lot", style: .default, handler: { (action: UIAlertAction!) in
                        self.createNewOrExitingLotNumber(isnew: false, code: code, alreadyScaned: alreadyScaned)
                }))
            }
            present(refreshAlert, animated: true, completion: nil)
        } else if checkTimePriority {
            
            let refreshAlert = UIAlertController(title: "Shade To be used is \(shade)\n R.Mtr in Current Lot: \(rmtr)", message: "", preferredStyle: UIAlertController.Style.alert)
            refreshAlert.addAction(UIAlertAction(title: "Create New Lot", style: .default, handler: { (action: UIAlertAction!) in
                  print("Handle Ok logic here")
                       self.createNewOrExitingLotNumberStage17(isnew: true, code: code, alreadyScaned: alreadyScaned)            }))
            if showBothButton {
                refreshAlert.addAction(UIAlertAction(title: "Use Existing Lot", style: .default, handler: { (action: UIAlertAction!) in
                    self.createNewOrExitingLotNumberStage17(isnew: false, code: code, alreadyScaned: alreadyScaned)
                }))
            }
            present(refreshAlert, animated: true, completion: nil)
        }
        
//
//        let refreshAlert = UIAlertController(title: "Select One", message: "", preferredStyle: UIAlertController.Style.alert)
//        refreshAlert.addAction(UIAlertAction(title: "Create New Lot", style: .default, handler: { (action: UIAlertAction!) in
//              print("Handle Ok logic here")
//            if isStage12 || checkYESNOPriority{
//                self.createNewOrExitingLotNumber(isnew: true, code: code, alreadyScaned: alreadyScaned)
//            } else if checkTimePriority {
//                self.createNewOrExitingLotNumberStage17(isnew: true, code: code, alreadyScaned: alreadyScaned)
//            }
//        }))
//        if showBothButton {
//            refreshAlert.addAction(UIAlertAction(title: "Use Existing Lot", style: .default, handler: { (action: UIAlertAction!) in
//                if isStage12 || checkYESNOPriority {
//                    self.createNewOrExitingLotNumber(isnew: false, code: code, alreadyScaned: alreadyScaned)
//                } else if checkTimePriority {
//                    self.createNewOrExitingLotNumberStage17(isnew: false, code: code, alreadyScaned: alreadyScaned)
//                }
//            }))
//        }
//        present(refreshAlert, animated: true, completion: nil)
    }
    
    
    
    //MARK: CHECK CURRENT RMTR TOTAL VALUE
    func checkandGet_CurrentRMtr(code : String, alreadyScaned : Bool) {
        self.loaderView.isHidden = false
        let param:[String:Any] = ["serial_no" : code]
        var url = UrlPaths.getRMtr12Stage
        if checkYESNOPriority {
            url = UrlPaths.getRMtr16Stage
        }
        else if checkTimePriority {
            url = UrlPaths.getRMtr17Stage
        }
        print("params>>>>",param)
        print("API NAME>>>>",url)
        NetwokHandler.post(url: url, object: param) { (response, error) in
            self.loaderView.isHidden = true
            if error != nil {
                self.show(alertWithTitle: "Server Alert", message: error ?? "")
            }else {
                //SafeCasting Response
                if let dataResponse = response {
                    print(dataResponse)
                        if let apiError = dataResponse["error"] as? Bool,
                            !apiError {
                            if let data = dataResponse["data"] as? [String:Any] {
                                if let finalRmtr = data["finalrmtr"] as? Double {
                                    if finalRmtr > 320 {
                                        print("RMTR INT: \(finalRmtr)")
                                        print("Disable use existing lot")
                                        if isStage12 || checkYESNOPriority {  //STAGE 12
                                            self.CheckCurrentRMtrAndShowBothButtons(showBothButton: false, alreadyScaned: alreadyScaned, code: code, rmtr: "\(finalRmtr)")
                                        } else if checkTimePriority { //STAGE 17
                                           let shade = data["shade"] as? String ?? ""
                                            self.confirmationForShadeStage17(shade: shade, code: code, isShowButton: true, alreadyScaned: alreadyScaned, rmtr: "\(finalRmtr)")
                                        }
                                    } else {
                                        print("Final : ", finalRmtr)
                                        if isStage12 || checkYESNOPriority {
                                            DispatchQueue.main.async {
                                                self.CheckCurrentRMtrAndShowBothButtons(showBothButton: true, alreadyScaned: alreadyScaned, code: code, rmtr: "\(finalRmtr)")
                                            }
                                        } else if checkTimePriority {   //STAGE 17
                                            let shade = data["shade"] as? String ?? ""
                                            self.confirmationForShadeStage17(shade: shade, code: code, isShowButton: true, alreadyScaned: alreadyScaned, rmtr: "\(finalRmtr)")
                                        }
                                    }
                                }
                            } else {
                                self.show(alertWithTitle: "Server Alert",
                                          message: "Something wrong with data type.")
                            }
                  }else {
                        //                   if error == true
                        self.show(alertWithTitle: "Server Alert",
                                  message: dataResponse["message"] as? String ?? "Something went wrong, Please try again")
                    }
                }
                }
            }
        }
    

    
    //MARK: CONFIRMATION ALERT FOR SHADE = STAGE 17
    func confirmationForShadeStage17(shade: String, code : String, isShowButton : Bool, alreadyScaned : Bool, rmtr : String) {
//        let refreshAlert = UIAlertController(title: "Please Confirm Shade", message: "\(shade)", preferredStyle: UIAlertController.Style.alert)
//        refreshAlert.addAction(UIAlertAction(title: "Confirm", style: .default, handler: { (action: UIAlertAction!) in
            self.CheckCurrentRMtrAndShowBothButtons(showBothButton: isShowButton, alreadyScaned: alreadyScaned, code: code, rmtr: rmtr, shade: shade)
//        }))
//        refreshAlert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: { (_) in
//                self.navigationController?.popViewController(animated: true)
//        }))
//        present(refreshAlert, animated: true, completion: nil)
    }
    
}

