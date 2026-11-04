//
//  NetworkUtilities.swift
//  EkChat
//
//  Created by Nirav Jariwala on 16/07/18.
//  Copyright © 2018 Nirav Jariwala. All rights reserved.
//

import Foundation
import Alamofire
import SwiftyJSON

typealias APIResponseImageVideoData = (_ data: Data, _ error: Error) -> Void

struct APIResponse {
    var error: Error?
    var result: JSON
}

class NetworkUtilities : NSObject
{
    static let shared = NetworkUtilities()
    let reachablity = NetworkReachabilityManager()
    
    
    var isConnectedToInternet: Bool {
        if let isNetworkReachable = self.reachablity?.isReachable,
            isNetworkReachable == true {
            return true
        } else {
            return false
        }
    }
    
    override init() {
        super.init()
               
        self.reachablity?.startListening(onUpdatePerforming: { status in
                switch status {
                case .notReachable:
                    print("Internet Not Connected")
                case .reachable(.ethernetOrWiFi):
                    print("Connected via WiFi")
                case .reachable(.cellular):
                    print("Connected via Cellular")
                case .unknown:
                    print("Unknown Status")
                }
            })
        
        //self.reachablity?.startListening()
//        self.reachablity?.listener = { status in
//            if let isNetworkReachable = self.reachablity?.isReachable,
//                isNetworkReachable == true {
//                print("+++++++++++++++++++++++++++++++++++++++++++++++++++++++++")
//                print("Internet Connected")
//                print("+++++++++++++++++++++++++++++++++++++++++++++++++++++++++")
//            } else {
//                print("+++++++++++++++++++++++++++++++++++++++++++++++++++++++++")
//                print("Internet Disconnected")
//                print("+++++++++++++++++++++++++++++++++++++++++++++++++++++++++")
//            }
//        }
    }
    
    private func validateResponse(json: [String: Any]) -> String? {
        print("JSON: \(json)") // serialized json response
        if let error = json["error"] as? String {
            return error
        } else if let success = json["statuscode"] as? NSInteger,
            success != 200 {
            if let data = json["Responsebody"] as? String,
                data != "<null>" {
                return data
            } else {
                return nil
            }
        } else {
            return nil
        }
    }
    
