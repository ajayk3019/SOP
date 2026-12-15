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


var isStage3_4_5_6_7_8: Bool {
    let stage = UserDefaults.standard.object(forKey: "kUserStage") as? String ?? ""
    return ["3","4","5","6","7","8"].contains(stage.lowercased())
}


var isStage_8: Bool {
    let stage = UserDefaults.standard.object(forKey: "kUserStage") as? String ?? ""
    return ["8"].contains(stage.lowercased())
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

var isStage19: Bool {
    let stage = (UserDefaults.standard.object(forKey: "kUserStage") as? String ?? "").lowercased()
    return ["19"].contains(stage.lowercased())
}

var isStage11: Bool {
    let stage = (UserDefaults.standard.object(forKey: "kUserStage") as? String ?? "").lowercased()
    return ["11"].contains(stage.lowercased())
}

var isStage13: Bool {
    let stage = (UserDefaults.standard.object(forKey: "kUserStage") as? String ?? "").lowercased()
    return ["13"].contains(stage.lowercased())
}

var isStage10: Bool {
    let stage = (UserDefaults.standard.object(forKey: "kUserStage") as? String ?? "").lowercased()
    return ["10"].contains(stage.lowercased())
}


var isStage14: Bool {
    let stage = (UserDefaults.standard.object(forKey: "kUserStage") as? String ?? "").lowercased()
    return ["14"].contains(stage.lowercased())
}

var plant_type: String {
    let value = (UserDefaults.standard.string(forKey: "selectedPlant"))
    return value ?? ""
}


class HomeViewController: BaseViewController, UITableViewDelegate, UITableViewDataSource, CLLocationManagerDelegate, ApICallOnHomePage {
 
    func callapi() {
         self.loadScanHistory()
    }
    
    
    @IBOutlet var barcodeTextField: UITextField!
    @IBOutlet var scanTableView: UITableView!
    @IBOutlet var stageTitleLabel: UILabel!
    @IBOutlet var loaderView: UIView!
    @IBOutlet var totalCount: UILabel!
    @IBOutlet var rmtrLbl: UILabel!
    
    @IBOutlet weak var scheduleBtn: UIButton!
    @IBOutlet weak var selectPlant: UIButton!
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
    var minimumvalue = 0.0
    var maximunvalue = 0.0
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        print("Select plant ==", UserDefaults.standard.string(forKey: "selectedPlant") as Any)
        selectPlant.setTitle((plant_type.isEmpty ? "Select Plant" : plant_type).capitalized, for: .normal)
        self.setupLocationManager()
        self.scanTableView.delegate = self
        self.scanTableView.dataSource = self
        print("datetime:-\(self.GetCurrentdate()):\(self.GetCurrenttime())")
        getMinMaxValue()
        
        print("IS STAGE 19- \(isStage19)")
        print("IS STAGE 11- \(isStage11)")
        print("IS STAGE 21- \(isPriority6)")
        
        
        if isStage12 || checkTimePriority || checkYESNOPriority || isStage14 {
            scheduleBtn.isHidden = false
        } else {
            scheduleBtn.isHidden = true
        }

        if isStage12 || checkYESNOPriority || checkTimePriority  {
//            if isStage12 {
                rmtrLbl.isHidden = false
               // viewheightContraint.constant = 55
            viewheightContraint.constant = 80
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
            //viewheightContraint.constant = 40
            viewheightContraint.constant = 65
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
    
    
    @IBAction func scheduleBtnAction(_ sender: Any) {
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "ShowDashBoardVC2") as! ShowDashBoardVC2
        vc.scanHistory = self.scanHistory
        self.navigationController?.pushViewController(vc, animated: true)
    }
    
    
    @IBAction func selectPlantType(_ sender: Any) {
        showalertForAskingPlant()
    }
    
    
    
    func showalertForAskingPlant(){
        showAlertForSelectPlant(from: self,
        oldplantSelect: {
            UserDefaults.standard.setValue("oldplant", forKey: "selectedPlant")
            self.selectPlant.setTitle("oldplant".capitalized, for: .normal)
            self.getMinMaxValue()
            self.loadScanHistory()
            
        },
        newPlantSelect: {
            UserDefaults.standard.setValue("newplant", forKey: "selectedPlant")
            self.selectPlant.setTitle("newplant".capitalized, for: .normal)
            self.getMinMaxValue()
            self.loadScanHistory()
       })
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
        UserDefaults.standard.removeObject(forKey: "kUserStage")
        UserDefaults.standard.removeObject(forKey: "selectedPlant")
        UserDefaults.standard.synchronize()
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
            if isStage12    {
                cell.timeOut.text = jobItem?["lot_no"] as? String ?? ""
            } else if checkYESNOPriority {
                cell.timeOut.text = jobItem?["lot_no_16"] as? String ?? ""
            }
            else if checkTimePriority {
               cell.timeOut.text = jobItem?["lot_no_17"] as? String ?? ""
           }
            else {
                cell.timeOut.text = currentItem["time_out"] as? String ?? ""
            }
            cell.RMeter.text = isWeightStage ? "\(jobItem!["weight"]!)" : "\(currentItem["running_meter"]!)"
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
    }
    
    
    
    
    func getRadiratorCountAPI(code: String) {
        self.loaderView.isHidden = false
        var request = URLRequest(url: URL(string: baseURl + "JobItems/raditorCount.json")!,timeoutInterval: Double.infinity)
        request.httpMethod = "GET"
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                self.loaderView.isHidden = true
            }
            guard let data = data else {
                print(String(describing: error))
                return
            }
            do {
                let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
                print(json)
                if let error = json?["error"] as? Bool, error == false  {
                    DispatchQueue.main.async {
                        print(json?["raditorcount"] as? String as Any)
                        if let valueRadiator = json?["raditorcount"] as? String, valueRadiator == "14" {
                            print(valueRadiator)
                            let vc = self.storyboard?.instantiateViewController(withIdentifier: "Stage10PlumImageVC") as! Stage10PlumImageVC
                            vc.code = code
                            vc.delegate = self
                            vc.longitude = self.longitude
                            vc.latitutude = self.latitutude
                            self.navigationController?.pushViewController(vc, animated: false)
                        } else {
                            //self.showWeightAlert(code: code)
                            self.uploadScan(code: code, withWeight: "", isStage14: false, WeightofStiffner:  "", Weightoffin: "", Weightofpipe:  "")
                        }
                    }
                }
            } catch {
                print("error")
            }
        }
        task.resume()
    }
    
    func getRadiratorCountAPIForStage21(code: String, askweight: Bool = false) {
        self.loaderView.isHidden = false
        var request = URLRequest(url: URL(string: baseURl + "JobItems/raditorCountTwentyOne.json")!,timeoutInterval: Double.infinity)
        request.httpMethod = "GET"
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            DispatchQueue.main.async {
                self.loaderView.isHidden = true
            }
            guard let data = data else {
                print(String(describing: error))
                return
            }
            do {
                let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
                print(json)
                if let error = json?["error"] as? Bool, error == false  {
                    DispatchQueue.main.async {
                        print(json?["raditorcount"] as? String as Any)
                        if let valueRadiator = json?["raditorcount"] as? String, valueRadiator == "14" || askweight {
                            print(valueRadiator)
                            let vc = self.storyboard?.instantiateViewController(withIdentifier: "Stage10PlumImageVC") as! Stage10PlumImageVC
                            vc.code = code
                            vc.delegate = self
                            vc.longitude = self.longitude
                            vc.latitutude = self.latitutude
                            vc.needWeight = askweight
                            vc.neediMage = (valueRadiator == "14")
                            self.navigationController?.pushViewController(vc, animated: false)
                        } else {
                            self.uploadScan(code: code, withWeight: "", isStage14: false, WeightofStiffner:  "", Weightoffin: "", Weightofpipe:  "")
                        }
                    }
                }
            } catch {
                print("error")
            }
        }
        task.resume()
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
                NetwokHandler.get(url: .scanHistory(id, plant_type)) { (response, error) in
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
    
    
    func uploadScan(code: String, withWeight weight:String = "", isStage14: Bool, WeightofStiffner: String, Weightoffin: String, Weightofpipe: String) {
        self.loaderView.isHidden = false
        var param:[String:Any] = [
            "serial_no" : code,
            "user_id"   : UserDefaults.standard.object(forKey: "kUserId") ?? "",
            "latitude"  : self.latitutude,
            "longitude" : self.longitude,
            "weightofStiffner": WeightofStiffner,
            "Weightoffin": Weightoffin,
            "Weightofpipe": Weightofpipe,
            "stage_priority"   : UserDefaults.standard.object(forKey: "kUserStage") as? String ?? "",
            "batch_plant": plant_type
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
                    DispatchQueue.main.asyncAfter(deadline: .now() + 4.0) {
                           //call any function
                        self.loadScanHistory()
                    }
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
    
    
    func uploadScanfor19Stage(code:String, firstreading: String = "", secondReading: String = "", thirdreading: String = "", forthreading: String = "") {
        self.loaderView.isHidden = false
        var param:[String:Any] = [
            "serial_no" : code,
            "user_id"   : UserDefaults.standard.object(forKey: "kUserId") ?? "",
            "latitude"  : self.latitutude,
            "longitude" : self.longitude,
            "weightofStiffner": "",
            "Weightoffin": "",
            "Weightofpipe": "",
            "oil_capacity" : "",
            "oil_used_for_flushing" : "",
            "first_reading" : firstreading,
            "second_reading" : secondReading,
            "third_reading" : thirdreading,
            "fourth_reading" : forthreading,
            "stage_priority"   : UserDefaults.standard.object(forKey: "kUserStage") as? String ?? "",
            "batch_plant": plant_type
        ]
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
        } else {
            self.totalMeters.text = "R.Mtr - 0"
            self.totalRunningMeter = 0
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
            } else {
                currentLotNo = 0
                self.rmtrLbl.text = "-"
                self.currentRMtr = "0"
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
            }else {
                currentLotNo = 0
                self.rmtrLbl.text = "-"
                self.currentRMtr = "0"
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
            }else {
                currentLotNo = 0
                self.rmtrLbl.text = "-"
                self.currentRMtr = "0"
            }
        }
        
        if plant_type == "" {
            showalertForAskingPlant()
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
                    } else {
                        self.navigationController?.popViewController(animated: true)
                        self.barcodeTextField.text = code
                        self.getRadiratorCountAPIForStage21(code: code, askweight: true)
//                        self.needToCheckNeedWeightIn(code: code, alreadyScaned: false)
                        // As discuss with Archit and Pradeep, removing needToCheckNeedWeightIn function, now asking weight in every condition and Image for 15 radiator only
                        
                          
//                        self.uploadScan(code: code, withWeight: "", isStage14: false, WeightofStiffner: "", Weightoffin: "", Weightofpipe: "")
//                        self.navigationController?.popViewController(animated: true)
//                        self.barcodeTextField.text = code
//                        self.performSegue(withIdentifier: "qualityCheck", sender: nil)
                    }
                } else if isStage19 && alreadyScaned {
                    self.navigationController?.popViewController(animated: true)
                    print("Yes asking for pop up")
                   // self.showstage19alerts(code: code)
                    self.checkStatusOfPlumImg(codestr: code)
                } else if isStage19 && !alreadyScaned {
                    self.navigationController?.popViewController(animated: true)
                    print("Yes asking for pop up")
                  
                     self.uploadScan(code: code, withWeight: "", isStage14: false, WeightofStiffner:  "", Weightoffin: "", Weightofpipe:  "")
                }
                else if isBucketStage {
                    self.bucketAlert(code: code)
                }
                else if checkYESNOPriority { // After scan // STAGE 16
                    // self.yesnowstate(code: code)
                    self.checkstage16priority(code: code)
                }
                else if isStage12 {
                    self.checkStage12Priority(code: code)    //STAGE 12
                }
                else if checkTimePriority { // After scan // STAGE 17
                    self.checkpriority(code: code)
                } else if SecondStagePriority {
                    self.SecondStageCoil(code: code)
                } 
//                else if isstageg9 {
////                    if alreadyScaned {
////                        self.normalScanWithoutWeight(code: code)
////                    } else {
////                        self.showstage9alerts(code: code)
////                    }
//                }
                else if isStage10 || isStage11 || isStage13 || isstageg9 || isStage3_4_5_6_7_8 {
                    self.navigationController?.popViewController(animated: true)
                    print("Yes this is stage 10 ||  11 , 13, 9")
                    if isStage10 && alreadyScaned {
                        self.getRadiratorCountAPI(code: code)
                    } else {
        
                        if isStage_8 && alreadyScaned {
                            let vc = self.storyboard?.instantiateViewController(withIdentifier: "UpdateStage8VC") as! UpdateStage8VC
                            vc.delegate = self
                            vc.longitude = self.longitude
                            vc.latitutude = self.latitutude
                            vc.code = code
                            self.navigationController?.pushViewController(vc, animated: false)
                            return
                        } else {
                            
                            self.uploadScan(code: code, withWeight: "", isStage14: false, WeightofStiffner:  "", Weightoffin: "", Weightofpipe:  "")
                        }
                        
//                    }
//                    if alreadyScaned {
//                        self.getRadiratorCountAPI(code: code)
//                    } else {
//                        self.showWeightAlert(code: code)
//                        self.uploadScan(code: code, withWeight: "", isStage14: false, WeightofStiffner:  "", Weightoffin: "", Weightofpipe:  "")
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
            vc.delegate = self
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
//        let alertController = UIAlertController(title: "Plese Enter Below Details", message: "", preferredStyle: UIAlertController.Style.alert)
//        alertController.addTextField { (textField : UITextField!) -> Void in
//            textField.placeholder = "Enter Weight of Stiffner"
//            textField.keyboardType = .decimalPad
//        }
//        let saveAction = UIAlertAction(title: "Save", style: UIAlertAction.Style.default, handler: { alert -> Void in
//            let weightofsnif = alertController.textFields![0] as UITextField
//            let weightoffin = alertController.textFields![1] as UITextField
//            let weightofpipeinclude = alertController.textFields![2] as UITextField
//            if weightofsnif.text?.isEmpty == true ||  weightoffin.text?.isEmpty == true || weightofpipeinclude.text?.isEmpty == true {
//                self.navigationController?.popViewController(animated: true)
//            } else {
                self.navigationController?.popViewController(animated: true)
                self.barcodeTextField.text = code
                self.uploadScan(code: code, withWeight: "", isStage14: isWeightAirAndWaterStage, WeightofStiffner:  "", Weightoffin: "", Weightofpipe:  "")
//            }
            //
            
//        })
//        let cancelAction = UIAlertAction(title: "Cancel", style: UIAlertAction.Style.default, handler: {
//            (action : UIAlertAction!) -> Void in
//            self.navigationController?.popViewController(animated: true)
//        })
//        alertController.addTextField { (textField : UITextField!) -> Void in
//            textField.placeholder = "Weight of 1 fin"
//            textField.keyboardType = .decimalPad
//        }
//        alertController.addTextField { (textField : UITextField!) -> Void in
//            textField.placeholder = "Weight of pipe (including accessories)"
//            textField.keyboardType = .decimalPad
//        }
//
//        alertController.addAction(saveAction)
//        alertController.addAction(cancelAction)
//
//        self.present(alertController, animated: true, completion: nil)
    }
    
    
    
    func generateParams(code: String) -> Dictionary {
        return ["serial_no"    : code
        ]
    }
    
    
    
    func checkStatusOfPlumImg(codestr: String) {
        self.loaderView.isHidden = false
        NetwokHandler.post(url: .radiatorPlumImageStatus,
                           object: generateParams(code: codestr)) { (response, error) in
            self.loaderView.isHidden = true
            if error != nil {
                self.show(alertWithTitle: "Server Alert",
                          message: error ?? "")
            }else {
                // SafeCating reponse
                if let dataResponse = response {
                    print(response!)
                    if let apiError = dataResponse["error"] as? Bool,
                       !apiError {
                        if let data = dataResponse["status"] as? String {
                            if data == "1" {
                                let vc = self.storyboard?.instantiateViewController(withIdentifier: "Stage19UploadVC") as! Stage19UploadVC
                                vc.delegate = self
                                vc.longitude = self.longitude
                                vc.latitutude = self.latitutude
                                vc.code = codestr
                                self.navigationController?.pushViewController(vc, animated: true)
                            } else {
                                self.showstage19alerts(code: codestr)
                            }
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
    
    
    
    
    func showstage19alerts(code:String) {
        
            let refreshAlert = UIAlertController(title: "Alert", message: "Is Oil Flushing Applicable?", preferredStyle: UIAlertController.Style.alert)
            refreshAlert.addAction(UIAlertAction(title: "Yes", style: .default, handler: { (action: UIAlertAction!) in
                print("show pop up")
                self.presentPOPupForStage19(code: code)
                
            }))
            refreshAlert.addAction(UIAlertAction(title: "No", style: .cancel, handler: { (_) in
                self.uploadScanfor19Stage(code: code)
            }))
            present(refreshAlert, animated: true, completion: nil)
        
    
        
        
//        let alertController = UIAlertController(title: "Plese Enter Below Details", message: "", preferredStyle: UIAlertController.Style.alert)
//        alertController.addTextField { (textField : UITextField!) -> Void in
//            textField.placeholder = "Enter Oil Capacity"
//        }
//        let saveAction = UIAlertAction(title: "Save", style: UIAlertAction.Style.default, handler: { alert -> Void in
//            let oilcapacity = alertController.textFields![0] as UITextField
//            let oilusedForFlushing = alertController.textFields![1] as UITextField
//            if oilcapacity.text?.isEmpty == true ||  oilusedForFlushing.text?.isEmpty == true  {
//                self.navigationController?.popViewController(animated: true)
//            } else {
//                self.navigationController?.popViewController(animated: true)
//                self.barcodeTextField.text = code
//                print(self.barcodeTextField.text)
//                self.uploadScanfor19Stage(code: code, oilCapacity: oilcapacity.text ?? "", oilUserforFlush: oilusedForFlushing.text ?? "")
//            }
//        })
//        let cancelAction = UIAlertAction(title: "Cancel", style: UIAlertAction.Style.default, handler: {
//            (action : UIAlertAction!) -> Void in
//            self.navigationController?.popViewController(animated: true)
//        })
//        alertController.addTextField { (textField : UITextField!) -> Void in
//            textField.placeholder = "Oil User for Flushing"
//        }
//        alertController.addAction(saveAction)
//        alertController.addAction(cancelAction)
//
//        self.present(alertController, animated: true, completion: nil)
    }
    
    
    func presentPOPupForStage19(code: String) {
                let alertController = UIAlertController(title: "Plese Enter Below Details", message: "", preferredStyle: UIAlertController.Style.alert)
                alertController.addTextField { (textField : UITextField!) -> Void in
                    textField.placeholder = "Enter first reading"
                }
                let saveAction = UIAlertAction(title: "Save", style: UIAlertAction.Style.default, handler: { alert -> Void in
                    let first_reading = alertController.textFields![0] as UITextField
                    let second_reading = alertController.textFields![1] as UITextField
                    let third_reading = alertController.textFields![2] as UITextField
                    let fourth_reading = alertController.textFields![3] as UITextField
                    if first_reading.text?.isEmpty == true || second_reading.text?.isEmpty == true || third_reading.text?.isEmpty == true || fourth_reading.text?.isEmpty == true {
                        
                    } else {
                        self.barcodeTextField.text = code
                        print(self.barcodeTextField.text)
                        self.uploadScanfor19Stage(code: code, firstreading: first_reading.text ?? "", secondReading: second_reading.text ?? "", thirdreading: third_reading.text ?? "", forthreading: fourth_reading.text ?? "")
                    }
                })
                let cancelAction = UIAlertAction(title: "Cancel", style: UIAlertAction.Style.default, handler: {
                    (action : UIAlertAction!) -> Void in
                    self.navigationController?.popViewController(animated: true)
                })
                alertController.addTextField { (textField : UITextField!) -> Void in
                    textField.placeholder = "Enter second reading"
                }
                alertController.addTextField { (textField : UITextField!) -> Void in
                    textField.placeholder = "Enter third reading"
                }
                alertController.addTextField { (textField : UITextField!) -> Void in
                    textField.placeholder = "Enter fourth reading"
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
        else if alreadyScaned && isPacking {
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
            
//            bucketAlert = UIAlertController(title: "Enter DFT", message: nil, preferredStyle: .alert)
//            bucketAlert.addTextField { (textField) in
//                textField.placeholder = "Enter DFT"
//            }
            
            var bucketAlert = UIAlertController()
            bucketAlert = UIAlertController(title: "Enter DFT", message: nil, preferredStyle: .alert)
            bucketAlert.addTextField { (textField) in
                textField.placeholder = "Enter Minimum DFT"
            }
            bucketAlert.addTextField { (textField) in
                textField.placeholder = "Enter Maximum DFT"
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
                        let maxDFT = (bucketAlert?.textFields?[1])!
                        let weight = weightTextField.text ?? ""
                        let dftmaxStr = maxDFT.text ?? ""
                        if weight != "" && dftmaxStr != "" {
//                                                                self.navigationController?.popViewController(animated: true)
                            self.barcodeTextField.text = code
                            self.uploadForBucket(alreadyScanned: alreadyScaned, code: code, weigth: weight, bucketNumber: "", coil_no: "", primerreapply: "", dft: "", dftMin: weight, maxDft: dftmaxStr)
                        }
                    }
                } else {
                    //  if self.validateTimeDifference(code: code) {
                    let weightTextField = (bucketAlert?.textFields?[0])!
                    let weight = weightTextField.text ?? ""
                    let maxDFT = (bucketAlert?.textFields?[1])!
                    let dftmaxStr = maxDFT.text ?? ""
                    if weight != "" && dftmaxStr != ""  {
//                                                            self.navigationController?.popViewController(animated: true)
                        self.barcodeTextField.text = code
                        self.uploadForBucket(alreadyScanned: alreadyScaned, code: code, weigth: weight, bucketNumber: "", coil_no: "", primerreapply: "", dft: "", dftMin: weight, maxDft: dftmaxStr)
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
            print("Handle Cancel Logic here======", action.title!)
            self.option = action.title!
            
            self.uploadForBucket(alreadyScanned: alreadyScaned, code: code, weigth: "", bucketNumber: "", coil_no: "", primerreapply: self.option, lotno: "")

          //  self.checkandGet_CurrentRMtr(code: code, alreadyScaned: false)
            //self.uploadForBucket(alreadyScanned: alreadyScaned, code: code, weigth: "", bucketNumber: "", coil_no: "", primerreapply: self.option)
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
//        
//        let bucketAlert = UIAlertController(title: "Enter Bucket Number and Weight",
//                                            message: nil,
//                                            preferredStyle: .alert)
//        if !alreadyScaned {
//            bucketAlert.addTextField { (textField) in
//                textField.placeholder = "Enter Bucket Number"
//            }
//        }
//        bucketAlert.addTextField { (textField) in
//            textField.placeholder = "Enter Weight"
//            textField.keyboardType = .decimalPad
//        }
//        
//        bucketAlert.addAction(UIAlertAction(title: "OK", style: .default,
//                                            handler: { [weak bucketAlert] (sender) in
//                                                if alreadyScaned {
//                                                    let weightTextField = (bucketAlert?.textFields?[0])!
//                                                    let weight = weightTextField.text ?? ""
//                                                    if weight != "" {
                                                        self.navigationController?.popViewController(animated: true)
                                                        self.barcodeTextField.text = code
                                                        self.uploadForBucket(alreadyScanned: alreadyScaned, code: code, weigth: "", bucketNumber: "", coil_no: "", primerreapply: "")
//                                                    }else {
//                                                        self.navigationController?.popViewController(animated: true)
//                                                    }
//                                                }else {
//                                                    let bucketTextField = (bucketAlert?.textFields?[0])!
//                                                    let bucketNumber = bucketTextField.text ?? ""
//                                                    let weightTextField = (bucketAlert?.textFields?[1])!
//                                                    let weight = weightTextField.text ?? ""
//                                                    if bucketNumber != "" && weight != "" {
//                                                        self.navigationController?.popViewController(animated: true)
//                                                        self.barcodeTextField.text = code
//                                                        self.uploadForBucket(alreadyScanned: alreadyScaned, code: code, weigth: weight, bucketNumber: bucketNumber, coil_no: "", primerreapply: "")
//                                                    }else {
//                                                        self.navigationController?.popViewController(animated: true)
//                                                    }
//                                                }
//        }))
//        
//        bucketAlert.addAction(UIAlertAction(title: "Cancel",
//                                            style: .cancel,
//                                            handler: { (_) in
//                                                self.navigationController?.popViewController(animated: true)
//        }))
//        
//        self.present(bucketAlert,
//                     animated: true,
//                     completion: nil)
        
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
        
        if !alreadyScaned {
            self.navigationController?.popViewController(animated: true)
            let bucketAlert = UIAlertController(title: "Enter Coil No. 2",
                                                message: nil,
                                                preferredStyle: .alert)
            bucketAlert.addTextField { (textField) in
                textField.placeholder = "Enter Coil No. 2"
            }
            bucketAlert.addAction(UIAlertAction(title: "OK", style: .default,
                                                handler: { [weak bucketAlert] (sender) in
                                                    
            let bucketTextField = (bucketAlert?.textFields?[0])!
            let bucketNumber = bucketTextField.text ?? ""
            if bucketNumber != ""{
                self.navigationController?.popViewController(animated: true)
                self.barcodeTextField.text = code
                self.uploadForBucket(alreadyScanned: alreadyScaned, code: code, weigth: "", bucketNumber: "", coil_no: "", primerreapply: "", coilno2: bucketNumber)
            } else {
                self.navigationController?.popViewController(animated: true)
            }
            }))
            
            bucketAlert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: { (_) in
                            self.navigationController?.popViewController(animated: true)
            }))
            
            self.present(bucketAlert,  animated: true,completion: nil)
        } else {
//            let bucketAlert = UIAlertController(title: "Enter Coil Number",
//                                                message: nil,
//                                                preferredStyle: .alert)
//            
//            bucketAlert.addTextField { (textField) in
//                textField.placeholder = "Enter Coil Number"
//            }
//            bucketAlert.addAction(UIAlertAction(title: "OK", style: .default,
//                                                handler: { [weak bucketAlert] (sender) in
//                                                    
//                                                    let bucketTextField = (bucketAlert?.textFields?[0])!
//                                                    let bucketNumber = bucketTextField.text ?? ""
//                                                    
//                                                    if bucketNumber != ""{
                                                        self.navigationController?.popViewController(animated: true)
                                                        self.barcodeTextField.text = code
                                                        self.uploadForBucket(alreadyScanned: alreadyScaned, code: code, weigth: "", bucketNumber: "", coil_no: "", primerreapply: "")
//                                                    }else {
//                                                        self.navigationController?.popViewController(animated: true)
//                                                    }
                                                    
//            }))
            
//            bucketAlert.addAction(UIAlertAction(title: "Cancel",
//                                                style: .cancel,
//                                                handler: { (_) in
//                                                    self.navigationController?.popViewController(animated: true)
//            }))
//            
//            self.present(bucketAlert,
//                         animated: true,
//                         completion: nil)
            
            
        }
    }
    
    
    
    func uploadForBucket(alreadyScanned: Bool, code: String, weigth: String, bucketNumber:String, coil_no:String, primerreapply: String,
                         batchNo : String = "", temp : String = "", humidity : String = "", primerLtr : String = "", thinnerLtrBefore : String = "", thinnerAfter60 : String = "", balanceLtr : String = "", psrMtr : String = "", lotno : String = "", dft : String = "", balanceltr : String = "", balancekg : String = "", coilno2: String = "", dftMin: String = "", maxDft: String = "") {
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
                "dft_min_\(priority)" : dftMin,
                "dft_max_\(priority)" : maxDft,
                "lot_no_\(priority)" : lotno,
                "batch_no_\(priority)" : batchNo,
                "temp_\(priority)" : temp,
                "humidity_\(priority)" : humidity,
                "balance_ltr_\(priority)" : balanceltr,
                "balance_kg_\(priority)" : balancekg,
                "batch_plant": plant_type
            ]
        } else if isStage12 {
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
                "dft_min_12" : dftMin,
                "dft_max_12" : maxDft,
                "lot_no" : lotno,  //currentLotNo
                "batch_no" : batchNo,
                "temp" : temp,
                "humidity" : humidity,
                "balance_ltr_12" : balanceltr,
                "balance_kg_12" : balancekg,
                "batch_plant": plant_type
            ]
        } else if SecondStagePriority && coilno2 != "" {
            param = [
                "serial_no" : code,
                "user_id"   : UserDefaults.standard.object(forKey: "kUserId") ?? "",
                "latitude"  : self.latitutude,
                "longitude" : self.longitude,
                "coil_no_2" : coilno2,
                "coil_no" : coil_no,
                "bucket_no_\(priority)" : bucketNumber,
                alreadyScanned ? "weight_out" : "weight_in" : weigth,
                "stage_priority"   : priority,
                "primer_reapply": primerreapply,
                "dft" : dft,
                "lot_no" : lotno,
                "batch_no" : batchNo,
                "temp" : temp,
                "humidity" : humidity,
                "batch_plant": plant_type
            ]
        }  else {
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
                "humidity" : humidity,
                "batch_plant": plant_type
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
                    } else {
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
                textField.placeholder = "Enter Minimum DFT"
            }
            bucketAlert.addTextField { (textField) in
                textField.placeholder = "Enter Maximum DFT"
            }
            bucketAlert.addAction(UIAlertAction(title: "OK", style: .default,
                                                handler: { [weak bucketAlert] (sender) in
                self.barcodeTextField.text = code
                let bucketTextField = (bucketAlert?.textFields?[0])!
                let bucketTextField2 = (bucketAlert?.textFields?[1])!
                let dft = bucketTextField.text ?? ""
                let maxdft = bucketTextField2.text ?? ""
                self.uploadForBucket(alreadyScanned: alreadyScaned, code: code, weigth: "", bucketNumber: "", coil_no: "", primerreapply: "", dft: "", dftMin: dft, maxDft: maxdft)
            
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
        self.navigationController?.popViewController(animated: true)
        if !alreadyScaned {
            self.navigationController?.popViewController(animated: true)
            checkandGet_CurrentRMtr(code: code, alreadyScaned: alreadyScaned)
            return
        } else {
//            bucketAlert = UIAlertController(title: "Enter DFT", message: nil, preferredStyle: .alert)
//            bucketAlert.addTextField { (textField) in
//                textField.placeholder = "Enter DFT"
//            }
            
//            var bucketAlert = UIAlertController()
//            bucketAlert = UIAlertController(title: "Enter DFT", message: nil, preferredStyle: .alert)
//            bucketAlert.addTextField { (textField) in
//                textField.placeholder = "Enter Minimum DFT"
//            }
//            bucketAlert.addTextField { (textField) in
//                textField.placeholder = "Enter Maximum DFT"
//            }
//            bucketAlert.addAction(UIAlertAction(title: "OK", style: .default,
//                                                handler: { [weak bucketAlert] (sender) in
//                self.barcodeTextField.text = code
//                let bucketTextField = (bucketAlert?.textFields?[0])!
//                let bucketTextField2 = (bucketAlert?.textFields?[1])!
//                let dft = bucketTextField.text ?? ""
//                let maxdft = bucketTextField2.text ?? ""
                self.uploadForBucket(alreadyScanned: alreadyScaned, code: code, weigth: "", bucketNumber: "", coil_no: "", primerreapply: "", dftMin: "", maxDft: "")
            
//            }))
//            bucketAlert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: nil))
//            self.navigationController?.popViewController(animated: true)
//            present(bucketAlert, animated: true, completion: nil)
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
    
    
    
    func    createNewOrExitingLotNumber(isnew : Bool, code: String, alreadyScaned : Bool) {
        if !isnew {
            self.navigationController?.popViewController(animated: true)
            self.barcodeTextField.text = code
            self.uploadForBucket(alreadyScanned: alreadyScaned, code: code, weigth: "", bucketNumber: "", coil_no: "", primerreapply: self.option, lotno: "\((self.currentLotNo))")
        } else {
            if self.currentLotNo == 0 {
                showAlertView(view: self, title: "ALERT", msg: "Lot No. can't not 0")
                return
            }
            var bucketAlert = UIAlertController()
            bucketAlert = UIAlertController(title: "Enter below Details", message: nil, preferredStyle: .alert)
            bucketAlert.addTextField { (textField) in
                textField.placeholder = "Enter Batch Number"
            }
            bucketAlert.addTextField { (textField) in
                textField.placeholder = "Enter Temp"
                textField.keyboardType = .numberPad
            }
            bucketAlert.addTextField { (textField) in
                textField.placeholder = "Enter Humidity"
            }
//            bucketAlert.addTextField { (textField) in
//                if isStage12 {
//                    textField.placeholder = "Enter Thinner Ltr"
//                } else {
//                    textField.placeholder = "Enter Thinner Value"
//                }
//            }
//            bucketAlert.addTextField { (textField) in
//                textField.placeholder = "Enter Previous Lot Balance (ltr)"
//            }
//            bucketAlert.addTextField { (textField) in
//                textField.placeholder = "Enter Previous Lot Balance (Kg)"
//            }
            
            bucketAlert.addAction(UIAlertAction(title: "OK", style: .default,
                                                handler: { [weak bucketAlert] (sender) in
                
                let batchNo = (bucketAlert?.textFields?[0])!.text ?? ""
                let temp = (bucketAlert?.textFields?[1])!.text ?? ""
                let humidity = (bucketAlert?.textFields?[2])!.text ?? ""
//                let enterthinnerValue = (bucketAlert?.textFields?[3])!.text ?? ""
//                let previouslotLtr = (bucketAlert?.textFields?[4])!.text ?? ""
//                let previouslotKg = (bucketAlert?.textFields?[5])!.text ?? ""
//                
//                if batchNo != "" && temp != "" && humidity != "" && enterthinnerValue != "" && previouslotLtr != "" && previouslotKg != "" {
                
                 if batchNo != "" && temp != "" && humidity != "" {
//                    let doubleTemp = Double(temp) ?? 0
//                    if doubleTemp > 38 {
//                        self.navigationController?.popViewController(animated: true)
//                        showAlertView(view: self, title: "ALERT", msg: "Temperature high")
//                        return
//                    } else if doubleTemp < 14 {
//                        self.navigationController?.popViewController(animated: true)
//                        showAlertView(view: self, title: "ALERT", msg: "Temperature low")
//                        return
//                    }
                    
                    self.navigationController?.popViewController(animated: true)
//                    DispatchQueue.global(qos: .background).async {
//                      self.addThinnerAPICall(thinnerVal: enterthinnerValue, isfromCreateLoad: true)
//                    }
                    self.barcodeTextField.text = code
                    let newLotNo = (self.currentLotNo+1)
                    self.uploadForBucket(alreadyScanned: alreadyScaned, code: code, weigth: "", bucketNumber: "", coil_no: "", primerreapply:  self.option, batchNo: batchNo, temp: temp, humidity: humidity, lotno: "\(newLotNo)", balanceltr: "", balancekg: "")
                } else {
                    self.navigationController?.popViewController(animated: true)
                    showAlertView(view: self, title: "ALERT", msg: "Please enter all details")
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
        self.navigationController?.popViewController(animated: true)
        if !isnew {
           
//            var bucketAlert = UIAlertController()
//            bucketAlert = UIAlertController(title: "Enter Weight", message: nil, preferredStyle: .alert)
//            bucketAlert.addTextField { (textField) in
//                textField.placeholder = "Enter Weight"
//                textField.keyboardType = .decimalPad
//            }
//            bucketAlert.addAction(UIAlertAction(title: "OK", style: .default, handler: { [weak bucketAlert] (sender) in
//                let weight = (bucketAlert?.textFields?[0])!.text ?? ""
//                self.barcodeTextField.text = code
                 self.uploadForBucket(alreadyScanned: alreadyScaned, code: code, weigth: "", bucketNumber: "", coil_no: "", primerreapply: "", lotno: "\((self.currentLotNo))")
//            }))
//            bucketAlert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: nil))
//            self.present(bucketAlert, animated: true, completion: nil)
    
        } else {
            if self.currentLotNo == 0 {
                showAlertView(view: self, title: "ALERT", msg: "Lot No. can't not 0")
                return
            }
            
            var bucketAlert = UIAlertController()
            bucketAlert = UIAlertController(title: "Enter below Details", message: nil, preferredStyle: .alert)
//            bucketAlert.addTextField { (textField) in
//                textField.placeholder = "Enter Weight"
//                textField.keyboardType = .decimalPad
//            }
            bucketAlert.addTextField { (textField) in
                textField.placeholder = "Enter Batch Number"
                textField.keyboardType = .default
            }
            bucketAlert.addTextField { (textField) in
                textField.placeholder = "Enter Temp"
                textField.keyboardType = .numberPad
            }
            bucketAlert.addTextField { (textField) in
                textField.placeholder = "Enter Humidity"
                textField.keyboardType = .default
            }
//            bucketAlert.addTextField { (textField) in
//                textField.placeholder = "Enter Thinner Value"
//                textField.keyboardType = .default
//            }
//            
//            bucketAlert.addTextField { (textField) in
//                textField.placeholder = "Enter Previous Lot Balance (ltr)"
//            }
//            
//            bucketAlert.addTextField { (textField) in
//                textField.placeholder = "Enter Previous Lot Balance (Kg)"
//            }
            
            bucketAlert.addAction(UIAlertAction(title: "OK", style: .default, handler: { [weak bucketAlert] (sender) in
//                let weight = (bucketAlert?.textFields?[0])!.text ?? ""
                let batchNo = (bucketAlert?.textFields?[0])!.text ?? ""
                let temp = (bucketAlert?.textFields?[1])!.text ?? ""
                let humidity = (bucketAlert?.textFields?[2])!.text ?? ""
//                let enterthinner = (bucketAlert?.textFields?[4])!.text ?? ""
//                let previouslotLtr = (bucketAlert?.textFields?[5])!.text ?? ""
//                let previouslotKg = (bucketAlert?.textFields?[6])!.text ?? ""

//                if batchNo != "" && temp != "" && humidity != "" && weight != "" && enterthinner != "" && previouslotLtr != "" && previouslotKg != "" {
                    if batchNo != "" && temp != "" && humidity != "" {
//
//                    let doubleTemp = Double(temp) ?? 0
//                    if doubleTemp > 38 {
//                        self.navigationController?.popViewController(animated: true)
//                        showAlertView(view: self, title: "ALERT", msg: "Temperature high")
//                        return
//                    } else if doubleTemp < 14 {
//                        self.navigationController?.popViewController(animated: true)
//                        showAlertView(view: self, title: "ALERT", msg: "Temperature low")
//                        return
//                    }
//                    self.navigationController?.popViewController(animated: true)
                    self.barcodeTextField.text = code
//                    DispatchQueue.global(qos: .background).async {
//                      self.addThinnerAPICall(thinnerVal: enterthinner, isfromCreateLoad: true)
//                    }
                    let newLotNo = (self.currentLotNo+1)
                    self.uploadForBucket(alreadyScanned: alreadyScaned, code: code, weigth: "", bucketNumber: "", coil_no: "", primerreapply: "", batchNo: batchNo, temp: temp, humidity: humidity, lotno: "\(newLotNo)", balanceltr: "", balancekg: "")
                }else {
                    self.navigationController?.popViewController(animated: true)
                    showAlertView(view: self, title: "ALERT", msg: "Please enter all details")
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
    
            var param = ["thinner_ltr" : thinnerVal, "lot_no"  : cuurentLot, "current_rmtr" : curentRmtrvalue, "batch_plant": plant_type] as [String : Any]
            var urlStr = UrlPaths.addThinner
            if checkYESNOPriority {
                urlStr = UrlPaths.addThinnerfor16Stage
                param = ["thinner_ltr_16" : thinnerVal, "lot_no_16"  : cuurentLot, "current_rmtr_16" : curentRmtrvalue, "batch_plant": plant_type] as [String : Any]
            } else if checkTimePriority {
                urlStr = UrlPaths.addThinnerfor17Stage
                param = ["thinner_ltr_17" : thinnerVal, "lot_no_17"  : cuurentLot, "current_rmtr_17" : curentRmtrvalue, "batch_plant": plant_type] as [String : Any]
            }
            print("params:-\(param)")
            print("Add thinner api name :",urlStr)
            NetwokHandler.post(url: urlStr, object: param) { (response, error) in
                if !isfromCreateLoad {
                    self.loaderView.isHidden = true
                }
                if error != nil {
                    DispatchQueue.main.async {
                        self.show(alertWithTitle: "Server Alert", message: error ?? "")
                    }
                } else {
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
    
    
    
    func CheckCurrentRMtrAndShowBothButtons(showBothButton : Bool,alreadyScaned : Bool, code : String, rmtr : String, shade : String = "", showCreate_new_lot: Bool = true) {
        
        if isStage12 || checkYESNOPriority {
            let refreshAlert = UIAlertController(title: "R.Mtr in Current Lot: \(rmtr)", message: "", preferredStyle: UIAlertController.Style.alert)
            if showCreate_new_lot {
                refreshAlert.addAction(UIAlertAction(title: "Create New Lot", style: .default, handler: { (action: UIAlertAction!) in
                      print("Handle Ok logic here")
                        self.createNewOrExitingLotNumber(isnew: true, code: code, alreadyScaned: alreadyScaned)
                }))
            }
            if showBothButton {
                refreshAlert.addAction(UIAlertAction(title: "Use Existing Lot", style: .default, handler: { (action: UIAlertAction!) in
                        self.createNewOrExitingLotNumber(isnew: false, code: code, alreadyScaned: alreadyScaned)
                }))
            }
            present(refreshAlert, animated: true, completion: nil)
        } else if checkTimePriority {
            
            let refreshAlert = UIAlertController(title: "Shade To be used is \(shade)\n R.Mtr in Current Lot: \(rmtr)", message: "", preferredStyle: UIAlertController.Style.alert)
            if showCreate_new_lot {
                refreshAlert.addAction(UIAlertAction(title: "Create New Lot", style: .default, handler: { (action: UIAlertAction!) in
                      print("Handle Ok logic here")
                           self.createNewOrExitingLotNumberStage17(isnew: true, code: code, alreadyScaned: alreadyScaned)
                }))
            }
            if showBothButton {
                refreshAlert.addAction(UIAlertAction(title: "Use Existing Lot", style: .default, handler: { (action: UIAlertAction!) in
                    self.createNewOrExitingLotNumberStage17(isnew: false, code: code, alreadyScaned: alreadyScaned)
                }))
            }
            present(refreshAlert, animated: true, completion: nil)
        }
    }
    
    
    
    func getMinMaxValue() {
        NetwokHandler.get(url: .getMinMaxvalue(plant_type)) { (response, error) in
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
                            if data.count > 0 {
                                if isStage12 {
                                    let minvalue12 = data[0]["minimum_12"] as? String ?? ""
                                    let maxvalue12 = data[0]["maximum_12"] as? String ?? ""
                                    self.minimumvalue = Double(minvalue12) ?? 0
                                    self.maximunvalue = Double(maxvalue12) ?? 0
                                } else if checkYESNOPriority {
                                    let minvalue16 = data[0]["minimum_16"] as? String ?? ""
                                    let maxvalue16 = data[0]["maximum_16"] as? String ?? ""
                                    self.minimumvalue = Double(minvalue16) ?? 0
                                    self.maximunvalue = Double(maxvalue16) ?? 0

                                } else if checkTimePriority {
                                    let minvalue17 = data[0]["minimum_17"] as? String ?? ""
                                    let maxvalue17 = data[0]["maximum_17"] as? String ?? ""
                                    self.minimumvalue = Double(minvalue17) ?? 0
                                    self.maximunvalue = Double(maxvalue17) ?? 0
                                }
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
    
    
//    func needToCheckNeedWeightIn(code : String, alreadyScaned : Bool) {
//        self.loaderView.isHidden = false
//        let param:[String:Any] = ["serial_no" : code, "batch_plant": plant_type]
//        print("params>>>>",param)
//        print("API NAME>>>>", UrlPaths.checkNeedToCheckWeightIn)
//        NetwokHandler.post(url: UrlPaths.checkNeedToCheckWeightIn, object: param) { (response, error) in
//            self.loaderView.isHidden = true
//            if error != nil {
//                self.show(alertWithTitle: "Server Alert", message: error ?? "")
//            }else {
//                //SafeCasting Response
//                if let dataResponse = response {
//                    print(dataResponse)
//                    if let apiError = dataResponse["error"] as? Bool,
//                       !apiError {
//                        let data = dataResponse
//                        let raditorcountstatus = data["raditorcountstatus"] as? String ?? ""
//                        print("Raditorcountstatus ==>", raditorcountstatus)
//                        if data["raditorcountstatus"] as? String ?? "" == "1" {
//                            print("Need to show pop up ==>")
////                            var bucketAlert = UIAlertController()
////                            bucketAlert = UIAlertController(title: "Enter Weight", message: nil, preferredStyle: .alert)
////                            bucketAlert.addTextField { (textField) in
////                                textField.placeholder = "Enter Weight"
////                            }
////                            bucketAlert.addAction(UIAlertAction(title: "OK", style: .default,
////                                                                handler: { [weak bucketAlert] (sender) in
////                                self.barcodeTextField.text = code
////                                let weightTextField = (bucketAlert?.textFields?[0])!
////                                if weightTextField.text ?? "" != "" {
////                                    self.uploadScan(code: code, withWeight: weightTextField.text ?? "", isStage14: false, WeightofStiffner: "", Weightoffin: "", Weightofpipe: "")
////                                }
////                            }))
////                            bucketAlert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: nil))
////                            self.present(bucketAlert, animated: true, completion: nil)
//                            self.getRadiratorCountAPIForStage21(code: code, askweight: true)
//                        } else {
//                            
//                            self.getRadiratorCountAPIForStage21(code: code)
//                            
//                            
////                            self.uploadScan(code: code, withWeight: "", isStage14: false, WeightofStiffner: "", Weightoffin: "", Weightofpipe: "")
//                        }
//                       
//                    }
//                }
//            }
//        }
//    }
//    
    
    //MARK: CHECK CURRENT RMTR TOTAL VALUE
    func checkandGet_CurrentRMtr(code : String, alreadyScaned : Bool) {
        self.loaderView.isHidden = false
        let param:[String:Any] = ["serial_no" : code, "batch_plant": plant_type]
        var url = UrlPaths.getBatchMessage12
        if checkYESNOPriority {
            url = UrlPaths.getBatchMessage16
        }
        else if checkTimePriority {
            url = UrlPaths.getBatchMessage17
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
                             let data = dataResponse
                                let finalRmtr = data["finalrmtr"] as? Double ?? 0
                                if data["create_new_lot"] as? Int == 1 {
                                    
                                    if isStage12 || checkYESNOPriority {  //STAGE 12
                                        self.CheckCurrentRMtrAndShowBothButtons(showBothButton: false, alreadyScaned: alreadyScaned, code: code, rmtr: "\(finalRmtr)")
                                    } else if checkTimePriority { //STAGE 17
                                        let shade = data["shade"] as? String ?? ""
                                        self.confirmationForShadeStage17(shade: shade, code: code, isShowButton: false, alreadyScaned: alreadyScaned, rmtr: "\(finalRmtr)")
                                    }
                                    
                                    
                                } else {
                                    
                                    if isStage12 || checkYESNOPriority {
                                        DispatchQueue.main.async {
                                            self.CheckCurrentRMtrAndShowBothButtons(showBothButton: true, alreadyScaned: alreadyScaned, code: code, rmtr: "\(finalRmtr)", showCreate_new_lot: false)
                                        }
                                    } else if checkTimePriority {   //STAGE 17
                                        let shade = data["shade"] as? String ?? ""
                                        self.confirmationForShadeStage17(shade: shade, code: code, isShowButton: true, alreadyScaned: alreadyScaned, rmtr: "\(finalRmtr)", show_createNewbtn: false)
                                    } else {
                                        print("Nothing is happening..")
                                    }
                                    
                                }
                                
//                            } else {
//                                self.show(alertWithTitle: "Server Alert",
//                                          message: "Something wrong with data type.")
//                            }
                  }else {
                        //                   if error == true
                        self.show(alertWithTitle: "Server Alert",
                                  message: dataResponse["message"] as? String ?? "Something went wrong, Please try again")
                    }
                }
                }
            }
        }
    
    
//    //MARK: CHECK CURRENT RMTR TOTAL VALUE
//    func checkandGet_CurrentRMtr(code : String, alreadyScaned : Bool) {
//        self.loaderView.isHidden = false
//        let param:[String:Any] = ["serial_no" : code, "batch_plant": plant_type]
//        var url = UrlPaths.getRMtr12Stage
//        if checkYESNOPriority {
//            url = UrlPaths.getRMtr16Stage
//        }
//        else if checkTimePriority {
//            url = UrlPaths.getRMtr17Stage
//        }
//        print("params>>>>",param)
//        print("API NAME>>>>",url)
//        NetwokHandler.post(url: url, object: param) { (response, error) in
//            self.loaderView.isHidden = true
//            if error != nil {
//                self.show(alertWithTitle: "Server Alert", message: error ?? "")
//            }else {
//                //SafeCasting Response
//                if let dataResponse = response {
//                    print(dataResponse)
//                        if let apiError = dataResponse["error"] as? Bool,
//                            !apiError {
//                            if let data = dataResponse["data"] as? [String:Any] {
//                                if let finalRmtr = data["finalrmtr"] as? Double {
//                                    if finalRmtr > self.maximunvalue {
//                                        print("RMTR INT: \(finalRmtr)")
//                                        print("Disable use existing lot")
//                                        if isStage12 || checkYESNOPriority {  //STAGE 12
//                                            self.CheckCurrentRMtrAndShowBothButtons(showBothButton: false, alreadyScaned: alreadyScaned, code: code, rmtr: "\(finalRmtr)")
//                                        } else if checkTimePriority { //STAGE 17
//                                            let shade = data["shade"] as? String ?? ""
//                                            self.confirmationForShadeStage17(shade: shade, code: code, isShowButton: false, alreadyScaned: alreadyScaned, rmtr: "\(finalRmtr)")
//                                        }
//                                    } else if finalRmtr > self.minimumvalue && finalRmtr <= self.maximunvalue {
//                                        print("Final : ", finalRmtr)
//                                        if isStage12 || checkYESNOPriority {
//                                            DispatchQueue.main.async {
//                                                self.CheckCurrentRMtrAndShowBothButtons(showBothButton: true, alreadyScaned: alreadyScaned, code: code, rmtr: "\(finalRmtr)")
//                                            }
//                                        } else if checkTimePriority {   //STAGE 17
//                                            let shade = data["shade"] as? String ?? ""
//                                            self.confirmationForShadeStage17(shade: shade, code: code, isShowButton: true, alreadyScaned: alreadyScaned, rmtr: "\(finalRmtr)")
//                                        } else {
//                                            print("Nothing is happening..")
//                                        }
//                                        
//                                    } else {
//                                        if isStage12 || checkYESNOPriority {
//                                            DispatchQueue.main.async {
//                                                self.CheckCurrentRMtrAndShowBothButtons(showBothButton: true, alreadyScaned: alreadyScaned, code: code, rmtr: "\(finalRmtr)", showCreate_new_lot: false)
//                                            }
//                                        } else if checkTimePriority {   //STAGE 17
//                                            let shade = data["shade"] as? String ?? ""
//                                            self.confirmationForShadeStage17(shade: shade, code: code, isShowButton: true, alreadyScaned: alreadyScaned, rmtr: "\(finalRmtr)", show_createNewbtn: false)
//                                        } else {
//                                            print("Nothing is happening..")
//                                        }
//                                    }
//                                }
//                            } else {
//                                self.show(alertWithTitle: "Server Alert",
//                                          message: "Something wrong with data type.")
//                            }
//                  }else {
//                        //                   if error == true
//                        self.show(alertWithTitle: "Server Alert",
//                                  message: dataResponse["message"] as? String ?? "Something went wrong, Please try again")
//                    }
//                }
//                }
//            }
//        }
    

    
    //MARK: CONFIRMATION ALERT FOR SHADE = STAGE 17
    func confirmationForShadeStage17(shade: String, code : String, isShowButton : Bool, alreadyScaned : Bool, rmtr : String, show_createNewbtn: Bool = true) {
//        let refreshAlert = UIAlertController(title: "Please Confirm Shade", message: "\(shade)", preferredStyle: UIAlertController.Style.alert)
//        refreshAlert.addAction(UIAlertAction(title: "Confirm", style: .default, handler: { (action: UIAlertAction!) in
            self.CheckCurrentRMtrAndShowBothButtons(showBothButton: isShowButton, alreadyScaned: alreadyScaned, code: code, rmtr: rmtr, shade: shade, showCreate_new_lot: show_createNewbtn)
//        }))
//        refreshAlert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: { (_) in
//                self.navigationController?.popViewController(animated: true)
//        }))
//        present(refreshAlert, animated: true, completion: nil)
    }
    
}


