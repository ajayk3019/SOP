//
//  UrlPaths.swift
//  SOP
//
//  Created by Shivam Saini on 06/10/18.
//  Copyright © 2018 StarTrack. All rights reserved.
//

import UIKit

let baseURl: String = "http://sop.sparklemanufacturing.com/"   // for live
//let baseURl: String = "http://betasop.sparklemanufacturing.com/"  // Demo

//http://sop.sparklemanufacturing.com/


enum UrlPaths {
    
    case login
    case uploadBarcode
    case scanHistory(Int)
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
            return "jobItems/scanAppNew.json"
        case .scanHistory(let userID):
            return "jobItemHistories/userDashboardApp.json?user_id=\(userID)"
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
        case .getVenderApi:
             return "StockRawMaterials/stocksupplierlist.json"
        case .getLastCoilNoAPI:
             return "StockRawMaterials/lastcoilno.json"
        case .uploadStockAPI:
             return "StockRawMaterials/addstock.json"
       }
    }
}