    func wrongResponse(with errorMessage: String?) -> APIResponse{
        if let errorMessage = errorMessage {
            return (APIResponse.init(error: NSError.error(with: errorMessage), result: JSON.null))
        } else {
            return (APIResponse.init(error: nil, result: JSON.null))
        }
    }
    
    
    func makePOSTwithMultipartFormDataRequest(with urlString: String, fromWhere: String, parameters: Parameters?,imageParameters: Parameters?, _ completion: @escaping (APIResponse) -> Void) {
        if !self.isConnectedToInternet {
            completion(APIResponse.init(error: NSError.error(with: "cannot connect to internet"), result: JSON.null))
            
        }
        if urlString.isEmpty {
            completion(APIResponse.init(error: NSError.error(with: "request is invalid!"), result: JSON.null))
            
        }
        
        func handleCorrectResponse(with data: JSON) {
            //if let data = data["Responsebody"] as? [String: Any]
            if let data = data.dictionary!["Responsebody"]
            {
                completion(APIResponse.init(error: nil, result: JSON(data)))
            } else {
                completion(APIResponse.init(error: nil, result: data))
            }
            return
        }
        
        let headers: HTTPHeaders? = [
            "Content-type": "multipart/form-data"]
            //"Authorization": Utility.getDeviceToken()]
        //        let fullURL = self.makeAPIPath(with: urlString)
        //        print("Calling POST: \(fullURL)")
        AF.upload(
            multipartFormData: { multipartFormData in
            //multipartFormData: { (multipartFormData:MultipartFormData) in
//            if fromWhere == "ProfileSettingPage"
//            {
//                for (key, value) in imageParameters!
//                {
//                    multipartFormData.append(value as! Data,withName: key,fileName: String.init(format:"%@.jpeg",key),
//                            mimeType: "image/jpeg")
//                }
//            }
//            else if fromWhere == "StoryAdd"
//            {
//                if parameters![keyStoryType] as! String == FEEDTYPE_IMAGE
//                {
//                    for (key, value) in imageParameters!
//                    {
//                        multipartFormData.append(value as! Data,withName: key,fileName: String.init(format:"%@.jpeg",key),
//                                                 mimeType: "image/jpeg")
//                    }
//                }
//                else
//                {
//                    for (key, value) in imageParameters!
//                    {
//                        multipartFormData.append(value as! Data,withName: key,fileName: String.init(format:"%@.mp4",key),
//                                                 mimeType: "video/mp4")
//                    }
//                }
//            }
//            else if fromWhere == "Upload"
//            {
//                if parameters![keyFeedType] as! String == FEEDTYPE_IMAGE
//                {
//                    for (key, value) in imageParameters!
//                    {
//                        multipartFormData.append(value as! Data,withName: key,fileName: String.init(format:"%@.jpeg",key),
//                                                 mimeType: "image/jpeg")
//                    }
//                }
//                else
//                {
//                    for (key, value) in imageParameters!
//                    {
//                        multipartFormData.append(value as! Data,withName: key,fileName: String.init(format:"%@.mp4",key),
//                                                 mimeType: "video/mp4")
//                    }
//                }
//            }
                
            if let parameters = parameters {
                   for (key, value) in parameters {
                       multipartFormData.append(
                           "\(value)".data(using: .utf8)!,
                           withName: key
                       )
                   }
            }
//            for (key, value) in parameters!
//            {
//                multipartFormData.append((value as AnyObject).data(using: String.Encoding.utf8.rawValue)!, withName: key)
//            }
            
        },
            to: urlString,
               method: .post,
               headers: headers
        )
        .responseJSON { response in
            switch response.result {
            //usingThreshold: 1, to: urlString, method: .post, headers: headers) { (encodingResult:SessionManager.MultipartFormDataEncodingResult) in

                //switch encodingResult {
//            case .success(let upload, _, _):
            case .success(let value):
                
                if let json = value as? [String: Any] {

                    print("JSON: \(json)")
                    let jsonobj = JSON(json)
                    
                    if response.response?.statusCode == 200 {
                       if let data = jsonobj.dictionary?["Responsebody"] {
                           handleCorrectResponse(with: JSON(data))
                       } else {
                           handleCorrectResponse(with: jsonobj)
                       }
                    } else {
                            if let error = json["error"] as? String {
                                completion(self.wrongResponse(with: error))
                            } else {
                                completion(
                                    self.wrongResponse(
                                        with: json["ExceptionMessage"] as? String
                                    )
                                )
                            }
                    }
                } else {
                        completion(self.wrongResponse(with: nil))
                }
                
//                upload.responseJSON { response in
//                    if let json = response.result.value as? [String: Any] {
//                        print("JSON: \(json)") // serialized json response
//                        
//                        let jsonobj = JSON(json)
//                        if(response.response?.statusCode == 200)
//                        {
//                            if let data = jsonobj.dictionary!["Responsebody"] {
//                                handleCorrectResponse(with: JSON(data))
//                            } else {
//                                handleCorrectResponse(with: jsonobj)
//                            }
//                        }
//                        else
//                        {
//                            if let error = json["error"] as? String {
//                                return completion(self.wrongResponse(with: error))
//                            }
//                            else
//                            {
//                                return completion(self.wrongResponse(with: json["ExceptionMessage"] as? String))
//                            }
//                        }
//                        
//                    }else if let data = response.data {
//                        let dataString = String(data: data, encoding: .utf8)
//                        print("Data: \(String(describing: dataString))") // original server data as UTF8 string
//                        do {
//                            let json = try JSON.init(data:data)
//                            
//                            if(response.response?.statusCode == 200)
//                            {
//                                handleCorrectResponse(with: json)
//                            }
//                            else if((json.dictionary!["error"]) != nil)
//                            {
//                                return completion(self.wrongResponse(with: json.dictionary!["error"]?.string))
//                            }
//                            else
//                            {
//                                return completion(self.wrongResponse(with: nil))
//                            }
//                            
//                        } catch {
//                            print("Error while converting to json: \(error.localizedDescription)")
//                            completion(self.wrongResponse(with: error.localizedDescription))
//                        }
//                    } else {
//                        completion(self.wrongResponse(with: nil))
//                    }
//                    
//                    print(response.request as Any)  // original URL request
//                    print(response.response as Any) // URL response
//                    print(response.result.value as Any)   // result of response serialization
//                    
//                    print("check now")
//                }
//                break
            case .failure(let error):

                    print(error.localizedDescription)

                    if let data = response.data {

                        do {

                            let json = try JSON(data: data)

                            if response.response?.statusCode == 200 {

                                handleCorrectResponse(with: json)

                            } else if json.dictionary?["error"] != nil {

                                completion(
                                    self.wrongResponse(
                                        with: json.dictionary?["error"]?.string
                                    )
                                )

                            } else {

                                completion(self.wrongResponse(with: nil))
                            }

                        } catch {

                            completion(
                                self.wrongResponse(
                                    with: error.localizedDescription
                                )
                            )
                        }

                    } else {

                        completion(
                            self.wrongResponse(
                                with: error.localizedDescription
                            )
                        )
                    }
                }
//            case .failure(let error):
//                print(error)
//                print("Error while converting to json: \(error.localizedDescription)")
//                completion(self.wrongResponse(with: error.localizedDescription))
//                break
//            }
            print(response.request as Any)
            print(response.response as Any)
           
        }
    }
    
