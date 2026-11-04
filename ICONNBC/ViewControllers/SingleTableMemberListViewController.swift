
//
//  TableWiseListViewController.swift
//  ICONNBC
//
//  Created by Intelli on 2019-04-04.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit
import SwiftyJSON
import Fakery

class SingleTableMemberListViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {
    
    @IBOutlet var tblList:UITableView!
    @IBOutlet weak var act_indicator: UIActivityIndicatorView!
    var TableNumber : String = ""
    var MembersList = [clsMemberDetails]()
    var isRefreshing = false

    override func viewDidLoad() {
        super.viewDidLoad()
        self.getMembersList()
        self.tblList.backgroundColor = .white
        if #available(iOS 15.0, *) {
            self.tblList.sectionHeaderTopPadding = 0
        }
       // let faker = Faker(locale: "en")
        
        self.tblList.register(UINib(nibName: "MemberDetailsTblCell", bundle: nil), forCellReuseIdentifier: "MemberDetailsTblCell")
        
        self.tblList.cr.addHeadRefresh { [self] in
            self.isRefreshing = true
            self.view.isUserInteractionEnabled = false
            self.getMembersList()
           
        //    self.perform(#selector(endRefresh(_ :)), with: "1", afterDelay: 0.1)
            
           
        }
        
        // Do any additional setup after loading the view.
        
//        
//        var resultArray : [clsMemberDetails] = []
//        
//        var only1Member : [[String : Any]] = []
//        var TwoMembers : [[String : Any]] = []
//        
//        var memberDict: [String: Any] = [
//            "member_id": 1,
//            "name" : "member name 1",
//            "company_name" : "intelli",
//            "event_status" : 1,
//            "table_name" : 1
//        ]
//        
//        TwoMembers.append(memberDict)
//        
////        memberDict = [
////            "member_id": 2,
////            "name" : "member name 2",
////            "company_name" : "intelli",
////            "event_status" : 0,
////            "table_name" : 1
////        ]
//        TwoMembers.append(memberDict)
//        
////        let only1memberDict: [String: Any] = [
////            "member_id": 1,
////            "name" : "member name 1",
////            "company_name" : "intelli",
////            "event_status" : 1,
////            "table_name" : 2
////        ]
//        
//        only1Member.append(memberDict) //only1memberDict
//        
//        for i in 0..<15
//        {
//            
//            if(i == 4 || i == 9)
//            {
//                let obj = clsMemberDetails(name: "\(i+1)", mList: [])
//                resultArray.append(obj)
//            }
//            else if(i == 0 || i%2 == 0)
//            {
//                TwoMembers[0]["name"] = "\(faker.name.firstName()) \(faker.name.lastName())"
//                TwoMembers[0]["company_name"] = "\(faker.company.name())"
//                TwoMembers[0]["event_status"] = Int.random(in: 0...1)
//                TwoMembers[1]["name"] = "\(faker.name.firstName()) \(faker.name.lastName())"
//                TwoMembers[1]["company_name"] = "\(faker.company.name())"
//                TwoMembers[1]["event_status"] = Int.random(in: 0...1)
//               // var jsonArray = JSON(TwoMembers)
//                let obj = clsMemberDetails(name: "\(i+1)", mList: JSON(TwoMembers).arrayValue)
//                resultArray.append(obj)
//            }
//            else
//            {
//                only1Member[0]["name"] = "\(faker.name.firstName()) \(faker.name.lastName())"
//                only1Member[0]["company_name"] = "\(faker.company.name())"
//                only1Member[0]["event_status"] = Int.random(in: 0...1)
//                let obj = clsMemberDetails(name: "\(i+1)", mList: JSON(only1Member).arrayValue)
//                resultArray.append(obj)
//            }
//        }
//       
////        let obj1 = clsMemberDetails(name: "1", mList: jsonArray.arrayValue)
////        let obj2 = clsMemberDetails(name: "2", mList: singleJsonArray.arrayValue)
//      //  let obj3 = clsMemberDetails(name: "C", mList:  jsonArray.arrayValue)
//        
////        resultArray.append(obj1)
////        resultArray.append(obj2)
//       // resultArray.append(obj3)
//        
//        self.MembersList = resultArray
//        self.tblList.reloadData()
    }
    
    @objc func endRefresh(_ MemberId : String)
    {
        self.tblList.cr.endHeaderRefresh()
    }
    
    // MARK: - tableView methods
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return self.MembersList.count
    }
    
    //    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
    //        return "\(section)"
    //    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let bg_vw = UIView(frame: CGRect(x: 0, y: 0, width: self.tblList.frame.size.width, height: 40.0))
        bg_vw.backgroundColor = UIColor(red: 239.0/255.0, green: 239.0/255.0, blue: 239.0/255.0, alpha: 1)
        bg_vw.tag = section + 100
        
        let lbl_title = UILabel(frame: CGRect(x: 20, y: 0, width: bg_vw.frame.size.width - 20, height: bg_vw.frame.size.height))
        lbl_title.backgroundColor = UIColor.clear
        lbl_title.text =  "Table No : \(self.MembersList[section].Title)"//"\(section)"
        lbl_title.font = UIFont(name: "Helvetica-Bold", size: 18.0)
        bg_vw.addSubview(lbl_title)
        
        let separator = UIView(frame: CGRect(x: 0, y: bg_vw.frame.size.height-1, width: self.tblList.frame.size.width, height: 1))
        separator.backgroundColor = UIColor.white
       // bg_vw.addSubview(separator)
        
        let img_icon = UIImageView(frame: CGRect(x: bg_vw.frame.size.width - 42, y: 10, width: 20.0, height: 20.0))
        img_icon.image = (self.MembersList[section].isOpen == "0") ? UIImage(named: "arrow_close.png") : UIImage(named: "arrow_open.png")
       // bg_vw.addSubview(img_icon)
        
