//
//  UpdateStockDetailsVC.swift
//  SOP
//
//  Created by Ajay kumar on 09/09/22.
//  Copyright © 2022 StarTrack. All rights reserved.
//

import UIKit
import Alamofire
import CropViewController
import DropDown

protocol SuccessFullyAddedDelegate : AnyObject {
    func send_confirmation()
}


class UpdateStockDetailsVC: UIViewController, UIImagePickerControllerDelegate, UINavigationControllerDelegate, CropViewControllerDelegate, PrimerDetailsDelegate  {
   
    
    
    var selectRowmaterial = ""
    var selectvender = ""
    var identidyArr = [String]()
    var selectImgname = [String]()
    var allRawMaterialList = [[String: Any]]()
    var rawMaterialList = [String]()
    
    @IBOutlet var loaderView: UIView!

    
    var picker = UIImagePickerController();
    
    @IBOutlet weak var tableview : UITableView!
   // @IBOutlet weak var selectRawMaterialText : UITextField!
    
    @IBOutlet weak var nextBtn: UIButton!
    var kantaSlip = UIImage()
    var invoiceImg = UIImage()
    var tcimg = UIImage()
    var packinglistImg = UIImage()
    var coil_Challan_to_Jennex = UIImage()
    var challan_from_Jennex = UIImage()
    var coil_slipImg = UIImage()
    var lastselectedIndex = Int()
    var fittingType = String()
    var getCurrentCoilNo = Int()
    var delegate : SuccessFullyAddedDelegate?
    var isload = false
    let selectDropDown = DropDown()
    var selectRawMaterialID = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        print("Fitting" , fittingType)
    }

    
    
    override func viewDidAppear(_ animated: Bool) {
        if !isload {
            isload = true
            setConditionOndataBasis()
            tableview.delegate = self
            tableview.dataSource = self
            tableview.reloadData()
            nextBtn.layer.cornerRadius = 8
            nextBtn.clipsToBounds = true
            print("Select row material", selectRowmaterial)
            print("Select Vender", selectvender)
            
            if selectRowmaterial == "Coil" {
                self.getLastCoiltAPI()
            }
            //self.getRawMaterialDropDownLsitAPI()
        }
    }
    
    
    
    func setConditionOndataBasis() {
        if selectRowmaterial == "Fittings" && (fittingType == "Hex Bar 30mm" || fittingType == "Weldable Sockets round bar 36mm")  {
            identidyArr = ["Weight","Invoice No.", "Kanta slip", "Invoice"]
            selectImgname = ["","", "No Image", "No Image"]
        } else if selectRowmaterial == "Fittings" && (fittingType == "End Plate" ) {
            identidyArr = ["Weight","Invoice No.","TC" ,"Kanta slip", "Invoice"]
            selectImgname = ["","", "No Image", "No Image", "No Image"]
        }  else if selectRowmaterial == "Fittings" && (fittingType == "HR Plate" ) {
            identidyArr = ["Weight","Invoice No.", "Thickness", "TC" ,"Kanta slip", "Invoice"]
            selectImgname = ["", "", "","No Image", "No Image", "No Image"]
        } else if selectRowmaterial == "Paint" {//
             identidyArr = ["Batch No.", "Total Ltr", "Shade", "Invoice No.", "TC", "Invoice"]
             selectImgname = ["","","", "","No Image", "No Image"]
        } else if selectRowmaterial == "Pipe" {//
             identidyArr = ["Weight", "Invoice No.", "Pipe Wall Thickness", "TC", "Invoice", "Kanta slip"]
             selectImgname = ["","","","No Image", "No Image", "No Image"]
        }else if selectRowmaterial == "Stiffner" {//
            identidyArr = ["Weight", "Invoice No.", "Diameter", "Invoice", "Kanta slip"]
            selectImgname = ["","","", "No Image", "No Image"]
       }
        else if selectRowmaterial == "Primer" { //
            identidyArr = ["Batch No.", "Total Ltr", "Stage", "Invoice No.", "TC", "Invoice"]
            selectImgname = ["","","", "", "No Image", "No Image"]
        } else if selectRowmaterial == "Coil" {
            if selectvender.contains("Jenex") || selectvender.contains("Jennex") {
                identidyArr = ["Coil Weight","Coil Thickness","Invoice No.","Coil Challan To Jennex", "Challan From Jennex", "Coil Slip", "Coil TC", "Coil Invoice"]
                selectImgname = ["","","","No Image","No Image","No Image", "No Image", "No Image"]
            } else {
                identidyArr =  ["Coil Weight","Coil Thickness","Invoice No.","Packing List", "Coil TC", "Coil Invoice"]
                selectImgname = ["","", "","No Image","No Image","No Image"]
            }
        }
    }
    
    
    