    func makePOSTwithDataRequest(with urlString: String, parameters: Parameters?, _ completion: @escaping (APIResponse) -> Void) {
        if !self.isConnectedToInternet {
            completion(APIResponse.init(error: NSError.error(with: "cannot connect to internet"), result: JSON.null))
            
        }
        if urlString.isEmpty {
            completion(APIResponse.init(error: NSError.error(with: "request is invalid!"), result: JSON.null))
            
        }
        
        func handleCorrectResponse(with data: JSON) {
            //if let data = data["Responsebody"] as? [String: Any]
            if let data = data.dictionary!["Responsebody"]
            {
                completion(APIResponse.init(error: nil, result: JSON(data)))
            } else {
                completion(APIResponse.init(error: nil, result: data))
            }
            return
        }
        
        let headers: HTTPHeaders? = [
            "Content-type": "application/x-www-form-urlencoded"]
            //"Authorization": Utility.getDeviceToken()]
        //        let fullURL = self.makeAPIPath(with: urlString)
        //        print("Calling POST: \(fullURL)")
        
        AF.request(urlString, method: .post, parameters: parameters, encoding: URLEncoding.httpBody, headers: headers)
            .responseJSON { response in
//                if (response.response?.statusCode == 401)
//                {
//                    if let data : [String:AnyObject] = response.value as? [String:AnyObject]{
//                        Utility.alertWithMessage(message: data["Message"] as! String)
//                    }
//                    Utility.hideLoader()
//                    return
//                }
                if let json = response.value as? [String: Any] {
                    print("JSON: \(json)") // serialized json response
                    
                    let jsonobj = JSON(json)
                    if(response.response?.statusCode == 200)
                    {
                        if let data = jsonobj.dictionary!["Responsebody"] {
                            handleCorrectResponse(with: JSON(data))
                        } else {
                            handleCorrectResponse(with: jsonobj)
                        }
                    }
                    else
                    {
                        if let error = json["error"] as? String {
                            return completion(self.wrongResponse(with: error))
                        }
                        else if let error = json["Message"] as? String {
                            return completion(self.wrongResponse(with: error))
                        }
                        else
                        {
                            return completion(self.wrongResponse(with: json["ExceptionMessage"] as? String))
                        }
                    }
                    
                } else if let data = response.data {
                    let dataString = String(data: data, encoding: .utf8)
                    print("Data: \(String(describing: dataString))") // original server data as UTF8 string
                    do {
                        let json = try JSON.init(data:data)
                        
                        if(response.response?.statusCode == 200)
                        {
                            handleCorrectResponse(with: json)
                        }
                        else if((json.dictionary!["error"]) != nil)
                        {
                            return completion(self.wrongResponse(with: json.dictionary!["error"]?.string))
                        }
                        else if((json.dictionary!["Message"]) != nil)
                        {
                            return completion(self.wrongResponse(with: json.dictionary!["Message"]?.string))
                        }
                        else
                        {
                            return completion(self.wrongResponse(with: nil))
                        }
                        
                    } catch {
                        print("Error while converting to json: \(error.localizedDescription)")
                        completion(self.wrongResponse(with: error.localizedDescription))
                    }
                } else {
                    completion(self.wrongResponse(with: nil))
                }
                
                //print(response.request as Any)  // original URL request
                //print(response.response as Any) // URL response
                //print(response.result.value as Any)   // result of response serialization
                
                //print("check now")
        }
    }
    
