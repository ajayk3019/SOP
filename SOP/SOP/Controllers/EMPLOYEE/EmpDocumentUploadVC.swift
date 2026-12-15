//
//  EmpDocumentUploadVC.swift
//  SOP
//
//  Created by Ajay Kumar on 02/11/23.
//  Copyright © 2023 StarTrack. All rights reserved.
//

import UIKit
import CropViewController
import Alamofire
import SDWebImage


class EmpDocumentUploadVC: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate, CropViewControllerDelegate {
    
    
    @IBOutlet weak var collectionview2: UICollectionView!
    var picker = UIImagePickerController();

    @IBOutlet weak var collectionview: UICollectionView!
    var selectedImg = [UIImage]()
    var previousImages = [String]()
    
    var emp_id = String()
    var selectDropDownValue = ""
    
    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet var loaderView: UIView!
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        titleLbl.text = selectDropDownValue
        print(emp_id)
    }
    
    
    @IBAction func selectPhoto(_ sender: Any) {
          self.openAlertforCamera()
    }
    
    
    @IBAction func UplaodPhotosAction(_ sender: Any) {
        if selectedImg.count == 0 {
            showAlertView(view: self, title: "Alert", msg: "Please select atlease one photo")
            return
        }
        self.uploadPhotofSelected()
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
    
    
    
    //MARK: BACK ACTION
    @IBAction func backAction(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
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
            selectedImg.append(image)
            collectionview.reloadData()
            dismiss(animated: true, completion: nil)
    }
    
    
    func cropViewController(_ cropViewController: CropViewController, didFinishCancelled cancelled: Bool) {
           print("ACTION CANCELLED")
           dismiss(animated: true, completion: nil)
    }
    

    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
           picker.dismiss(animated: true, completion: nil)
    }
    
}


extension EmpDocumentUploadVC  {
    
