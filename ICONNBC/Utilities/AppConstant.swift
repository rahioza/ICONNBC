//
//  AppConstant.swift
//  ICONNBC
//
//  Created by Intelli on 2019-04-04.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit

//let baseURL = "https://iconnbc.intellimanagement.com/api/"
let baseURL = "https://iconnbc.com/api/"
//"http://intelligrp.com/iconnbc/public/api/"
//let selectedTableURL = "http://intelligrp.com/iconnbc/public/images/table_"
let selectedTableURL = "https://iconnbc.intellimanagement.com/images/table/table-"

let getMember_api = "get-member-detail"
let gettableWiseMember_api = "get-tablewise-member"
let getnameWiseMember_api = "get-namewise-member"
let change_status_api = "change-status"
let uncheck_member_api = "undo-status"

let keyResponseCode = "ResponseCode"
let keyResponseCodeSuccess = "1"
let keyResponseCodeError = "0"
let keyResponseText = "ResponseText"
let keyListData = "MemberList"
let keyListTableData = "memberList"


let keyMemberId = "member_id"
let keyMemberDetails = "member"
let keyMemberName = "MemberName"
let keyIsVIPGuest = "IsVIPGuest"
let keyTableNumber = "table_name"
let keyTicketStatus = "Status"

let keyArrivedTitle = "arrived"
let keyNotArrivedTitle = "not_arrived"

let keyTitleName = "name"
let keyMembersListName = "members"

struct MemberListDetails {
    static let keyMemberId = "member_id"
    static let keyMemberName = "name"
    static let keyCompanyName = "company_name"
    static let keyEventStatus = "event_status"
    static let keyTableName = "table_name"
}
