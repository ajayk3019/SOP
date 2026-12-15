//
//  Stage19UploadVC.swift
//  SOP
//
//  Created by Ajay Kumar on 08/12/23.
//  Copyright © 2023 StarTrack. All rights reserved.
//

import UIKit
import CropViewController
import Alamofire


class Stage19UploadVC: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate, CropViewControllerDelegate  {

    
    @IBOutlet weak var imgpeelLbl: UILabel!
    @IBOutlet weak var shadeMtchlLbl: UILabel!
    @IBOutlet var loaderView: UIView!
    var selectpeelImg = UIImage()
    var selectshadeImg = UIImage()
    var code = String()
    var latitutude = String()
    var longitude = String()
    
    var selectImgtype = Int()
    
    @IBOutlet weak var firstReadingText: UITextField!
    @IBOutlet weak var secondReadingText: UITextField!
    @IBOutlet weak var thirdReadingText: UITextField!
    @IBOutlet weak var fourthReadingText: UITextField!
    
    weak var delegate : ApICallOnHomePage?
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        loaderView.isHidden = true
        // Do any additional setup after loading the view.
    }
    
   
    @IBAction func selectPeeImageAction(_ sender: UIButton) {
        selectImgtype = 1
        self.openAlertforCamera()
    }
    
    @IBAction func selectShadeImageAction(_ sender: UIButton) {
        selectImgtype = 2
        self.openAlertforCamera()
    }
    
    
    @IBAction func backImage(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    
    @IBAction func uploadReportAction(_ sender: UIButton) {
        if firstReadingText.text == "" {
            showAlertView(view: self, title: "SOP", msg: "Please enter first reading")
        } else if secondReadingText.text == "" {
            showAlertView(view: self, title: "SOP", msg: "Please enter second reading")
        }
        else if thirdReadingText.text == "" {
            showAlertView(view: self, title: "SOP", msg: "Please enter third reading")
        } else if fourthReadingText.text == "" {
            showAlertView(view: self, title: "SOP", msg: "Please enter fourth reading")
        } else if imgpeelLbl.text == "No Image" {
            showAlertView(view: self, title: "SOP", msg: "Please select peel test image")
        } else if shadeMtchlLbl.text == "No Image" {
            showAlertView(view: self, title: "SOP", msg: "Please select shade match image")
        }
        else {
            uploadScanWithImage()
        }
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
                           if self?.selectImgtype == 1 {
                               self?.imgpeelLbl.text =  "\(url.lastPathComponent)"
                           } else {
                               self?.shadeMtchlLbl.text =  "\(url.lastPathComponent)"
                           }
                       } else {
                           if self?.selectImgtype == 1 {
                               self?.imgpeelLbl.text =  "\(Date().timeIntervalSince1970).png"
                           } else {
                               self?.shadeMtchlLbl.text =  "\(Date().timeIntervalSince1970).png"
                           }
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
        if selectImgtype == 1 {
            self.selectpeelImg = image
        } else {
            self.selectshadeImg = image
        }
        
        dismiss(animated: true, completion: nil)
    }
    
    
    func cropViewController(_ cropViewController: CropViewController, didFinishCancelled cancelled: Bool) {
        print("ACTION CANCELLED")
        
        if selectImgtype == 1 {
            self.imgpeelLbl.text = "No Image"
        } else {
            self.shadeMtchlLbl.text = "No Image"
        }
        dismiss(animated: true, completion: nil)
    }
    

    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
           picker.dismiss(animated: true, completion: nil)
    }
    
    
    
    func uploadScanWithImage() {
            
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
            "first_reading" : firstReadingText.text ?? "",
            "second_reading" : secondReadingText.text ?? "",
            "third_reading" : thirdReadingText.text ?? "",
            "fourth_reading" : fourthReadingText.text ?? "",
            "stage_priority"   : UserDefaults.standard.object(forKey: "kUserStage") as? String ?? "",
            "batch_plant": plant_type
        ]

        let apiurl = (UrlPaths.uploadBarcode).urlString
        print("Param",param)
        Alamofire.upload(multipartFormData: { multipartFormData in
                // import image to request
                    if let imgData = self.selectpeelImg.jpegData(compressionQuality: 0.4) {
                        multipartFormData.append(imgData, withName: "peel_of_test_image", fileName: "\(Date().timeIntervalSince1970).jpeg", mimeType: "image/jpeg")
                    }
            
                    if let imgData = self.selectshadeImg.jpegData(compressionQuality: 0.4) {
                        multipartFormData.append(imgData, withName: "shade_match_image", fileName: "\(Date().timeIntervalSince1970).jpeg", mimeType: "image/jpeg")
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