    func makePOSTRequest(with urlString: String, parameters: Parameters?, _ completion: @escaping (APIResponse) -> Void) {
        if !self.isConnectedToInternet {
            completion(APIResponse.init(error: NSError.error(with: "No Internet Connection."), result: JSON.null))
            
        }
        if urlString.isEmpty {
            completion(APIResponse.init(error: NSError.error(with: "request is invalid!"), result: JSON.null))
            
        }
        
        func handleCorrectResponse(with data: JSON) {
            //if let data = data["Responsebody"] as? [String: Any]
             if let data = data.dictionary!["Responsebody"]
            {
                completion(APIResponse.init(error: nil, result: JSON(data)))
            } else {
                completion(APIResponse.init(error: nil, result: data))
            }
            return
        }
        
        var headers: HTTPHeaders? = nil
        
//        if(AppDelegate.sharedDelegate().isDeviceTokenSet)
//        {
            headers = [
            "Content-type": "application/json",
            "Authorization": "Bearer wzGzappFj0paStN6qcBhH3oxaWKQsjraLl1LeIgnnFY2dHqBOcsh30mDYrVhRsF9",
            "Referer": "https://iconnbc.com/"] //AppDelegate.sharedDelegate().AuthenticationToken
//        }
//        else
//        {
//            headers = [
//                "Content-type": "application/json"]
//        }
        
        
//        let fullURL = self.makeAPIPath(with: urlString)
//        print("Calling POST: \(fullURL)")
        
        
        AF.request(urlString, method: .post, parameters: parameters, encoding: JSONEncoding.default, headers: headers)
            .responseJSON { response in
                
                
                if let request = response.request {
                    print("REQUEST:", request)
                    print("HEADERS:", request.allHTTPHeaderFields ?? [:])
                    print("BODY:", request.httpBody.flatMap {
                        String(data: $0, encoding: .utf8)
                    } ?? "No Body")
                }

                
                if let json = response.value as? [String: Any] {
                    print("JSON: \(json)") // serialized json response
                   
                    let jsonobj = JSON(json)
                    if(response.response?.statusCode == 200)
                    {
                        if let data = jsonobj.dictionary!["Responsebody"] {
                            handleCorrectResponse(with: JSON(data))
                        } else {
                            handleCorrectResponse(with: jsonobj)
                        }
                    }
                    else
                    {
                        if let error = json["error"] as? String {
                            return completion(self.wrongResponse(with: error))
                        }
                        else
                        {
                            return completion(self.wrongResponse(with: json["ExceptionMessage"] as? String))
                        }
                    }
                    
                } else if let data = response.data {
                    let dataString = String(data: data, encoding: .utf8)
                    print("Data: \(String(describing: dataString))") // original server data as UTF8 string
                    do {
                        let json = try JSON.init(data:data)
                        
                        if(response.response?.statusCode == 200)
                        {
                            handleCorrectResponse(with: json)
                        }
                        else if((json.dictionary!["error"]) != nil)
                        {
                            return completion(self.wrongResponse(with: json.dictionary!["error"]?.string))
                        }
                        else
                        {
                            return completion(self.wrongResponse(with: nil))
                        }
                        
                    } catch {
                        print("Error while converting to json: \(error.localizedDescription)")
                        completion(self.wrongResponse(with: error.localizedDescription))
                    }
                } else {
                    completion(self.wrongResponse(with: nil))
                }
               // print(response.request as Any)  // original URL request
               // print(response.response as Any) // URL response
               // print(response.result.value as Any)   // result of response serialization
                print("check now")
        }
    }
    