//        let tapgesture = UITapGestureRecognizer(target: self , action: #selector(self.sectionTapped(_:)))
//        bg_vw.addGestureRecognizer(tapgesture)
        
        return bg_vw
    }
    
    @objc func sectionTapped(_ sender: UITapGestureRecognizer){
        if(self.MembersList[(sender.view?.tag)! - 100].isOpen == "1"){
            self.MembersList[(sender.view?.tag)! - 100].isOpen = "0"
        }else{
            self.MembersList[(sender.view?.tag)! - 100].isOpen = "1"
        }
        self.tblList.reloadSections(IndexSet(integer: (sender.view?.tag)! - 100), with: .automatic)
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 40.0
    }
    
//    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
//        return 75.0
//    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        if(self.MembersList[section].isOpen == "0")
        {
            return 0
        }
        else
        {
            let member_cnt = self.MembersList[section].MemberList.count
            return (member_cnt == 0) ? 1 : member_cnt
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "MemberDetailsTblCell", for: indexPath) as! MemberDetailsTblCell
        cell.selectionStyle = .none
        
        let memberArray = self.MembersList[indexPath.section].MemberList
        if(memberArray.count == 0)
        {
             cell.lblTableNo.text = ""
             cell.lblMemberName.text = ""
             cell.lblCompanyName.text = ""
             cell.lblNoMember.isHidden = false
             cell.lblSeparator.isHidden = true
             cell.btnIsArrived.isHidden = true
        }
        else
        {
            cell.lblTableNo.text = "" //memberArray[indexPath.row][MemberListDetails.keyTableName].stringValue
            cell.lblMemberName.text = memberArray[indexPath.row][MemberListDetails.keyMemberName].stringValue
            cell.lblCompanyName.text = memberArray[indexPath.row][MemberListDetails.keyCompanyName].stringValue.uppercased()
            
            if(indexPath.row == memberArray.count - 1)
            {
                cell.lblSeparator.isHidden = true
            }
            else
            {
                cell.lblSeparator.isHidden = false
            }
            
            cell.lblNoMember.isHidden = true
            cell.btnIsArrived.isHidden = false
            cell.btnIsArrived.tag = (indexPath.section * 1000) + indexPath.row
           // cell.btnIsArrived.addTarget(self, action: #selector(ArrivedChanged), for: .touchUpInside)
            if(memberArray[indexPath.row][MemberListDetails.keyEventStatus].intValue == 0)
            {
                cell.btnIsArrived.isSelected = false
            }
            else
            {
                cell.btnIsArrived.isSelected = true
            }
        }
        
        return cell
    }
    
    @IBAction func moveBack(_ sender: Any)
    {
        self.navigationController?.popViewController(animated: false)
    }
    
    @objc func ArrivedChanged(_ sender: Any)
    {
        let btn = sender as! UIButton
        let sec = btn.tag/1000
        let rw = btn.tag%1000
        
        btn.isSelected = !btn.isSelected
        let memberArray = self.MembersList[sec].MemberList
        //JSON(rawValue: memberArray[rw][MemberListDetails.keyEventStatus] = (btn.isSelected ? 1 : 0))
        
        self.act_indicator.startAnimating()
        self.view.isUserInteractionEnabled = false
        
        let params : [String : Any] = [keyMemberId :  memberArray[rw][MemberListDetails.keyMemberId]]
        
        NetworkUtilities.shared.makePOSTRequest(with: baseURL + change_status_api, parameters: params) { (response) in
            
            if (response.error == nil)
            {
                if(response.result[keyResponseCode].stringValue == keyResponseCodeSuccess)
                {
                    self.tblList.reloadRows(at: [IndexPath(row: rw, section:sec)], with: .none)
                }
                else
                {
                    //self.lblErrorInfo.text = response.result[keyResponseText].stringValue
                }
            }
            else
            {
               // self.lblErrorInfo.text = response.error!.localizedDescription
            }
            self.act_indicator.stopAnimating()
            self.view.isUserInteractionEnabled = true
        }
    }
    
    @IBAction func btnMenuClicked(_ sender: Any)
    {
        let optionMenu = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
        
        let NameAction = UIAlertAction(title: "Guest View", style: .default, handler: { (alert: UIAlertAction!) -> Void in
            let TblVc = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "NameWiseListViewController") as! NameWiseListViewController
            self.navigationController?.pushViewController(TblVc, animated: false)
        })
        
        let TableAction = UIAlertAction(title: "Table View", style: .default, handler: { (alert: UIAlertAction!) -> Void in
            let TblVc = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "TableWiseListViewController") as! TableWiseListViewController
            self.navigationController?.pushViewController(TblVc, animated: false)
        })
        
        let cancelAction = UIAlertAction(title: "Cancel", style: .cancel)
        
        optionMenu.addAction(NameAction)
        optionMenu.addAction(TableAction)
        optionMenu.addAction(cancelAction)
        
        if UIDevice.current.userInterfaceIdiom == .pad {
            if let popover = optionMenu.popoverPresentationController {
                popover.sourceView = (sender as! UIView) // UIButton
                popover.sourceRect = (sender as AnyObject).bounds
                popover.permittedArrowDirections = .any
            }
        }
        
        self.present(optionMenu, animated: true, completion: nil)
    }
    
    func getMembersList()
    {
        if(!self.isRefreshing)
        {
            self.act_indicator.startAnimating()
        }

        NetworkUtilities.shared.makePOSTRequest(with: baseURL + gettableWiseMember_api, parameters: nil) { (response) in
            
            if (response.error == nil)
            {
                if(response.result[keyResponseCode].stringValue == keyResponseCodeSuccess)
                {
                    if(response.result[keyListTableData].exists())
                    {
                        self.MembersList = response.result[keyListTableData].arrayValue.compactMap(clsMemberDetails.init).filter({ $0.Title == self.TableNumber })
                        self.MembersList.forEach({ $0.isOpen = "1" })
                        self.tblList.reloadData()
                    }
                }
                else
                {
                    //self.lblErrorInfo.text = response.result[keyResponseText].stringValue
                }
            }
            else
            {
                // self.lblErrorInfo.text = response.error!.localizedDescription
            }
            self.act_indicator.stopAnimating()
            self.view.isUserInteractionEnabled = true
            
            if(self.isRefreshing)
            {
                self.tblList.cr.endHeaderRefresh()
                self.isRefreshing = false
            }
        }
    }
}
