//
//  ViewController.swift
//  ICONNBC
//
//  Created by Intelli on 2019-04-01.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit

class HomeViewController: UIViewController, UIAlertViewDelegate {

    //@IBOutlet var lblTicketTitle:UILabel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view, typically from a nib.
        
//        let attributeString =  NSMutableAttributedString(string: self.lblTicketTitle.text!)
//        attributeString.addAttribute(NSAttributedString.Key.underlineStyle, value: 1, range: NSMakeRange(0, attributeString.length))
//        self.lblTicketTitle.attributedText = attributeString
    }

    @IBAction func OpenScanningView(_ sender: Any)
    {
        let ScnVc = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "ScannerViewConroller") as! ScannerViewConroller
        self.navigationController?.pushViewController(ScnVc, animated: false)
//        
//        let TblVc = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "MemberInfoViewController") as! MemberInfoViewController
//        TblVc.MemberId = "1"
//        self.navigationController?.pushViewController(TblVc, animated: false)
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
            
//            optionMenu.modalPresentationStyle = .popover
//            optionMenu.popoverPresentationController?.sourceView = view
//            optionMenu.popoverPresentationController?.sourceRect = .zero
        }

        self.present(optionMenu, animated: true, completion: nil)
    }
    
}

