//
//  NameWiseListViewController.swift
//  ICONNBC
//
//  Created by Intelli on 2019-04-04.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit
import SwiftyJSON
import CRRefresh
import Fakery

class NameWiseListViewController: UIViewController, UITableViewDelegate, UITableViewDataSource, UISearchBarDelegate {

    @IBOutlet weak var scrBar: UISearchBar!
    @IBOutlet var tblList:UITableView!
    @IBOutlet weak var lblArrived: UILabel!
    @IBOutlet weak var lblNotArrived: UILabel!
    @IBOutlet weak var vw_showdata: UIView!
    @IBOutlet weak var act_indicator: UIActivityIndicatorView!
    @IBOutlet weak var segFilters: UISegmentedControl!
    var MembersList : [clsMemberDetails] = [] //[JSON]()
    var filteredMembersList: [clsMemberDetails] = []
    var isRefreshing = false
    var selectedIndex = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()

        self.tblList.backgroundColor = .white
        if #available(iOS 15.0, *) {
            self.tblList.sectionHeaderTopPadding = 0
        }
        self.segFilters.isHidden = true
        self.vw_showdata.isHidden = true
        self.scrBar.isHidden = true
        self.view.isUserInteractionEnabled = false
        self.getMembersList()
        self.tblList.register(UINib(nibName: "MemberDetailsTblCell", bundle: nil), forCellReuseIdentifier: "MemberDetailsTblCell")
        self.segFilters.selectedSegmentIndex = 0
        self.segFilters.selectedSegmentTintColor = UIColor(red: 239.0/255.0, green: 239.0/255.0, blue: 239.0/255.0, alpha: 1)
        
        self.scrBar.delegate = self
        self.scrBar.placeholder = "Search Guest"
        //let faker = Faker(locale: "en")
           
        self.tblList.cr.addHeadRefresh {
            
            let text = self.scrBar.text!.trimmingCharacters(in: .whitespacesAndNewlines)
            if(text.count > 0)
            {
                self.tblList.cr.endHeaderRefresh()
            }
            else
            {
                self.view.isUserInteractionEnabled = false
                self.isRefreshing = true
                self.getMembersList()
                //            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                //                self.searchFunction()
                //            }
                // self.perform(#selector(self.endRefresh(_ :)), with: "1", afterDelay: 0.1)
            }
        }
        
        NotificationCenter.default.addObserver(self, selector: #selector(refreshList), name: NSNotification.Name(rawValue:"refreshList"), object: nil)
        
        // Do any additional setup after loading the view.

    }
    
    @objc func refreshList(notification : NSNotification)
    {
        let uinfo = notification.userInfo

        for (sectionIndex, section) in MembersList.enumerated() {
            if let rowIndex = section.MemberList.firstIndex(where: {
                $0[MemberListDetails.keyMemberId].stringValue == uinfo!["member_id"] as! String
            }) {

                // Update event status to 1
                MembersList[sectionIndex].MemberList[rowIndex][MemberListDetails.keyEventStatus] = JSON(uinfo!["event_status"] as! Int)
                
                let text = self.scrBar.text!.trimmingCharacters(in: .whitespacesAndNewlines)
                if(text.count > 0)
                {
                    // If you're displaying filteredMembersList, update it too if needed
                    if let filteredSectionIndex = filteredMembersList.firstIndex(where: { $0.Title == section.Title }),
                       let filteredRowIndex = filteredMembersList[filteredSectionIndex].MemberList.firstIndex(where: {
                           $0[MemberListDetails.keyMemberId].stringValue == uinfo!["member_id"] as! String
                       }) {

                        filteredMembersList[filteredSectionIndex].MemberList[filteredRowIndex][MemberListDetails.keyEventStatus] = JSON(uinfo!["event_status"] as! Int)
                        
                        // Reload only the affected row (if using MembersList as data source)
                        tblList.reloadRows(at: [IndexPath(row: filteredRowIndex, section: filteredSectionIndex)], with: .none)
                    }
                }
                else
                {
                    // Reload only the affected row (if using MembersList as data source)
                    tblList.reloadRows(at: [IndexPath(row: rowIndex, section: sectionIndex)], with: .none)
                }
                
                if(uinfo!["event_status"] as! Int == 1)
                {
                    self.lblArrived.text = "\(Int(self.lblArrived.text!)! + 1)"
                    self.lblNotArrived.text = "\(Int(self.lblNotArrived.text!)! - 1)"
                }
                else
                {
                    self.lblArrived.text = "\(Int(self.lblArrived.text!)! - 1)"
                    self.lblNotArrived.text = "\(Int(self.lblNotArrived.text!)! + 1)"
                }
                break
            }
        }
        
        
//        self.getMembersList()
//        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
//            self.searchFunction()
//        }
    }
    
    @objc func endRefresh(_ MemberId : String)
    {
        self.tblList.cr.endHeaderRefresh()
    }
    
    // MARK: - tableView methods
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return self.filteredMembersList.count
    }
    
