//
//  Stage10PlumImageVC.swift
//  SOP
//
//  Created by Ajay Kumar on 04/05/23.
//  Copyright © 2023 StarTrack. All rights reserved.
//

import UIKit


import UIKit
import CropViewController
import Alamofire

protocol ApICallOnHomePage : AnyObject {
    func callapi()
}


class Stage10PlumImageVC: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate, CropViewControllerDelegate  {

    
    @IBOutlet weak var imgUrlLbl: UILabel!
    @IBOutlet var loaderView: UIView!
    @IBOutlet var plmimageView: UIView!
    var selectInspectonImg = UIImage()
    var code = String()
    var latitutude = String()
    var longitude = String()
    var needWeight = Bool()
    var neediMage = Bool()
    
    @IBOutlet weak var weightViewH: NSLayoutConstraint!
    @IBOutlet weak var weightview: UIView!
    @IBOutlet weak var textFieldHeight: NSLayoutConstraint!
    @IBOutlet weak var enterweightText: UITextField!
    @IBOutlet weak var enterconfirmweightText: UITextField!
    @IBOutlet weak var dftInsideText: UITextField!
    @IBOutlet weak var dftOutsideText: UITextField!
    weak var delegate : ApICallOnHomePage?
    
    @IBOutlet weak var imageVwH: NSLayoutConstraint!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        loaderView.isHidden = true
        // Do any additional setup after loading the view.
        if !needWeight {
            weightview.isHidden = true
            weightViewH.constant = 0
//            enterweightText.isHidden = true
//            textFieldHeight.constant = 0
       }
        if !neediMage {
            plmimageView.isHidden = true
            imageVwH.constant = 0
      }
        print("Need weight ==", needWeight)
        print("Need Image ==>", neediMage)
    }
    
   
    @IBAction func selectimgAction(_ sender: UIButton) {
        self.openAlertforCamera()
    }
    
    @IBAction func backImage(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    
    @IBAction func uploadReportAction(_ sender: UIButton) {
         if imgUrlLbl.text == "No Image" && neediMage {
             showAlertView(view: self, title: "SOP", msg: "Please select Plum test image")
             return
         }
        if needWeight  {
            if (enterweightText.text == "") {
                showAlertView(view: self, title: "SOP", msg: "Please enter weight")
                return
            }
            if (enterconfirmweightText.text == "") {
                showAlertView(view: self, title: "SOP", msg: "Please enter confirm weight")
                return
            }
            if (enterweightText.text != enterconfirmweightText.text) {
                showAlertView(view: self, title: "SOP", msg: "Weight and confirm weight should be same")
                return
            }
            // DFT Inside / DFT Outside are optional.
        }
//        else if enterweightText.text == "" {
//             showAlertView(view: self, title: "SOP", msg: "Please enter weight")
//         }
//        else {
            uploadScanWithImage()
//         }
    }
    
    
    
    
    func openAlertforCamera() {
         let refreshAlert = UIAlertController(title: "Select Image from", message: "", preferredStyle: UIAlertController.Style.actionSheet)
         refreshAlert.addAction(UIAlertAction(title: "Camera", style: .default, handler: { (action: UIAlertAction!) in
             self.getImage(fromSourceType: .camera)
         }))
         refreshAlert.addAction(UIAlertAction(title: "Gallery", style: .default, handler: { (action: UIAlertAction!) in
            self.getImage(fromSourceType: .photoLibrary)
         }))
         refreshAlert.addAction(UIAlertAction(title: "Cancel", style: .cancel, handler: nil))
         present(refreshAlert, animated: true, completion: nil)
    }
    
    
    
    
    //get image from source type
    private func getImage(fromSourceType sourceType: UIImagePickerController.SourceType) {
           //Check is source type available
           if UIImagePickerController.isSourceTypeAvailable(sourceType) {
               let imagePickerController = UIImagePickerController()
               imagePickerController.delegate = self
               imagePickerController.sourceType = sourceType
//               imagePickerController.allowsEditing = true
//               imagePickerController.mediaTypes = [kUTTypeImage as String]
               self.present(imagePickerController, animated: true, completion: nil)
           }
    }

    
       //MARK:- UIImagePickerViewDelegate.
       func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
               self.dismiss(animated: true) { [weak self] in
                   guard let image = info[.originalImage] as? UIImage  else { return }
                   if #available(iOS 11.0, *) {
                       if let url = info[UIImagePickerController.InfoKey.imageURL] as? URL {
                           print(url.lastPathComponent)
                           self?.imgUrlLbl.text =  "\(url.lastPathComponent)"
//                           self?.selectImgname[self?.lastselectedIndex ?? 0] =
                       } else {
//                           self?.selectImgname[self?.lastselectedIndex ?? 0] =
                           self?.imgUrlLbl.text =  "\(Date().timeIntervalSince1970).png"
                       }
                       self?.presentCropViewController(image: image)
                   }
                   

           }
       }
    
    
    
    func presentCropViewController(image : UIImage) {
         let cropViewController = CropViewController(image: image)
         cropViewController.delegate = self
         present(cropViewController, animated: true, completion: nil)
    }
    
    
    
    func cropViewController(_ cropViewController: CropViewController, didCropToImage image: UIImage, withRect cropRect: CGRect, angle: Int) {
            // 'image' is the newly cropped version of the original image
            self.selectInspectonImg = image
            dismiss(animated: true, completion: nil)
    }
    
    
    func cropViewController(_ cropViewController: CropViewController, didFinishCancelled cancelled: Bool) {
           print("ACTION CANCELLED")
//         selectInspectonImg = "No Image"
           imgUrlLbl.text = "No Image"
           dismiss(animated: true, completion: nil)
    }
    

    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
           picker.dismiss(animated: true, completion: nil)
    }
    
    
    
    func uploadScanWithImage() {
            
        self.loaderView.isHidden = false
        let param:[String:Any] = [
            "serial_no" : code,
            "user_id"   : UserDefaults.standard.object(forKey: "kUserId") ?? "",
            "latitude"  : self.latitutude,
            "longitude" : self.longitude,
            "weightofStiffner": "",
            "Weightoffin": "",
            "Weightofpipe": "",
            "weight_in": enterweightText.text ?? "",
            "dft_inside_21": (dftInsideText.text ?? "").trimmingCharacters(in: .whitespaces),
            "dft_outside_21": (dftOutsideText.text ?? "").trimmingCharacters(in: .whitespaces),
//            "weight_out": enterweightText.text ?? "",
            "stage_priority"   : UserDefaults.standard.object(forKey: "kUserStage") as? String ?? "",
            "batch_plant": plant_type
        ]

        let apiurl = (UrlPaths.uploadBarcode).urlString

        print("Param",param)
        Alamofire.upload(multipartFormData: { multipartFormData in
                // import image to request
                    if let imgData = self.selectInspectonImg.jpegData(compressionQuality: 0.4) {
                        multipartFormData.append(imgData, withName: "plum_test_image", fileName: "\(Date().timeIntervalSince1970).jpeg", mimeType: "image/jpeg")
                    }

                for (key, value) in param {
                    multipartFormData.append((value as AnyObject).data(using: String.Encoding.utf8.rawValue)!, withName: key)
                }
            }, to:apiurl)
            {
                (result) in

                switch result {
                case .success(let upload,_,_ ):
                    upload.uploadProgress(closure: { (progress) in
                        //Print progress
                        print(progress)
                    })
                    //To check and verify server error
                    /*upload.responseString(completionHandler: { (response) in
                     print(response)
                     print (response.result)
                     })*/
                    upload.responseJSON
                        { response in
                            DispatchQueue.main.async {
                                self.loaderView.isHidden = true
                            }
                            switch response.result {
                            case .success:
                                do {
                                    let dataResponse = try JSONSerialization.jsonObject(with: response.data!, options: []) as? [String : Any]
                                    print(dataResponse)
                                    if let apiError = dataResponse?["error"] as? Bool,
                                        !apiError {
                                        if let data = dataResponse?["message"] as? String  {
                                            self.showSuccessMsg(msg: data)
                                        } else {
                                            self.showSuccessMsg(msg: dataResponse?["message"] as? String ?? "")
                                        }
                                    } else {
                                        self.showSuccessMsg(msg: dataResponse?["message"] as? String ?? "")
                                    }
                                } catch {
                                    print("errorMsg")
                                }
                                break
                            case .failure(_):
//                                print(error)
                                showAlertView(view: self, title: "Server Alert", msg: "Something went wrong, Please try again")
                            }
                    }
                case .failure(_):
                    print(result)
                    DispatchQueue.main.async {
                        self.loaderView.isHidden = true
                    }
                }
            }
    }
    
    
    func showSuccessMsg(msg : String) {
         let alert = UIAlertController(title: "SOP Alert", message: msg, preferredStyle: .alert)
         let ok = UIAlertAction(title: "OK", style: .default, handler:  { _ in
            self.navigationController?.popViewController(animated: true)
             self.delegate?.callapi()
          })
         alert.addAction(ok)
         self.present(alert, animated: true)
    }
    
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        navigationController?.setNavigationBarHidden(false, animated: animated)
    }
    
}
