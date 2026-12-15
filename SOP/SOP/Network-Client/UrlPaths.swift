//
//  UrlPaths.swift
//  SOP
//
//  Created by Shivam Saini on 06/10/18.
//  Copyright © 2018 StarTrack. All rights reserved.
//

import UIKit

let baseURl: String = "https://sop.sparklemanufacturing.com/"   // for live
//let baseURl: String = "https://betasop.sparklemanufacturing.com/"  // Demo

//http://sop.sparklemanufacturing.com/

//http://sop.sparklemanufacturing.com/adminUsers/loginApp.json.
enum UrlPaths {
    
    case login
    case uploadBarcode
    case scanHistory(Int, String)
    case scanStage22History(String)
    case radiatorList
    case radiatorVolume
    case addThinner
    case getRMtr12Stage
    case getRMtr16Stage
    case getRMtr17Stage
    case addThinnerfor16Stage
    case addThinnerfor17Stage
    case getVenderApi
    case getLastCoilNoAPI
    case uploadStockAPI
    case sendInvoiceGeneratorAPI
    case sendInvoiceGeneratorAPIInvoiceYes
    case alreadyScanAPI
    case getRadiatorCount
    case getRawMaterialDropDownList
    case getEmployeeListAPI
    case getEmployeeDetails
    case saveEmployeeJoiningData
    case saveEmployeeESICard
    case saveGovIDData
    case saveRfidData
    case saveRentAggrementData
    case saveSalarySlipData
    case saveSecuritySlipData
    case saveTraingingRecord
    case savepancardData
    case saveEducationData
    case saveBankProof
    case radiatorPlumImageStatus
    case getConsumableList
    case insertConsumableInputRaw
    case getAllVendarList
    case getStageList
    case getStageByItemCodeAPI
    case getuserByStageAPI
    case addStoreItemAPI
    case getMinMaxvalue(String)
    case getBatchMessage12
    case getBatchMessage16
    case getBatchMessage17
    case checkNeedToCheckWeightIn
    case radioRmtrCountS8
    case invoiceList(Int)
    
    
    var urlString: String {
        return baseURl + self.stringBuilder()
    }
    
    var apiUrl: URL {
        return URL(string: self.urlString)!
    }
    
    private func stringBuilder() -> String {
        switch self {
        case .login:
            return "adminUsers/loginApp.json"
        case .uploadBarcode:
//            return "jobItems/scanAppNew.json"
            return "jobItems/scanAppNew13.json"
        case .scanHistory(let userID, let plant_type):
            return "jobItemHistories/userDashboardApp.json?user_id=\(userID)&batch_plant=\(plant_type)"
        case .radiatorVolume :
            return "radiatorVolumes/add.json"
        case .radiatorList:
            return "radiatorVolumes/getList.json"
        case .addThinner:
             return "JobItems/addThinner.json"
        case .getRMtr12Stage:
             return "JobItems/scanAppRmter12.json"
        case .getRMtr16Stage:
             return "JobItems/scanAppRmter16.json"
        case .getRMtr17Stage:
             return "JobItems/scanAppRmter17.json"
        case .addThinnerfor16Stage:
             return "JobItems/addThinner16.json"
        case .addThinnerfor17Stage:
             return "JobItems/addThinner17.json"
        case .radiatorPlumImageStatus:
             return "jobItems/raditorPlumImageStatus.json"
            
        case .getVenderApi:
             return "StockRawMaterials/stocksupplierlist.json"
        case .getLastCoilNoAPI:
             return "StockRawMaterials/lastcoilno.json"
        case .uploadStockAPI:
             return "StockRawMaterials/addstock.json"
        case .scanStage22History(let userID):
            return "customers/customerItems.json?user_id=\(userID)"
        case .sendInvoiceGeneratorAPI:
             return "customers/addCustomerItems.json"
        case .sendInvoiceGeneratorAPIInvoiceYes:
             return "customers/addCustomerItemsInvoiceYes.json"
        case .alreadyScanAPI:
             return "customers/alreadyScan.json"
        case .getEmployeeListAPI:
            return "employees/employeeListActiveApp.json"
        case .getEmployeeDetails:
            return "employees/employeeActiveByIdApp.json"
        case .getRadiatorCount:
            return "JobItems/raditorCount.json"
        case .saveEmployeeJoiningData:
            return "employees/employeeSaveJoiningLetterApp.json"
            
        case .saveEmployeeESICard:
            return "employees/employeeSaveEsicCardApp.json"
            
        case .saveGovIDData:
            return "employees/employeeSaveGovtIdApp.json"
            
        case .saveRfidData:
            return "employees/employeeSaveRfidCardApp.json"
            
        case .saveRentAggrementData:
            return "employees/employeeSaveRentAgreementApp.json"
            
        case .saveSalarySlipData:
            return "employees/employeeSaveSalarySlipApp.json"
            
        case .saveSecuritySlipData:
            return "employees/employeeSaveSecuritySlipApp.json"
            
        case .saveTraingingRecord:
            return "employees/employeeSaveTrainingRecordApp.json"
            
        case .savepancardData:
            return "employees/employeeSavePanCardApp.json"
            
        case .saveEducationData:
            return "employees/employeeSaveEducationCertificateApp.json"
            
        case .saveBankProof:
            return "employees/employeeSaveBankProofApp.json"
            
        case .getRawMaterialDropDownList:
            return "RawMaterials/getRawMaterialListApp.json"
            
        case .getConsumableList:
            return "RawMaterials/getConsumableListApp.json"
            
        case .insertConsumableInputRaw:
            return "RawMaterials/insertConsumableRawInputsApp.json"
            
        case .getAllVendarList:
            return "RawMaterials/vendorList.json"
            
        case .getStageList:
            return "adminUsers/stageListApp.json"
            
        case .getStageByItemCodeAPI:
            return "RawMaterials/getStageByItemCodeApp.json"
            
        case .getuserByStageAPI:
            return "RawMaterials/getuserByStageIdApp.json"
            
        case .addStoreItemAPI:
            return "RawMaterials/addStoreItemApp.json"
            
        case .getBatchMessage12:
            return "masters/getBatchMessage12.json"
            
        case .getBatchMessage16:
            return "masters/getBatchMessage16.json"
            
        case .getBatchMessage17:
            return "masters/getBatchMessage17.json"
            
        case .checkNeedToCheckWeightIn:
            return "jobItems/raditorCountTwe.json"
            
        case .radioRmtrCountS8:
            return "jobItems/raditorRmtrCountS8.json"
            

        case .getMinMaxvalue(let plant_type):
            return "masters/getMinMaxValue121617.json?batch_plant=\(plant_type)"

        case .invoiceList(let page):
            return "Masters/invoices.json?page=\(page)"
            
       }
    }
}