    func makeGETRequest(with urlString: String, parameters: Parameters? = nil, _ completion: @escaping (APIResponse) -> Void) -> Void {
        if !self.isConnectedToInternet {
            completion(APIResponse.init(error: NSError.error(with: "cannot connect to internet"), result: JSON.null))
        }
        
        if urlString.isEmpty {
            completion(APIResponse.init(error: NSError.error(with: "request is invalid!"), result: JSON.null))
        }
        
        var headers: HTTPHeaders? = [
            "Content-type":"application/json"]
         //   "Authorization": Utility.getDeviceToken()]
        
        func handleCorrectResponse(with data: JSON) {
            completion(APIResponse.init(error: nil, result: data))
            return
        }
        
//        var fullURL = ""
//        //        if  !urlString.contains(GetMapPath) {
//        //            fullURL = self.makeAPIPath(with: urlString)
//        //        } else {
//        fullURL = urlString
//        //        }
        
        
        AF.request(urlString, method: .get, parameters: parameters, headers: headers).responseJSON { response in
            if let json = response.value as? [String: Any] {
                print("JSON: \(json)") // serialized json response
                    let jsonobj = JSON(json)
                if(response.response?.statusCode == 200)
                {
                    if let data = jsonobj.dictionary!["Responsebody"] {
                        handleCorrectResponse(with: JSON(data))
                    } else {
                        handleCorrectResponse(with: jsonobj)
                    }
                }
                else
                {
                    if let error = json["error"] as? String {
                        return completion(self.wrongResponse(with: error))
                    }
                    else if let error = json["Message"] as? String {
                        return completion(self.wrongResponse(with: error))
                    }
                    else
                    {
                        return completion(self.wrongResponse(with: json["ExceptionMessage"] as? String))

                    }
                }
            } else if let data = response.data {
                let dataString = String(data: data, encoding: .utf8)
                print("Data: \(String(describing: dataString))") // original server data as UTF8 string

                do {
                       let json = try JSON.init(data:data)
                    
                        if(response.response?.statusCode == 200)
                        {
                             handleCorrectResponse(with: json)
                        }
                        else if((json.dictionary!["error"]) != nil)
                        {
                            return completion(self.wrongResponse(with: json.dictionary!["error"]?.string))
                        }
                        else if((json.dictionary!["Message"]) != nil)
                        {
                            return completion(self.wrongResponse(with: json.dictionary!["Message"]?.string))
                        }
                        else
                        {
                            return completion(self.wrongResponse(with: nil))
                        }
                    
                } catch {
                    print("Error while converting to json: \(error.localizedDescription)")
                    completion(self.wrongResponse(with: error.localizedDescription))
                }
                
            } else {
                completion(self.wrongResponse(with: nil))
            }
        }
    }
    
