//
//  Stage22DashBoardVC.swift
//  SOP
//
//  Created by Ajay kumar on 02/01/23.
//  Copyright © 2023 StarTrack. All rights reserved.
//

import UIKit
import BarcodeScanner
import CoreLocation

class Stage22DashBoardVC: BaseViewController, CLLocationManagerDelegate {

    
    @IBOutlet weak var tableview: UITableView!
    @IBOutlet weak var countLbl: UILabel!
    var getHistory = [[String : Any]]()
    @IBOutlet var loaderView: UIView!
    let locationManager = CLLocationManager()
    var latitutude = String()
    var longitude = String()
    var barcode = String()
    
    
    override func viewDidLoad() {
        super.viewDidLoad()

        self.setupLocationManager()
        tableview.delegate = self
        tableview.dataSource = self
        tableview.reloadData()
        getScanvalue()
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
    
    
    
    
    
    func getScanvalue(isfromScan: Bool = false) {
        self.loaderView.isHidden = false
        let id = UserDefaults.standard.object(forKey: "kUserId") as? String ?? ""
        NetwokHandler.get(url: .scanStage22History(id)) { (response, error) in
            self.loaderView.isHidden = true
            if error != nil {
                if isfromScan {
                    self.getHistory = []
                    self.tableview.reloadData()
                    self.countLbl.text = "Total Count - 0"
                } else {
                    self.show(alertWithTitle: "Server Alert", message: error ?? "")
                }
            }else {
                // SafeCasting Response
                if let dataResponse = response {
                    print(dataResponse)
                    if let apiError = dataResponse["error"] as? Bool,
                        !apiError {
                        self.responseHandler(data: dataResponse)
                    } else {
                        //                            if error == true
                        self.getHistory = []
                        self.tableview.reloadData()
                        self.countLbl.text = "Total Count - 0"
                        self.show(alertWithTitle: "Server Alert",
                                  message: dataResponse["message"] as? String ?? "Something went wrong, Please try again")
                    }
                }
            }
        }
    }
    
    
    
    //MARK:- Supporting Function
    func responseHandler(data: JSON) {
        if let jobItemHistories = data["data"] as? [[String:Any]] {
            self.getHistory = jobItemHistories
            self.countLbl.text = "Total Count - \(self.getHistory.count)"
            self.tableview.reloadData()
        }
    }
    
    
    
    @IBAction func ScanbarcodeButtonAction(_ sender: UIButton) {
        let barCodeViewController = BarcodeScannerViewController()
        barCodeViewController.codeDelegate = self
        navigationController?.pushViewController(barCodeViewController, animated: true)
    }
    

    
    @IBAction func invoiceListBtnAction(_ sender: UIButton) {
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "InvoiceListVC") as! InvoiceListVC
        self.navigationController?.pushViewController(vc, animated: true)
    }


    @IBAction func logoutBtnAction(_ sender: UIButton) {
        UserDefaults.standard.removeObject(forKey: "stageName")
        UserDefaults.standard.removeObject(forKey: "kUserId")
        UserDefaults.standard.removeObject(forKey: "kUserStage")
        APPDELEGATE.goBackOnLOgin()
    }
    
    
    
}




//MARK:- Barcode Delegate
extension Stage22DashBoardVC: BarcodeScannerCodeDelegate {
    
    func scanner(_ controller: BarcodeScannerViewController, didCaptureCode code: String, type: String) {
        print(code)
        self.navigationController?.popViewController(animated: true)
        barcode = code
        self.checkAlreadyScanOrNot(code: code)
    }
    
    
    func navigate(isAlreadyScannedBarcode: Bool, codestr: String) {
        if  isAlreadyScannedBarcode {
            let vc = self.storyboard?.instantiateViewController(withIdentifier: "CheckOutStage22VC") as! CheckOutStage22VC
            vc.code = codestr
            vc.delegate = self
            vc.getlongitude = longitude
            vc.getlatitutude = latitutude
            self.navigationController?.pushViewController(vc, animated: true)
        } else {
            let alert = UIAlertController(title: "Alert", message: "Do you want to generate invoice?", preferredStyle: UIAlertController.Style.alert)
            // add the actions (buttons)
            alert.addAction(UIAlertAction(title: "No", style: UIAlertAction.Style.cancel, handler: { _ in
                self.generateInvoice(code: codestr, invoicegenerate: 0, transportername: "", placeofsupply: "", vehicleNo: "", insurance_no: "", insurance_charges: "", freight_charges: "", billing_address: "", consignee_to: "", address: "", gstin: "", state: "", state_code: "", transporter_gst_no: "")
            }))
            alert.addAction(UIAlertAction(title: "Yes", style: UIAlertAction.Style.default, handler:  { _ in
                let vc = self.storyboard?.instantiateViewController(withIdentifier: "EnterInvoiceGeneratorVC") as! EnterInvoiceGeneratorVC
                vc.delegate = self
                self.present(vc, animated: true, completion: nil)
            }))
            self.present(alert, animated: true, completion: nil)
        }
    }
    
    
    
    func askForRegenerateInvoice() {
        let alert = UIAlertController(title: "Alert\n\nScan 2", message: "Invoice for this barcode is not generated yet. Do you want to generate the invoice?", preferredStyle: UIAlertController.Style.alert)
        alert.addAction(UIAlertAction(title: "No", style: UIAlertAction.Style.cancel, handler: nil))
        alert.addAction(UIAlertAction(title: "Yes", style: UIAlertAction.Style.default, handler:  { _ in
            let vc = self.storyboard?.instantiateViewController(withIdentifier: "EnterInvoiceGeneratorVC") as! EnterInvoiceGeneratorVC
            vc.delegate = self
            vc.isFromReScan = true
            self.present(vc, animated: true, completion: nil)
        }))
        self.present(alert, animated: true, completion: nil)
    }
    
    
    
