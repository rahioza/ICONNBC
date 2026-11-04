//
//  MemberInfoViewController.swift
//  ICONNBC
//
//  Created by Intelli on 2019-04-02.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit
import SDWebImage

class MemberInfoViewController: UIViewController {

    var MemberId = "1"
    @IBOutlet var lbl_TableNo: UIButton!
    @IBOutlet weak var VIPHeight_constraint: NSLayoutConstraint!
    @IBOutlet weak var imgSelectedTable: UIImageView!
    @IBOutlet weak var lblMemberName: UILabel!
    @IBOutlet weak var lblVIPGuest: UILabel!
    @IBOutlet weak var lblEventName: UILabel!
    @IBOutlet weak var vw_get_info: UIView!
    @IBOutlet weak var lblErrorInfo: UILabel!
    @IBOutlet weak var act_indicator: UIActivityIndicatorView!
    @IBOutlet weak var lblTicketStatus: UILabel!
    @IBOutlet var btn_status: UIButton!
    var check_in_status = 0
    var member_name = ""
    var calledFrom = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.lbl_TableNo.setTitle(self.MemberId, for: .normal)
       // text = self.MemberId
        
        self.getMemberInfo()
        // Do any additional setup after loading the view.
    }
    
    @IBAction func MoveToTableInfoScreen(_ sender: Any)
    {
        let TblVc = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "SingleTableMemberListViewController") as! SingleTableMemberListViewController
        TblVc.TableNumber = self.lbl_TableNo.title(for: .normal)!
        self.navigationController?.pushViewController(TblVc, animated: false)
    }
    
    @IBAction func MoveToScanScreen(_ sender: Any)
    {
        if(self.check_in_status == 0)
        {
            let alert = UIAlertController(title: "Alert",
                                          message: "\(self.member_name) isn't checked in — leave anyway?",
                                          preferredStyle: .alert)
            
            let YesAction = UIAlertAction(title: "Yes", style: .default, handler: { (alert: UIAlertAction!) -> Void in
                self.navigationController?.popViewController(animated: false)
            })
            alert.addAction(YesAction)
            alert.addAction(UIAlertAction(title: "No",
                                          style: .default))
            
            if (UIDevice.current.model.range(of: "iPad") != nil)
            {
                alert.popoverPresentationController?.sourceView = self.view
                alert.popoverPresentationController?.sourceRect = self.view.bounds
               
            }
        
            self.present(alert, animated: true, completion: nil)
        }
        else
        {
            self.navigationController?.popViewController(animated: false)
        }
        
    }
    
    @IBAction func MoveToHomeScreen(_ sender: Any)
    {
        
       
    }
    
    func getMemberInfo()
    {
        self.act_indicator.startAnimating()
        let params : [String : Any] = [keyMemberId : self.MemberId]
        
        //NetworkUtilities.shared.makeGETRequest(with: GetMemberURL + self.MemberId)
        NetworkUtilities.shared.makePOSTRequest(with: baseURL + getMember_api, parameters: params) { (response) in
                        
            if (response.error == nil)
            {
                if(response.result[keyResponseCode].stringValue == keyResponseCodeSuccess)
                {
                    if(response.result[keyMemberDetails].exists())
                    {
                        
                        self.vw_get_info.isHidden = true
                        let member_data = response.result[keyMemberDetails].dictionaryValue
                        self.check_in_status = member_data[MemberListDetails.keyEventStatus]!.intValue
                        if(member_data[MemberListDetails.keyEventStatus]?.intValue == 0)
                        {
                            self.lblTicketStatus.text = "NOT SCANNED"
                            self.btn_status.setTitle("CHECK IN", for: .normal)
                        }
                        else
                        {
                            self.lblTicketStatus.text = "SCANNED"
                            self.btn_status.setTitle("UN-CHECK", for: .normal)
                        }
                        //(member_data[MemberListDetails.keyEventStatus]?.intValue == 0) ? "NOT SCANNED" : "SCANNED"
                        //self.lbl_TableNo.text =
                        self.lbl_TableNo.setTitle(member_data[MemberListDetails.keyTableName]?.stringValue, for: .normal)
                        self.lblMemberName.text = member_data[MemberListDetails.keyMemberName]?.stringValue
                        self.member_name = self.lblMemberName.text!
                        self.lblEventName.text =                 (member_data[MemberListDetails.keyCompanyName]?.stringValue.count == 0) ? "-" : member_data[MemberListDetails.keyCompanyName]?.stringValue
//                        "fjkdgk dgkdfgk dfgjkflhjjklgkljgkl gfhkjkjgkljfhkljfghkjgkjgkjkjjgkh jgkj kghjgkjgkljgk hjghkjgkjgkjfg"
                       
                        
                       // DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
//                        DispatchQueue.main.async {
//                            self.view.layoutIfNeeded()
//                        }
                                                
                        if(member_data[MemberListDetails.keyTableName]?.stringValue == "NA")
                        {
                            self.imgSelectedTable.isHidden = true
                        }
                        else
                        {
                            self.imgSelectedTable.isHidden = false
                            let urlStr = selectedTableURL + "\((member_data[MemberListDetails.keyTableName]?.stringValue)!).png"
                            self.imgSelectedTable!.sd_setImage(with: URL(string: urlStr)!, placeholderImage: UIImage(named: ""), options: .refreshCached, completed: nil)
                        }
                        
//                        if(member_data[keyIsVIPGuest]?.stringValue == "1")
//                        {
//                            self.lblVIPGuest.isHidden = false
//                            self.VIPHeight_constraint.constant = 20
//                        }
//                        else
//                        {
                            self.lblVIPGuest.isHidden = true
                            self.VIPHeight_constraint.constant = 0
//                        }
                    }
                }
                else
                {
                    self.lblErrorInfo.text = response.result[keyResponseText].stringValue
                }
            }
            else
            {
                self.lblErrorInfo.text = response.error!.localizedDescription
            }
            self.act_indicator.stopAnimating()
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
    
    @IBAction func btnChangeStatus(_ sender: Any)
    {
        if(self.vw_get_info.isHidden == true && self.check_in_status == 0)
        {
            self.act_indicator.startAnimating()
            self.view.isUserInteractionEnabled = false
            
            let params : [String : Any] = [keyMemberId : self.MemberId]
            
            NetworkUtilities.shared.makePOSTRequest(with: baseURL + change_status_api, parameters: params) { (response) in
                
                if (response.error == nil)
                {
                    if(response.result[keyResponseCode].stringValue == keyResponseCodeSuccess)
                    {
                        self.lblTicketStatus.text = "SCANNED"
                        self.btn_status.setTitle("UN-CHECK", for: .normal)
                        self.check_in_status = 1
                        let alert = UIAlertController(title: "Success",
                                                      message: "\(self.member_name) is checked in successfully.",
                                                      preferredStyle: .alert)
                        alert.addAction(UIAlertAction(title: "Ok",
                                                      style: .default))
                        let NextAction = UIAlertAction(title: "Scan Next", style: .default, handler: { (alert: UIAlertAction!) -> Void in
                            if(self.calledFrom == "Scan")
                            {
                                self.navigationController?.popViewController(animated: false)
                            }
                            else
                            {
                                let ScnVc = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "ScannerViewConroller") as! ScannerViewConroller
                                self.navigationController?.pushViewController(ScnVc, animated: false)
                            }
                        })
                        alert.addAction(NextAction)
                        
                        if (UIDevice.current.model.range(of: "iPad") != nil)
                        {
                            alert.popoverPresentationController?.sourceView = self.view
                            alert.popoverPresentationController?.sourceRect = self.view.bounds
                           
                        }
                    
                        self.present(alert, animated: true, completion: nil)
                        
                        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "refreshList"), object: nil, userInfo: ["member_id":self.MemberId,"event_status":self.check_in_status])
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
        else if(self.check_in_status == 1)
        {
//            let alert = UIAlertController(title: "Alert",
//                                          message: "\(self.member_name) is already checked in.",
//                                          preferredStyle: .alert)
//            alert.addAction(UIAlertAction(title: "Ok",
//                                          style: .default))
//            if (UIDevice.current.model.range(of: "iPad") != nil)
//            {
//                alert.popoverPresentationController?.sourceView = self.view
//                alert.popoverPresentationController?.sourceRect = self.view.bounds
//            }
//            self.present(alert, animated: true, completion: nil)
            
            self.act_indicator.startAnimating()
            self.view.isUserInteractionEnabled = false
            
            let params : [String : Any] = [keyMemberId : self.MemberId]
            
            NetworkUtilities.shared.makePOSTRequest(with: baseURL + uncheck_member_api, parameters: params) { (response) in
                
                if (response.error == nil)
                {
                    if(response.result[keyResponseCode].stringValue == keyResponseCodeSuccess)
                    {
                        self.lblTicketStatus.text = "NOT SCANNED"
                        self.btn_status.setTitle("CHECK IN", for: .normal)
                        self.check_in_status = 0
                        let alert = UIAlertController(title: "Success",
                                                      message: "\(self.member_name) is unchecked successfully.",
                                                      preferredStyle: .alert)
                        alert.addAction(UIAlertAction(title: "Ok",
                                                      style: .default))
                        let NextAction = UIAlertAction(title: "Scan Next", style: .default, handler: { (alert: UIAlertAction!) -> Void in
                            if(self.calledFrom == "Scan")
                            {
                                self.navigationController?.popViewController(animated: false)
                            }
                            else
                            {
                                let ScnVc = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "ScannerViewConroller") as! ScannerViewConroller
                                self.navigationController?.pushViewController(ScnVc, animated: false)
                            }
                        })
                        alert.addAction(NextAction)
                        
                        if (UIDevice.current.model.range(of: "iPad") != nil)
                        {
                            alert.popoverPresentationController?.sourceView = self.view
                            alert.popoverPresentationController?.sourceRect = self.view.bounds
                           
                        }
                    
                        self.present(alert, animated: true, completion: nil)
                        
                        NotificationCenter.default.post(name: NSNotification.Name(rawValue: "refreshList"), object: nil, userInfo: ["member_id":self.MemberId,"event_status":self.check_in_status])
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
    }

}