    func makeGETRequestURLEncoded(with urlString: String, parameters: Parameters? = nil, _ completion: @escaping (APIResponse) -> Void) -> Void {
        if !self.isConnectedToInternet {
            completion(APIResponse.init(error: NSError.error(with: "cannot connect to internet"), result: JSON.null))
        }
        
        if urlString.isEmpty {
            completion(APIResponse.init(error: NSError.error(with: "request is invalid!"), result: JSON.null))
        }
        
        let headers: HTTPHeaders? = [
            "Content-type": "application/x-www-form-urlencoded"]
            //"Authorization": Utility.getDeviceToken()]
        
        func handleCorrectResponse(with data: JSON) {
            completion(APIResponse.init(error: nil, result: data))
            return
        }
        
        //        var fullURL = ""
        //        //        if  !urlString.contains(GetMapPath) {
        //        //            fullURL = self.makeAPIPath(with: urlString)
        //        //        } else {
        //        fullURL = urlString
        //        //        }
        
        
        AF.request(urlString, method: .get, parameters: parameters, headers: headers).responseJSON { response in
            if let json = response.value as? [String: Any] {
                print("JSON: \(json)") // serialized json response
                let jsonobj = JSON(json)
                if(response.response?.statusCode == 200)
                {
                    if let data = jsonobj.dictionary!["Responsebody"] {
                        handleCorrectResponse(with: JSON(data))
                    } else {
                        handleCorrectResponse(with: jsonobj)
                    }
                }
                else
                {
                    if let error = json["error"] as? String {
                        return completion(self.wrongResponse(with: error))
                    }
                    else if let error = json["Message"] as? String {
                        return completion(self.wrongResponse(with: error))
                    }
                    else
                    {
                        return completion(self.wrongResponse(with: json["ExceptionMessage"] as? String))
                        
                    }
                }
            } else if let data = response.data {
                let dataString = String(data: data, encoding: .utf8)
                print("Data: \(String(describing: dataString))") // original server data as UTF8 string
                
                do {
                    let json = try JSON.init(data:data)
                    
                    if(response.response?.statusCode == 200)
                    {
                        handleCorrectResponse(with: json)
                    }
                    else if((json.dictionary!["error"]) != nil)
                    {
                        return completion(self.wrongResponse(with: json.dictionary!["error"]?.string))
                    }
                    else if((json.dictionary!["Message"]) != nil)
                    {
                        return completion(self.wrongResponse(with: json.dictionary!["Message"]?.string))
                    }
                    else
                    {
                        return completion(self.wrongResponse(with: nil))
                    }
                    
                } catch {
                    print("Error while converting to json: \(error.localizedDescription)")
                    completion(self.wrongResponse(with: error.localizedDescription))
                }
                
            } else {
                completion(self.wrongResponse(with: nil))
            }
        }
    }
    