    func uploadPhotofSelected() {
        
        self.loaderView.isHidden = false
        var parameters = [String: Any]()
        parameters["empId"] = emp_id
        var apiurl = String()
        
        if self.selectDropDownValue == "Joining Latter" {
            for (i, img) in previousImages.enumerated() {
                parameters["joining_letter_post[\(i)]"] = img
            }
            apiurl = (UrlPaths.saveEmployeeJoiningData).urlString
            
        } else if self.selectDropDownValue == "ESIC Pehchan card" {
            for (i, img) in previousImages.enumerated() {
                parameters["esic_card_post[\(i)]"] = img
            }
            
            apiurl = (UrlPaths.saveEmployeeESICard).urlString
        }
    
        else if self.selectDropDownValue == "Govt ID card" {
            for (i, img) in previousImages.enumerated() {
                parameters["govt_id_post[\(i)]"] = img
            }
            
            apiurl = (UrlPaths.saveGovIDData).urlString
        }
        
        else if self.selectDropDownValue == "Numbered Side Photo of RFID Card" {
            for (i, img) in previousImages.enumerated() {
                parameters["rfid_card_post[\(i)]"] = img
            }
            apiurl = (UrlPaths.saveRfidData).urlString
        }

        else if self.selectDropDownValue == "Rent agreement" {
            for (i, img) in previousImages.enumerated() {
                parameters["rent_agreement_post[\(i)]"] = img
            }
            apiurl = (UrlPaths.saveRentAggrementData).urlString
        }
    
        else if self.selectDropDownValue == "Salary Slip" {
            for (i, img) in previousImages.enumerated() {
                parameters["salary_slip_post[\(i)]"] = img
            }
            apiurl = (UrlPaths.saveSalarySlipData).urlString
        }
        
        else if self.selectDropDownValue == "Security Slip" {
            for (i, img) in previousImages.enumerated() {
                parameters["security_slip_post[\(i)]"] = img
            }
            
            apiurl = (UrlPaths.saveSecuritySlipData).urlString
        }
        
        else if self.selectDropDownValue == "Training Record" {
            for (i, img) in previousImages.enumerated() {
                parameters["training_record_post[\(i)]"] = img
            }
            apiurl = (UrlPaths.saveTraingingRecord).urlString
        }
        
        else if self.selectDropDownValue == "Pancard" {
            for (i, img) in previousImages.enumerated() {
                parameters["pan_card_post[\(i)]"] = img
            }
            apiurl = (UrlPaths.savepancardData).urlString
        }
        
        else if self.selectDropDownValue == "Education Certificate" {
            for (i, img) in previousImages.enumerated() {
                parameters["education_certificate_post[\(i)]"] = img
            }
            apiurl = (UrlPaths.saveEducationData).urlString
        }
        
        else if self.selectDropDownValue == "Bank Proof" {
            for (i, img) in previousImages.enumerated() {
                parameters["bank_proof_post[\(i)]"] = img
            }
            apiurl = (UrlPaths.saveBankProof).urlString
        }
    
        print("Param",parameters)
        Alamofire.upload(multipartFormData: { multipartFormData in
            
                if self.selectDropDownValue == "Joining Latter" {
                    for (i, imagedic) in self.selectedImg.enumerated() {
                        if let imgData = imagedic.jpegData(compressionQuality: 0.4) {
                            multipartFormData.append(imgData, withName: "joining_letter[\(i)]", fileName: "\(Date().timeIntervalSince1970).jpeg", mimeType: "image/jpeg")
                        }
                    }
                } else if self.selectDropDownValue == "ESIC Pehchan card" {
                    for (i, imagedic) in self.selectedImg.enumerated() {
                        if let imgData = imagedic.jpegData(compressionQuality: 0.4) {
                            multipartFormData.append(imgData, withName: "esic_card[\(i)]", fileName: "\(Date().timeIntervalSince1970).jpeg", mimeType: "image/jpeg")
                        }
                    }
                }
            
                else if self.selectDropDownValue == "Govt ID card" {
                    for (i, imagedic) in self.selectedImg.enumerated() {
                        if let imgData = imagedic.jpegData(compressionQuality: 0.4) {
                            multipartFormData.append(imgData, withName: "govt_id[\(i)]", fileName: "\(Date().timeIntervalSince1970).jpeg", mimeType: "image/jpeg")
                        }
                    }
                }
                
                else if self.selectDropDownValue == "Numbered Side Photo of RFID Card" {
                    for (i, imagedic) in self.selectedImg.enumerated() {
                        if let imgData = imagedic.jpegData(compressionQuality: 0.4) {
                            multipartFormData.append(imgData, withName: "rfid_card[\(i)]", fileName: "\(Date().timeIntervalSince1970).jpeg", mimeType: "image/jpeg")
                        }
                    }
                }
    
                else if self.selectDropDownValue == "Rent agreement" {
                    for (i, imagedic) in self.selectedImg.enumerated() {
                        if let imgData = imagedic.jpegData(compressionQuality: 0.4) {
                            multipartFormData.append(imgData, withName: "rent_agreement[\(i)]", fileName: "\(Date().timeIntervalSince1970).jpeg", mimeType: "image/jpeg")
                        }
                    }
                }
            
                else if self.selectDropDownValue == "Salary Slip" {
                    for (i, imagedic) in self.selectedImg.enumerated() {
                        if let imgData = imagedic.jpegData(compressionQuality: 0.4) {
                            multipartFormData.append(imgData, withName: "salary_slip[\(i)]", fileName: "\(Date().timeIntervalSince1970).jpeg", mimeType: "image/jpeg")
                        }
                    }
                }
                
                else if self.selectDropDownValue == "Security Slip" {
                    for (i, imagedic) in self.selectedImg.enumerated() {
                        if let imgData = imagedic.jpegData(compressionQuality: 0.4) {
                            multipartFormData.append(imgData, withName: "security_slip[\(i)]", fileName: "\(Date().timeIntervalSince1970).jpeg", mimeType: "image/jpeg")
                        }
                    }
                }
                
                else if self.selectDropDownValue == "Training Record" {
                    for (i, imagedic) in self.selectedImg.enumerated() {
                        if let imgData = imagedic.jpegData(compressionQuality: 0.4) {
                            multipartFormData.append(imgData, withName: "training_record[\(i)]", fileName: "\(Date().timeIntervalSince1970).jpeg", mimeType: "image/jpeg")
                        }
                    }
                }
                
                else if self.selectDropDownValue == "Pancard" {
                    for (i, imagedic) in self.selectedImg.enumerated() {
                        if let imgData = imagedic.jpegData(compressionQuality: 0.4) {
                            multipartFormData.append(imgData, withName: "pan_card[\(i)]", fileName: "\(Date().timeIntervalSince1970).jpeg", mimeType: "image/jpeg")
                        }
                    }
                }
                
                else if self.selectDropDownValue == "Education Certificate" {
                    for (i, imagedic) in self.selectedImg.enumerated() {
                        if let imgData = imagedic.jpegData(compressionQuality: 0.4) {
                            multipartFormData.append(imgData, withName: "education_certificate[\(i)]", fileName: "\(Date().timeIntervalSince1970).jpeg", mimeType: "image/jpeg")
                        }
                    }
                }
                
                else if self.selectDropDownValue == "Bank Proof" {
                    for (i, imagedic) in self.selectedImg.enumerated() {
                        if let imgData = imagedic.jpegData(compressionQuality: 0.4) {
                            multipartFormData.append(imgData, withName: "bank_proof[\(i)]", fileName: "\(Date().timeIntervalSince1970).jpeg", mimeType: "image/jpeg")
                        }
                    }
                }
    
                for (key, value) in parameters {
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
                                    }
                                } catch {
                                    print("errorMsg")
                                }
                                break
                            case .failure(let error):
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
         let ok = UIAlertAction(title: "OK", style: .default, handler: { action in
             self.navigationController?.popViewController(animated: true)
         })
         alert.addAction(ok)
         DispatchQueue.main.async(execute: {
            self.present(alert, animated: true)
        })
    }
}





extension EmpDocumentUploadVC : UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if collectionView == collectionview2 {
            return previousImages.count
        } else {
            return selectedImg.count
        }
    }
    
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionview.dequeueReusableCell(withReuseIdentifier: "ImageCollectionCell", for: indexPath) as! ImageCollectionCell
        
        if collectionView == collectionview {
            cell.img.image = selectedImg[indexPath.row]
        } else {
            cell.img.sd_setImage(with: URL(string: previousImages[indexPath.row]), placeholderImage: UIImage(named: "AppIcon"))
           // cell.img.image = previousImages[indexPath.row]
        }
        
        return cell
    }

    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
           return UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
       }

       func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
           let size = collectionView.frame.size
           return CGSize(width: collectionview.frame.size.width/3, height: size.height)
       }

       func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
           return 0.0
       }

       func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
           return 0.0
       }
    
    
    //selectedImg
    
}



