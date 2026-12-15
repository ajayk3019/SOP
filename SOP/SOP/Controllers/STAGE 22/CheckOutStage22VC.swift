//
//  CheckOutStage22VC.swift
//  SOP
//
//  Created by Ajay kumar on 05/01/23.
//  Copyright © 2023 StarTrack. All rights reserved.
//

import UIKit
import Alamofire
import CropViewController

protocol ApicallOnbackDelegate: AnyObject {
    func submit()
}


class CheckOutStage22VC: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate, CropViewControllerDelegate {
    
    
    var picker = UIImagePickerController()
    @IBOutlet weak var tableview : UITableView!
    @IBOutlet var loaderView: UIView!
    
    var invoicePhotoImg = UIImage()
    var ewaybillphotoImg = UIImage()
    var biltiImg = UIImage()
    var pltcfrontImg1 = UIImage()
    var pltcBackImg2 = UIImage()
    var jobCardImg1 = UIImage()
    var jobCardImg2 = UIImage()
    var code = String()
    var getlatitutude = String()
    var getlongitude = String()
    
    var lastselectedIndex = Int()
    var delegate: ApicallOnbackDelegate?
    
    let titlesList = ["Invoice","Eway Bill", "Bilti", "Pltc front 1", "Pltc front 2", "Job card 1", "Job card 2"]
    var imagepathlist = ["No Image","No Image","No Image","No Image", "No Image", "No Image", "No Image"]


    override func viewDidLoad() {
        super.viewDidLoad()
        loaderView.isHidden = true
        tableview.delegate = self
        tableview.dataSource = self
        tableview.reloadData()
    }

    
    
    //MARK: BACK ACTION
    @IBAction func submitAction(_ sender: UIButton) {
        
        if self.invoicePhotoImg.size.width == 0 {
            showAlertView(view: self, title: "SOP", msg: "Please select invoice image")
            return
        } else if self.pltcfrontImg1.size.width == 0 {
            showAlertView(view: self, title: "SOP", msg: "Please select Pltc front image")
            return
        } else if self.jobCardImg1.size.width == 0 {
            showAlertView(view: self, title: "SOP", msg: "Please select job card 1")
            return
        } else {
            update_Checkout_APi()
        }
    }
    
    
    
    //MARK: BACK ACTION
    @IBAction func backAction(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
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
                           self?.imagepathlist[self?.lastselectedIndex ?? 0] = "\(url.lastPathComponent)"
                       } else {
                           self?.imagepathlist[self?.lastselectedIndex ?? 0] = "\(Date().timeIntervalSince1970).png"
                       }
                       self?.tableview.reloadData()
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
        switch self.lastselectedIndex {
        case 0:
            invoicePhotoImg = image
        case 1:
            ewaybillphotoImg = image
        case 2:
            biltiImg = image
        case 3:
            pltcfrontImg1 = image
        case 4:
            pltcBackImg2 = image
        case 5:
            jobCardImg1 = image
        case 6:
            jobCardImg2 = image
        default:
            break
        }
        dismiss(animated: true, completion: nil)
    }
    
    
    func cropViewController(_ cropViewController: CropViewController, didFinishCancelled cancelled: Bool) {
           print("ACTION CANCELLED")
           self.imagepathlist[self.lastselectedIndex] = "No Image"
           self.tableview.reloadData()
           dismiss(animated: true, completion: nil)
    }
    

    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
           picker.dismiss(animated: true, completion: nil)
    }
    
    
    func update_Checkout_APi() {
        
        self.loaderView.isHidden = false
        let parameters = [
            "serial_number" : "\(code)",
            "user_id"   : UserDefaults.standard.object(forKey: "kUserId") ?? "",
            "latitude"  : self.getlatitutude,
            "longitude" : self.getlongitude,
            "invoice_generate": 0
        ]
      
        let apiurl = (UrlPaths.sendInvoiceGeneratorAPI).urlString

        print("Param",parameters)
        Alamofire.upload(multipartFormData: { multipartFormData in
                // import image to request
            
                if let imgData = self.invoicePhotoImg.jpegData(compressionQuality: 0.3) {
                    multipartFormData.append(imgData, withName: "invoice_photo", fileName: "invoice_photo\(Date().timeIntervalSince1970).jpeg", mimeType: "image/jpeg")
                }
                if let imgData = self.ewaybillphotoImg.jpegData(compressionQuality: 0.3) {
                    multipartFormData.append(imgData, withName: "eway_bill_photo", fileName: "invoice_photo\(Date().timeIntervalSince1970).jpeg", mimeType: "image/jpeg")
                }
            
                if let imgData = self.biltiImg.jpegData(compressionQuality: 0.3) {
                    multipartFormData.append(imgData, withName: "bilti", fileName: "invoice_photo\(Date().timeIntervalSince1970).jpeg", mimeType: "image/jpeg")
                }
                if let imgData = self.pltcfrontImg1.jpegData(compressionQuality: 0.3) {
                    multipartFormData.append(imgData, withName: "pltc_front_1", fileName: "invoice_photo\(Date().timeIntervalSince1970).jpeg", mimeType: "image/jpeg")
                }
                
                if let imgData = self.pltcBackImg2.jpegData(compressionQuality: 0.3) {
                    multipartFormData.append(imgData, withName: "pltc_front_2", fileName: "invoice_photo\(Date().timeIntervalSince1970).jpeg", mimeType: "image/jpeg")
                }
                
                if let imgData = self.jobCardImg1.jpegData(compressionQuality: 0.3) {
                    multipartFormData.append(imgData, withName: "job_card_1", fileName: "invoice_photo\(Date().timeIntervalSince1970).jpeg", mimeType: "image/jpeg")
                }
                if let imgData = self.jobCardImg2.jpegData(compressionQuality: 0.3) {
                    multipartFormData.append(imgData, withName: "job_card_2", fileName: "invoice_photo\(Date().timeIntervalSince1970).jpeg", mimeType: "image/jpeg")
                }

//                for (key, value) in parameters {
//                    multipartFormData.append((value as AnyObject).data(using: String.Encoding.utf8.rawValue)!, withName: key)
//                }
            for (key, value) in parameters {
                       multipartFormData.append("\(value)".data(using: String.Encoding.utf8)!, withName: key as String)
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
                }
            }
    }
    
    
    func showSuccessMsg(msg : String) {
         let alert = UIAlertController(title: "SOP Alert", message: msg, preferredStyle: .alert)
         let ok = UIAlertAction(title: "OK", style: .default, handler: { action in
             self.navigationController?.popViewController(animated: true)
             self.delegate?.submit()
         })
         alert.addAction(ok)
         DispatchQueue.main.async(execute: {
            self.present(alert, animated: true)
        })
    }

}



extension CheckOutStage22VC : UITableViewDelegate, UITableViewDataSource {
    
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return titlesList.count
    }
    
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
         let cell = tableview.dequeueReusableCell(withIdentifier: "SelectImageTableCell", for: indexPath) as! SelectImageTableCell
         cell.titleLbl.text = titlesList[indexPath.row]
         cell.imagePathLbl.text = imagepathlist[indexPath.row]
         return cell
    }
    
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
            lastselectedIndex = indexPath.row
           openAlertforCamera()
    }


}