//    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
//        return "\(section)"
//    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let bg_vw = UIView(frame: CGRect(x: 0, y: 0, width: self.tblList.frame.size.width, height: 40.0))
        bg_vw.backgroundColor = UIColor(red: 239.0/255.0, green: 239.0/255.0, blue: 239.0/255.0, alpha: 1)
        let lbl_title = UILabel(frame: CGRect(x: 20, y: 0, width: bg_vw.frame.size.width - 20, height: bg_vw.frame.size.height))
        lbl_title.backgroundColor = UIColor.clear
        lbl_title.text =  self.filteredMembersList[section].Title
        //[keyTitleName].stringValue//"\(section)"
        lbl_title.font = UIFont(name: "Helvetica-Bold", size: 18.0)
        bg_vw.addSubview(lbl_title)
        return bg_vw
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 40.0
    }
    
//    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
//        return 75.0
//    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        let member_cnt = self.filteredMembersList[section].MemberList.count
        //[keyMembersListName].arrayValue.count
        return (member_cnt == 0) ? 1 : member_cnt
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "MemberDetailsTblCell", for: indexPath) as! MemberDetailsTblCell
        cell.selectionStyle = .none
        
        let memberArray = self.filteredMembersList[indexPath.section].MemberList
        //[keyMembersListName].arrayValue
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
        
            cell.lblTableNo.text = memberArray[indexPath.row][MemberListDetails.keyTableName].stringValue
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
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
//        let text = self.scrBar.text!.trimmingCharacters(in: .whitespacesAndNewlines)
//        if(text.count > 0)
//        {
            let TblVc = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "MemberInfoViewController") as! MemberInfoViewController
            let memberArray = self.filteredMembersList[indexPath.section].MemberList
            TblVc.MemberId = memberArray[indexPath.row][MemberListDetails.keyMemberId].stringValue
            TblVc.calledFrom = "List"
            self.navigationController?.pushViewController(TblVc, animated: false)
//        }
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
        

    @IBAction func moveBack(_ sender: Any)
    {
        self.navigationController?.popViewController(animated: false)
    }
    
    @IBAction func btnMenuClicked(_ sender: Any)
    {
        let optionMenu = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
        
        let NameAction = UIAlertAction(title: "Guest View", style: .default)
        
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
    
    
//    func changeStatus()
//    {
//
//    }
                        
    
    func getMembersList()
    {
        if(!self.isRefreshing)
        {
            self.act_indicator.startAnimating()
        }
        
        var params : [String : Any] = [:]
        
        if(self.selectedIndex == 1)
        {
            params["event_status"] = 1
        }
        else if(self.selectedIndex == 2)
        {
            params["event_status"] = 0
        }
        
        NetworkUtilities.shared.makePOSTRequest(with: baseURL + getnameWiseMember_api, parameters: params) { (response) in
            
            if (response.error == nil)
            {
                if(response.result[keyResponseCode].stringValue == keyResponseCodeSuccess)
                {
                    if(response.result[keyListData].exists())
                    {
                        //self.MembersList.removeAll()
                        //self.vw_get_info.isHidden = true
                        self.segFilters.isHidden = false
                        self.vw_showdata.isHidden = false
                        self.scrBar.isHidden = false
                        self.MembersList = response.result[keyListData].arrayValue.compactMap(clsMemberDetails.init)
                        self.filteredMembersList = self.MembersList
                        self.tblList.reloadData()
                        self.lblArrived.text = response.result[keyArrivedTitle].stringValue
                        self.lblNotArrived.text = response.result[keyNotArrivedTitle].stringValue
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
    
    //MARK: - search methods
    
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {

        self.searchFunction()
    }
    
    func searchFunction()
    {
        let text = self.scrBar.text!.trimmingCharacters(in: .whitespacesAndNewlines)

        if text.isEmpty {

            self.filteredMembersList = self.MembersList
            self.tblList.reloadData()
            return
        }

        self.filteredMembersList.removeAll()

        for section in self.MembersList {

            let matchedMembers = section.MemberList.filter { member in

                let memberName = member[MemberListDetails.keyMemberName].stringValue

                return memberName.range(of: text,
                                        options: .caseInsensitive) != nil
            }

            if !matchedMembers.isEmpty {

                let newSection = clsMemberDetails(
                    name: section.Title,
                    mList: matchedMembers
                )

                self.filteredMembersList.append(newSection)
            }
        }

        self.tblList.reloadData()
    }
    
    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {

        self.filteredMembersList = self.MembersList
        self.tblList.reloadData()
    }
    
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }
    
    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        self.scrBar.resignFirstResponder()
    }
    
    @IBAction func segmentValueChanged(_ sender: Any)
    {
        let segCntrl = sender as! UISegmentedControl
        self.selectedIndex = segCntrl.selectedSegmentIndex
        self.filteredMembersList = self.MembersList
        self.scrBar.resignFirstResponder()
        self.scrBar.text = ""
        self.getMembersList()
    }
    
}
