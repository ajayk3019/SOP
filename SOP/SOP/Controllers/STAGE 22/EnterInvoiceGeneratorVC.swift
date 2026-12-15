//
//  EnterInvoiceGeneratorVC.swift
//  SOP
//
//  Created by Ajay kumar on 03/01/23.
//  Copyright © 2023 StarTrack. All rights reserved.
//

import UIKit

protocol SubmitInvoiceDetails: AnyObject {
    func submitAction(transportname: String, supply: String, vehical: String, invoice_no: String, insurance_no: String, insuranceCharge: String, frieght: String, billingAdd: String, consigeeto: String, address: String, gst: String, state: String, statecode: String, transporter_gst: String, isfromReScan: Bool)
}


class EnterInvoiceGeneratorVC: UIViewController {
    
    
    @IBOutlet weak var mainview: UIView!
    
    @IBOutlet weak var vehicleText: UITextField!
    @IBOutlet weak var supplyplaceText: UITextField!
    @IBOutlet weak var transporterNameText: UITextField!
    @IBOutlet weak var invoice_no_Text: UITextField!
    var delegate: SubmitInvoiceDetails?
    
    @IBOutlet weak var consigneetext: UITextField!
    @IBOutlet weak var gstinText: UITextField!
    @IBOutlet weak var addressText: UITextField!
    @IBOutlet weak var statetext: UITextField!
    @IBOutlet weak var stateCodeText: UITextField!
    @IBOutlet weak var insuranceText: UITextField!
    @IBOutlet weak var insurance_chargetext: UITextField!
    @IBOutlet weak var freightChargeText: UITextField!
    @IBOutlet weak var yesbtn: UIButton!
    @IBOutlet weak var nobtn: UIButton!
    @IBOutlet weak var billingaddressView: UIView!
    
    @IBOutlet weak var transporterGstnoTextField: UITextField!
    @IBOutlet weak var addressheight: NSLayoutConstraint!
    var is_same_billing = true
    var isFromReScan = false
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        mainview.layer.cornerRadius = 12
        mainview.clipsToBounds = true
        addressheight.constant = 0
        billingaddressView.isHidden = true
    }
    

    @IBAction func submitAction(_ sender: UIButton) {
        
        if transporterNameText.text == "" {
            showAlertView(view: self, title: "Alert", msg: "Please enter transporter name")
        } else if supplyplaceText.text == "" {
            showAlertView(view: self, title: "Alert", msg: "Please enter supply place")
        } else if vehicleText.text == "" {
            showAlertView(view: self, title: "Alert", msg: "Please enter vehicle No.")
        } else {
            
            let value = (is_same_billing == true) ? "Yes" :  "No"
            delegate?.submitAction(transportname: transporterNameText.text ?? "", supply: supplyplaceText.text ?? "", vehical: vehicleText.text ?? "", invoice_no: invoice_no_Text.text ?? "", insurance_no: insuranceText.text ?? "", insuranceCharge: insurance_chargetext.text ?? "", frieght: freightChargeText.text ?? "", billingAdd: value, consigeeto: consigneetext.text ?? "", address: addressText.text ?? "", gst: gstinText.text ?? "", state: statetext.text ?? "", statecode: stateCodeText.text ?? "", transporter_gst: transporterGstnoTextField.text ?? "", isfromReScan: isFromReScan)
            
            dismiss(animated: true)
        }
    }
    
    
    @IBAction func yesbtnAction(_ sender: Any) {
        nobtn.setImage(UIImage(named: "uncheck"), for: .normal)
        yesbtn.setImage(UIImage(named: "checkbox"), for: .normal)
        is_same_billing = true
        addressheight.constant = 0
        billingaddressView.isHidden = true
        consigneetext.text = ""
        gstinText.text = ""
        addressText.text = ""
        statetext.text = ""
        stateCodeText.text = ""
    }
    
    @IBAction func nobtnAction(_ sender: Any) {
        yesbtn.setImage(UIImage(named: "uncheck"), for: .normal)
        nobtn.setImage(UIImage(named: "checkbox"), for: .normal)
        addressheight.constant = 310
        is_same_billing = false
        billingaddressView.isHidden = false

    }
    
    
    @IBAction func cancelAction(_ sender: UIButton) {
          dismiss(animated: true)
    }
    
    
    
}