    func isAlreadyScanned(code: String) -> Bool {
        var alreadyScaned = false
        for item in self.getHistory {
            if let jobItem = item["job_item"] as? [String:Any] {
                if jobItem["serial_no"] as! String == code {
                    alreadyScaned = true
                    break
                }
            }
        }
        return alreadyScaned
    }
    
    
    func generateInvoice(code: String, invoicegenerate: Int, transportername: String, placeofsupply: String, vehicleNo: String, invoice_no: String = "", insurance_no: String, insurance_charges: String, freight_charges: String, billing_address : String, consignee_to: String, address: String, gstin: String, state: String, state_code: String, transporter_gst_no: String, isfromRescanBarCode: Bool = false) {
        
        self.loaderView.isHidden = false
        let param = [
            "serial_number" : "\(code)",
            "user_id"   : UserDefaults.standard.object(forKey: "kUserId") ?? "",
            "latitude"  : self.latitutude,
            "longitude" : self.longitude,
            "invoice_generate": invoicegenerate,
            "transporter_name": transportername,
            "transporter_gst_no": transporter_gst_no,
            "place_of_supply": placeofsupply,
            "vehicle_no": vehicleNo,
            "invoice_no" : invoice_no,
            "insurance_no" : insurance_no,
            "insurance_charges" : insurance_charges,
            "freight_charges" : freight_charges,
            "billing_address" : billing_address,
            "consignee_to" : consignee_to,
            "address" : address,
            "gstin" : gstin,
            "state": state,
            "state_code": state_code
        ]
        
        print("params:-\(param)")
        print(code)
        NetwokHandler.post(url: isfromRescanBarCode ? .sendInvoiceGeneratorAPIInvoiceYes : .sendInvoiceGeneratorAPI, object: param) { (response, error) in
            self.loaderView.isHidden = true
            if error != nil {
                self.show(alertWithTitle: "Server Alert", message: error ?? "")
            }else {
                if let dataResponse = response {
                    print(dataResponse)
//                    self.loadScanHistory()
                    if let apiError = dataResponse["error"] as? Bool,
                        !apiError {
                        self.getScanvalue(isfromScan: true)
                    } else {
                        //                   if error == true
                        self.show(alertWithTitle: "Server Alert",
                                  message: dataResponse["message"] as? String ?? "Something went wrong, Please try again")
                    }
                    
                }
            }
        }
        
    }
    
    
    func checkAlreadyScanOrNot(code: String) {
        
        self.loaderView.isHidden = false
        let param = [
            "serial_number" : "\(code)",
        ]
        print("params:-\(param)")
        print(code)
        NetwokHandler.post(url: .alreadyScanAPI, object: param) { (response, error) in
            self.loaderView.isHidden = true
            if error != nil {
                self.show(alertWithTitle: "Server Alert", message: error ?? "")
            }else {
                if let dataResponse = response {
                    print(dataResponse)
//                    self.loadScanHistory()
                    if let apiError = dataResponse["error"] as? Bool,
                        !apiError {
                        if let statuscode = dataResponse["status"] as? Int {
                            if statuscode == 2 {
                                let invoiceStation = dataResponse["invoice_status"] as? Int ?? 0
                                print("=====>", invoiceStation)
                                if invoiceStation == 0 {
                                    self.askForRegenerateInvoice()
                                } else {
                                    self.navigate(isAlreadyScannedBarcode: true, codestr: code)
                                }
                            } else if statuscode == 1 {
                                self.navigate(isAlreadyScannedBarcode: false, codestr: code)
                            }
                        }
                    } else {
                        //                   if error == true
                        self.show(alertWithTitle: "Server Alert",
                                  message: dataResponse["message"] as? String ?? "Something went wrong, Please try again")
                    }
                    
                }
            }
        }
        
    }
    
    
    

}





extension Stage22DashBoardVC: SubmitInvoiceDetails {
    
    
    func submitAction(transportname: String, supply: String, vehical: String, invoice_no: String, insurance_no: String, insuranceCharge: String, frieght: String, billingAdd: String, consigeeto: String, address: String, gst: String, state: String, statecode: String, transporter_gst : String, isfromReScan: Bool) {
        
        self.generateInvoice(code: barcode, invoicegenerate: 1, transportername: transportname, placeofsupply: supply, vehicleNo: vehical, invoice_no: invoice_no, insurance_no: insurance_no, insurance_charges: insuranceCharge, freight_charges: frieght, billing_address: billingAdd, consignee_to: consigeeto, address: address, gstin: gst, state: state, state_code: statecode, transporter_gst_no: transporter_gst, isfromRescanBarCode: isfromReScan)
    }
    

}





extension Stage22DashBoardVC : UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return getHistory.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Stage22TableCell", for: indexPath) as! Stage22TableCell
        let dict = getHistory[indexPath.row]
        let jobitem = dict["job_item"] as? [String:Any] ?? [:]
        let code = jobitem["serial_no"] as? String ?? ""
        let dateIn = dict["date_in"] as? String ?? ""
        let dateOut = dict["date_out"] as? String ?? ""
        cell.codeLbl.text = code
        cell.in_dateLbl.text = String(dateIn.prefix(10))
        cell.out_dateLbl.text = String(dateOut.prefix(10))
        
        return cell
    }
    
    
    
}


extension Stage22DashBoardVC {
    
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



extension Stage22DashBoardVC: ApicallOnbackDelegate{
    
    func submit() {
        self.getScanvalue(isfromScan: false)
    }
    
    
    
}