//    func showSelectDropDown() {
//        selectDropDown.anchorView = selectRawMaterialText
//        selectDropDown.dataSource = rawMaterialList
//        selectDropDown.selectionAction = { [unowned self] (index: Int, item: String) in
//              print("Selected item: \(item) at index: \(index)")
//              selectRawMaterialText.text = item
//              self.selectRawMaterialID = "\(self.allRawMaterialList[index]["id"] as? Int ?? 0)"
//              print("SELECT RAW ID =", self.allRawMaterialList[index]["id"] as? Int ?? 0)
//        }
//        selectDropDown.width = 250
//    }
    
    
    @IBAction func openRawDropDown(_ sender : UIButton) {
           selectDropDown.show()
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
                           self?.selectImgname[self?.lastselectedIndex ?? 0] = "\(url.lastPathComponent)"
                       } else {
                           self?.selectImgname[self?.lastselectedIndex ?? 0] = "\(Date().timeIntervalSince1970).png"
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
            if self.identidyArr[self.lastselectedIndex] == "TC" || self.identidyArr[self.lastselectedIndex ] == "Coil TC" {
                self.tcimg = image
            } else if self.identidyArr[self.lastselectedIndex] == "Kanta slip" {
                self.kantaSlip = image
            } else if self.identidyArr[self.lastselectedIndex] == "Invoice" {
                self.invoiceImg = image
            } else if self.identidyArr[self.lastselectedIndex] == "Coil Challan To Jennex" {
                self.coil_Challan_to_Jennex = image
            } else if self.identidyArr[self.lastselectedIndex] == "Challan From Jennex" {
                self.challan_from_Jennex = image
            } else if self.identidyArr[self.lastselectedIndex] == "Coil Slip" {
                self.coil_slipImg = image
            } else if self.identidyArr[self.lastselectedIndex] == "Coil Invoice" {
                self.invoiceImg = image
            }  else if self.identidyArr[self.lastselectedIndex] == "Packing List" {
                self.packinglistImg = image
            }
            dismiss(animated: true, completion: nil)
    }
    
    
    func cropViewController(_ cropViewController: CropViewController, didFinishCancelled cancelled: Bool) {
           print("ACTION CANCELLED")
           self.selectImgname[self.lastselectedIndex] = "No Image"
           self.tableview.reloadData()
           dismiss(animated: true, completion: nil)
    }
    

    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
           picker.dismiss(animated: true, completion: nil)
    }
    
    
    //MARK: BACK ACTION
    @IBAction func backAction(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    
    
    
    
    //MARK: BACK ACTION
    @IBAction func updateStockAPI(_ sender: UIButton) {
        if selectRowmaterial == "Primer" || selectRowmaterial == "Paint" {
            if selectImgname[0] == "" {
                showAlertView(view: self, title: "SOP", msg: "Please enter Batch no.")
                return
             } else if selectImgname[1] == "" {
                showAlertView(view: self, title: "SOP", msg: "Please enter total ltr")
                return
             } else if selectImgname[2] == "" &&  selectRowmaterial == "Primer" {
                showAlertView(view: self, title: "SOP", msg: "Please select stage")
                return
             } else if selectImgname[2] == "" &&  selectRowmaterial == "Paint" {
               showAlertView(view: self, title: "SOP", msg: "Please select shade")
               return
            }else if selectImgname[3] == "" {
                showAlertView(view: self, title: "SOP", msg: "Please enter invoice number")
                return
              } else if self.tcimg.size.width == 0 {
                showAlertView(view: self, title: "SOP", msg: "Please select TC image")
                return
              } else if  self.invoiceImg.size.width == 0  {
                showAlertView(view: self, title: "SOP", msg: "Please select Invoice image")
                return
           }
      } else if selectRowmaterial == "Pipe" {
          
          if selectImgname[0] == "" {
              showAlertView(view: self, title: "SOP", msg: "Please enter Weight")
              return
           } else if selectImgname[1] == "" {
              showAlertView(view: self, title: "SOP", msg: "Please enter invoice number")
              return
           } else if selectImgname[2] == "" {
              showAlertView(view: self, title: "SOP", msg: "Please select pipe wall thickness")
              return
           } else if self.tcimg.size.width == 0 {
              showAlertView(view: self, title: "SOP", msg: "Please select TC image")
              return
          } else if self.invoiceImg.size.width == 0 {
              showAlertView(view: self, title: "SOP", msg: "Please select Invoice image")
              return
          } else if self.kantaSlip.size.width == 0 {
              showAlertView(view: self, title: "SOP", msg: "Please select image for Kanta Slip")
              return
          }
      } else if selectRowmaterial == "Stiffner" {
          if selectImgname[0] == "" {
              showAlertView(view: self, title: "SOP", msg: "Please enter Weight")
              return
           } else if selectImgname[1] == "" {
              showAlertView(view: self, title: "SOP", msg: "Please enter invoice number")
              return
           } else if selectImgname[2] == "" {
              showAlertView(view: self, title: "SOP", msg: "Please select diameter")
              return
           }else if self.invoiceImg.size.width == 0 {
               showAlertView(view: self, title: "SOP", msg: "Please select Invoice image")
               return
           } else if self.kantaSlip.size.width == 0 {
               showAlertView(view: self, title: "SOP", msg: "Please select image for Kanta Slip")
               return
           }
      } else if selectRowmaterial == "Fittings" {
          if selectImgname[0] == "" {
              showAlertView(view: self, title: "SOP", msg: "Please enter Weight")
              return
          } else if selectImgname[1] == "" {
              showAlertView(view: self, title: "SOP", msg: "Please enter invoice number")
              return
          }
          if self.fittingType == "HR Plate" {
               if selectImgname[2] == "" {
                  showAlertView(view: self, title: "SOP", msg: "Please select thickness")
                  return
              } else if self.invoiceImg.size.width == 0 {
                  showAlertView(view: self, title: "SOP", msg: "Please select Invoice image")
                  return
              } else if self.kantaSlip.size.width == 0 {
                  showAlertView(view: self, title: "SOP", msg: "Please select image for Kanta Slip")
                  return
              }
              else if self.tcimg.size.width == 0 {
                  showAlertView(view: self, title: "SOP", msg: "Please select TC image")
                  return
              }
          }
          else if self.fittingType == "End Plate" {
               if self.tcimg.size.width == 0 {
                  showAlertView(view: self, title: "SOP", msg: "Please select TC image")
                  return
              }else if self.kantaSlip.size.width == 0 {
                  showAlertView(view: self, title: "SOP", msg: "Please select image for Kanta Slip")
                  return
              }
              else if self.invoiceImg.size.width == 0 {
                  showAlertView(view: self, title: "SOP", msg: "Please select Invoice image")
                  return
              }
              
          } else if self.fittingType == "Weldable Sockets round bar 36mm" {
             if self.kantaSlip.size.width == 0 {
                 showAlertView(view: self, title: "SOP", msg: "Please select image for Kanta Slip")
                 return
             } else if self.invoiceImg.size.width == 0 {
                 showAlertView(view: self, title: "SOP", msg: "Please select Invoice image")
                 return
             }
          } else if self.fittingType == "Hex Bar 30mm" {
             if self.kantaSlip.size.width == 0 {
                 showAlertView(view: self, title: "SOP", msg: "Please select image for Kanta Slip")
                 return
             } else if self.invoiceImg.size.width == 0 {
                 showAlertView(view: self, title: "SOP", msg: "Please select Invoice image")
                 return
             }
          }
      }
     else if selectRowmaterial ==  "Coil"  {
         
         if selectImgname[0] == "" {
             showAlertView(view: self, title: "SOP", msg: "Please enter Weight")
             return
         } else if selectImgname[1] == "" {
             showAlertView(view: self, title: "SOP", msg: "Please enter thickness")
             return
         } else if selectImgname[2] == "" {
             showAlertView(view: self, title: "SOP", msg: "Please enter Invoice No.")
             return
         } else if (selectvender.contains("Jenex") || selectvender.contains("Jennex")) && coil_Challan_to_Jennex.size.width == 0 {
             showAlertView(view: self, title: "SOP", msg: "Please select Coil Challan To Jennex image")
             return
         } else if (selectvender.contains("Jenex") || selectvender.contains("Jennex")) && challan_from_Jennex.size.width == 0 {
             showAlertView(view: self, title: "SOP", msg: "Please select Challan From Jennex image")
             return
         } else if (selectvender.contains("Jenex") || selectvender.contains("Jennex")) && coil_slipImg.size.width == 0 {
             showAlertView(view: self, title: "SOP", msg: "Please select Coil Slip image")
             return
         } else if (!selectvender.contains("Jenex") && !selectvender.contains("Jennex")) && packinglistImg.size.width == 0 {
            showAlertView(view: self, title: "SOP", msg: "Please select Packing List image")
            return
         }else if tcimg.size.width == 0 {
             showAlertView(view: self, title: "SOP", msg: "Please select Coil TC image")
             return
         } else if  invoiceImg.size.width == 0 {
             showAlertView(view: self, title: "SOP", msg: "Please select Coil Invoice image")
             return
         }
     }
        if self.selectRawMaterialID == "" {
               showAlertView(view: self, title: "SOP", msg: "Please select raw material")
               return
        }
        if selectRowmaterial == "Primer" {
            let vc = self.storyboard?.instantiateViewController(withIdentifier: "PrimerDetailsUpdateVC") as! PrimerDetailsUpdateVC
            vc.delegate = self
            self.navigationController?.pushViewController(vc, animated: true)
        } else {
            updateStockto_server_using_APi()
        }
        
    }

    
    
    func updateStockto_server_using_APi(tempdict : [String: Any] = [:]) {
        self.loaderView.isHidden = false
        var parameters = [String: Any]()
        parameters = tempdict
        parameters["type"] = selectRowmaterial
        parameters["vendor"] = selectvender
        parameters["raw_mateiral_id"] = self.selectRawMaterialID
        
        if selectRowmaterial == "Primer" {
            parameters["batch_no"] = selectImgname[0]
            parameters["total_ltr"] = selectImgname[1]
            parameters["stage"] = selectImgname[2]
            parameters["invoice_no"] = selectImgname[3]
        } else if selectRowmaterial == "Paint" {
            parameters["batch_no"] = selectImgname[0]
            parameters["total_ltr"] = selectImgname[1]
            parameters["shade"] = selectImgname[2]
            parameters["invoice_no"] = selectImgname[3]
        } else if selectRowmaterial == "Pipe" {
            parameters["weight"] = selectImgname[0]
            parameters["invoice_no"] = selectImgname[1]
            parameters["pipe_wall_thickness"] = selectImgname[2]
        } else if selectRowmaterial == "Fittings"  {
            parameters["fitting_type"] = fittingType
            if self.fittingType == "End Plate" || self.fittingType == "Hex Bar 30mm" || self.fittingType == "Weldable Sockets round bar 36mm"  {
                parameters["weight"] = selectImgname[0]
                parameters["invoice_no"] = selectImgname[1]
            } else if self.fittingType == "HR Plate" {
                parameters["weight"] = selectImgname[0]
                parameters["invoice_no"] = selectImgname[1]
                parameters["thickness"] = selectImgname[2]
            }
        } else if selectRowmaterial ==  "Stiffner" {
            parameters["weight"] = selectImgname[0]
            parameters["invoice_no"] = selectImgname[1]
            parameters["diameter"] = selectImgname[2]
        } else if selectRowmaterial ==  "Coil"  {
            parameters["weight"] = selectImgname[0]
            parameters["thickness"] = selectImgname[1]
            parameters["invoice_no"] = selectImgname[2]
            parameters["coil_no"] = "\(getCurrentCoilNo+1)"
        }
        
        let apiurl = (UrlPaths.uploadStockAPI).urlString

        print("Param",parameters)
        Alamofire.upload(multipartFormData: { multipartFormData in
                // import image to request
                if self.selectRowmaterial == "Primer" || self.selectRowmaterial == "Paint" {
                    if let imgData = self.tcimg.jpegData(compressionQuality: 0.4) {
                        multipartFormData.append(imgData, withName: "tc", fileName: "\(Date().timeIntervalSince1970).jpeg", mimeType: "image/jpeg")
                    }
                    if let imgData = self.invoiceImg.jpegData(compressionQuality: 0.4) {
                        multipartFormData.append(imgData, withName: "invoice", fileName: "\(Date().timeIntervalSince1970).jpeg", mimeType: "image/jpeg")
                    }
                } else if self.selectRowmaterial == "Pipe" || self.selectRowmaterial == "Stiffner" {
                        if let imgData = self.kantaSlip.jpegData(compressionQuality: 0.4) {
                            multipartFormData.append(imgData, withName: "kanta_slip", fileName: "\(Date().timeIntervalSince1970).jpeg", mimeType: "image/jpeg")
                        }
                        if let imgData = self.invoiceImg.jpegData(compressionQuality: 0.4) {
                            multipartFormData.append(imgData, withName: "invoice", fileName: "\(Date().timeIntervalSince1970).jpeg", mimeType: "image/jpeg")
                        }
                       if self.selectRowmaterial == "Pipe" {
                            if let imgData = self.tcimg.jpegData(compressionQuality: 0.4) {
                                multipartFormData.append(imgData, withName: "tc", fileName: "\(Date().timeIntervalSince1970).jpeg", mimeType: "image/jpeg")
                            }
                       }
                } else if self.selectRowmaterial == "Fittings" {

                    if let imgData = self.invoiceImg.jpegData(compressionQuality: 0.4) {
                        multipartFormData.append(imgData, withName: "invoice", fileName: "\(Date().timeIntervalSince1970).jpeg", mimeType: "image/jpeg")
                    }
                    
                    if let imgData = self.kantaSlip.jpegData(compressionQuality: 0.4) {
                        multipartFormData.append(imgData, withName: "kanta_slip", fileName: "\(Date().timeIntervalSince1970).jpeg", mimeType: "image/jpeg")
                    }

                    if self.fittingType == "End Plate" || self.fittingType == "HR Plate" {
                        if let imgData = self.tcimg.jpegData(compressionQuality: 0.4) {
                            multipartFormData.append(imgData, withName: "tc", fileName: "\(Date().timeIntervalSince1970).jpeg", mimeType: "image/jpeg")
                        }
                    }
                } else  if self.selectRowmaterial == "Coil" {
                    
                    if let imgData = self.tcimg.jpegData(compressionQuality: 0.4) {
                        multipartFormData.append(imgData, withName: "tc", fileName: "\(Date().timeIntervalSince1970).jpeg", mimeType: "image/jpeg")
                    }
                    
                    if let imgData = self.invoiceImg.jpegData(compressionQuality: 0.4) {
                        multipartFormData.append(imgData, withName: "invoice", fileName: "\(Date().timeIntervalSince1970).jpeg", mimeType: "image/jpeg")
                    }

                    if self.selectvender == "Jennex" {

                        if let imgData = self.coil_Challan_to_Jennex.jpegData(compressionQuality: 0.4) {
                            multipartFormData.append(imgData, withName: "challan_to", fileName: "\(Date().timeIntervalSince1970).jpeg", mimeType: "image/jpeg")
                        }
                        if let imgData = self.challan_from_Jennex.jpegData(compressionQuality: 0.4) {
                            multipartFormData.append(imgData, withName: "challan_from", fileName: "\(Date().timeIntervalSince1970).jpeg", mimeType: "image/jpeg")
                        }
                        if let imgData = self.coil_slipImg.jpegData(compressionQuality: 0.4) {
                            multipartFormData.append(imgData, withName: "slip", fileName: "\(Date().timeIntervalSince1970).jpeg", mimeType: "image/jpeg")
                        }

                    } else {
                        if let imgData = self.packinglistImg.jpegData(compressionQuality: 0.4) {
                            multipartFormData.append(imgData, withName: "packing_list", fileName: "\(Date().timeIntervalSince1970).jpeg", mimeType: "image/jpeg")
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
                                        
                                        if self.selectRowmaterial == "Primer" {
                                           // print(dataResponse?["bucket_no_array"] as? [String])
                                            self.showSuccessMsg(msg: "\(dataResponse?["message"] as? String ?? "")\n \(dataResponse?["bucket_no_array"] as? [String] ?? [])")
                                        } else {
                                            if let data = dataResponse?["message"] as? String  {
                                                self.showSuccessMsg(msg: data)
                                            } else {
                                                self.showSuccessMsg(msg: dataResponse?["message"] as? String ?? "")
                                            }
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
        
         let alert = UIAlertController(title: "\(selectRowmaterial == "Coil" ? "Coil Number: \(getCurrentCoilNo+1)" : "SOP Alert")", message: msg, preferredStyle: .alert)
         let ok = UIAlertAction(title: "OK", style: .default, handler: { action in
             self.navigationController?.popViewController(animated: true)
             self.delegate?.send_confirmation()
         })
         alert.addAction(ok)
         DispatchQueue.main.async(execute: {
            self.present(alert, animated: true)
        })
    }
    
    
}




extension UpdateStockDetailsVC : UITableViewDelegate, UITableViewDataSource {
    
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return identidyArr.count
    }
    
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        switch identidyArr[indexPath.row] {
        case "Weight", "Batch No.", "Shade", "Total Ltr", "Coil Weight", "Coil Thickness","Invoice No.":   //TEXTField
            let cell = tableview.dequeueReusableCell(withIdentifier: "TextFieldTableCell", for: indexPath) as! TextFieldTableCell
            cell.textfield.placeholder = "Enter \(identidyArr[indexPath.row])"
            cell.textfield.tag = indexPath.row
            cell.textfield.text = selectImgname[indexPath.row]
            cell.delegate = self
            return cell
            
        case "Kanta slip", "Invoice", "TC", "Coil Challan To Jennex", "Challan From Jennex","Coil TC", "Coil Invoice","Coil Slip", "Packing List":
            let cell = tableview.dequeueReusableCell(withIdentifier: "SelectImageTableCell", for: indexPath) as! SelectImageTableCell
            cell.titleLbl.text = identidyArr[indexPath.row]
            cell.imagePathLbl.text = selectImgname[indexPath.row]
            return cell
            
        case "Thickness", "Pipe Wall Thickness", "Diameter","Stage":
            let cell = tableview.dequeueReusableCell(withIdentifier: "DropdownTableCell", for: indexPath) as! DropdownTableCell
            cell.delegate = self
            cell.setData(selectmaterial: identidyArr[indexPath.row])
            cell.selectTextField.placeholder = "Select \(identidyArr[indexPath.row])"
            cell.selectTextField.tag = indexPath.row
            return cell
            
        default:
            break
        }
        return UITableViewCell()
    }
    
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
            lastselectedIndex = indexPath.row
        switch identidyArr[indexPath.row] {
        case "Kanta slip","Coil Challan To Jennex", "Challan From Jennex", "Packing List", "Coil TC", "TC" :
            self.getImage(fromSourceType: .camera)
        case "Invoice", "Coil Invoice", "Coil Slip":
            self.openAlertforCamera()
        default:
            break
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
    
    
    

    
}



extension UpdateStockDetailsVC {
    
    
    func sendDataonBack(batch: [String], qtyArr: [String], datearr: [String]) {
        var dic = [String: Any]()
        for i in 0..<batch.count  {
            dic["batch_no[\(i)]"] = batch[i]
            dic["manufacturing_date[\(i)]"] = datearr[i]
            dic["quantity[\(i)]"] = qtyArr[i]
        }
        updateStockto_server_using_APi(tempdict: dic)
    }
    
    //MARK: GET VENDER LIST FROM API
    func getLastCoiltAPI() {
        self.loaderView.isHidden = false
         NetwokHandler.get(url: .getLastCoilNoAPI) { (response, error) in
            self.loaderView.isHidden = true
            if error != nil {
                showAlertView(view: self, title: "Server Alert", msg: error ?? "")
            } else {
                if let dataResponse = response {
                    print(dataResponse)
                    if let apiError = dataResponse["error"] as? Bool,
                        !apiError {
                        if let data = dataResponse["data"] as? [String:Any] {
                            if let coil = data["coil_no"] as? Int {
                                print("Int coil : \(coil)")
                                self.getCurrentCoilNo = coil
                            }
                            if let coil = data["coil_no"] as? String {
                                print("String coil : \(coil)")
                                self.getCurrentCoilNo = Int(coil) ?? 0
                                print("Conveted", self.getCurrentCoilNo)
//                                self.getCurrentCoilNo = coil
                            }
                        }
                    } else {
                        showAlertView(view: self, title: "Server Alert", msg: dataResponse["message"] as? String ?? "Something went wrong, Please try again")
                    }
                }
            }
        }
    }
    
    
//    //MARK: GET VENDER LIST FROM API
//    func getRawMaterialDropDownLsitAPI() {
//        self.loaderView.isHidden = false
//         NetwokHandler.get(url: .getRawMaterialDropDownList) { (response, error) in
//            self.loaderView.isHidden = true
//            if error != nil {
//                showAlertView(view: self, title: "Server Alert", msg: error ?? "")
//            } else {
//                if let dataResponse = response {
//                    if let apiError = dataResponse["error"] as? Bool,
//                        !apiError {
//                        if let data = dataResponse["data"] as? [String:Any] {
//                            self.allRawMaterialList = data["raw_material_list"] as? [[String:Any]] ?? []
//                            for data in self.allRawMaterialList {
//                                let name = data["name"] as? String ?? ""
//                                self.rawMaterialList.append(name)
//                            }
//                            self.showSelectDropDown()
//                        }
//                    } else {
//                        showAlertView(view: self, title: "Server Alert", msg: dataResponse["message"] as? String ?? "Something went wrong, Please try again")
//                    }
//                }
//            }
//        }
//    }
}



extension UpdateStockDetailsVC : SelectFromDropdownDelegate {
    func sendData(stringVal: String, tag: Int) {
        selectImgname[tag] = stringVal
    }
}


//TEXT CELL DELEGATE
extension UpdateStockDetailsVC : updateTextDelegate {
    func sendDataofText(text: String, tag: Int) {
         selectImgname[tag] = text
    }
}