    func makePUTRequest(with urlString: String, parameters: Parameters? = nil, _ completion: @escaping (APIResponse) -> Void) -> Void {
        if !self.isConnectedToInternet {
            completion(APIResponse.init(error: NSError.error(with: "cannot connect to internet"), result: JSON.null))
        }
        
        if urlString.isEmpty {
            completion(APIResponse.init(error: NSError.error(with: "request is invalid!"), result: JSON.null))
        }
        
        var headers: HTTPHeaders? = [
            "Content-type":"application/json"]
            //"Authorization": Utility.getDeviceToken()]
        
        func handleCorrectResponse(with data: JSON) {
            completion(APIResponse.init(error: nil, result: data))
            return
        }
        
        //        var fullURL = ""
        //        //        if  !urlString.contains(GetMapPath) {
        //        //            fullURL = self.makeAPIPath(with: urlString)
        //        //        } else {
        //        fullURL = urlString
        //        //        }
        
        AF.request(urlString, method: .put, parameters: parameters, encoding: JSONEncoding.default, headers: headers).responseJSON { response in
            if let json = response.value as? [String: Any] {
                print("JSON: \(json)") // serialized json response
                let jsonobj = JSON(json)
                if(response.response?.statusCode == 200)
                {
                    if let data = jsonobj.dictionary!["Responsebody"] {
                        handleCorrectResponse(with: JSON(data))
                    } else {
                        handleCorrectResponse(with: jsonobj)
                    }
                }
                else
                {
                    if let error = json["error"] as? String {
                        return completion(self.wrongResponse(with: error))
                    }
                    else if let error = json["Message"] as? String {
                        return completion(self.wrongResponse(with: error))
                    }
                    else
                    {
                        return completion(self.wrongResponse(with: json["ExceptionMessage"] as? String))
                        
                    }
                }
            } else if let data = response.data {
                let dataString = String(data: data, encoding: .utf8)
                print("Data: \(String(describing: dataString))") // original server data as UTF8 string
                
                do {
                    let json = try JSON.init(data:data)
                    
                    if(response.response?.statusCode == 200)
                    {
                        handleCorrectResponse(with: json)
                    }
                    else if((json.dictionary!["error"]) != nil)
                    {
                        return completion(self.wrongResponse(with: json.dictionary!["error"]?.string))
                    }
                    else if((json.dictionary!["Message"]) != nil)
                    {
                        return completion(self.wrongResponse(with: json.dictionary!["Message"]?.string))
                    }
                    else
                    {
                        return completion(self.wrongResponse(with: nil))
                    }
                    
                } catch {
                    print("Error while converting to json: \(error.localizedDescription)")
                    completion(self.wrongResponse(with: error.localizedDescription))
                }
                
            } else {
                completion(self.wrongResponse(with: nil))
            }
        }
    }
//    func makeGETRequestForDownloadImage(with urlString: String, parameters: Parameters? = nil, _ completion: @escaping (APIResponse) -> Void) -> Void {
//
//        if !self.isConnectedToInternet {
//            completion(APIResponse.init(error: NSError.error(with: "cannot connect to internet"), result: JSON.null))
//        }
//
//        if urlString.isEmpty {
//            completion(APIResponse.init(error: NSError.error(with: "request is invalid!"), result: JSON.null))
//        }
//
//        func handleCorrectResponse(with data: JSON) {
//            completion(APIResponse.init(error: nil, result: data))
//            return
//        }
//        Alamofire.request(urlString).responseData { (response) in
//            if let data = response.data {
//                let dataString = String(data: data, encoding: .utf8)
//                print("Data: \(String(describing: dataString))") // original server data as UTF8 string
//
//                do {
//                    let json = try JSON.init(data:data)
//
//                    if(response.response?.statusCode == 200)
//                    {
//                        handleCorrectResponse(with: json)
//                    }
//                    else if((json.dictionary!["error"]) != nil)
//                    {
//                        return completion(self.wrongResponse(with: json.dictionary!["error"]?.string))
//                    }
//                    else
//                    {
//                        return completion(self.wrongResponse(with: nil))
//                    }
//
//                } catch {
//                    print("Error while converting to json: \(error.localizedDescription)")
//                    completion(self.wrongResponse(with: error.localizedDescription))
//                }
//
//            } else {
//                completion(self.wrongResponse(with: nil))
//            }
//        }
//
//    }
    
    func makeGETRequestForDownloadImage(with urlString: String, completionHandler:@escaping (Data?, Error?)->()) ->() {
        
        if !self.isConnectedToInternet {
           // completion(APIResponse.init(error: NSError.error(with: "cannot connect to internet"), result: JSON.null))
            completionHandler(nil,NSError.error(with: "cannot connect to internet"))
            
        }
        if urlString.isEmpty {
            //completion(APIResponse.init(error: NSError.error(with: "request is invalid!"), result: JSON.null))
            completionHandler(nil,NSError.error(with: "request is invalid!"))

        }
        
        let config = URLSessionConfiguration.default
        let session = URLSession(configuration: config)
        let url  = URL(string: urlString)!
        let request = URLRequest(url: url)
        let task = session.dataTask(with: request, completionHandler: {(data, response, error) -> Void in
            print()
            
            if let dataImageVideo = data
            {
                if (response as! HTTPURLResponse).statusCode == 200
                {
                    completionHandler(dataImageVideo,nil)
                }
                else
                {
                    completionHandler(nil,error!)
                }
            }
            else
            {
                completionHandler(nil,error!)
            }
        })
        task.resume()
    }
}
