//
//  clsMemberDetails.swift
//  ICONNBC
//
//  Created by Intelli on 2019-04-05.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit
import SwiftyJSON

class clsMemberDetails: NSObject
{
    var Title : String = ""
    var MemberList : [JSON] = []
    var isOpen : String = ""
    
    init?(fromJson json: JSON!){
        if json.isEmpty{
            return
        }
        
        self.Title = json[keyTitleName].stringValue
        self.MemberList = json[keyMembersListName].arrayValue
        self.isOpen = "0"
    }
    
    
    init(name: String, mList: [JSON]) {
          self.Title = name
          self.MemberList = mList
          self.isOpen = "0"
      }
}

