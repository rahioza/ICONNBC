//
//  MemberDetailsTblCell.swift
//  ICONNBC
//
//  Created by Intelli on 2019-04-04.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit

class MemberDetailsTblCell: UITableViewCell {

    @IBOutlet var lblMemberName:UILabel!
    @IBOutlet var lblCompanyName:UILabel!
    @IBOutlet var lblTableNo:UILabel!
    @IBOutlet var lblSeparator:UILabel!
    @IBOutlet var lblNoMember:UILabel!
    @IBOutlet var btnIsArrived:UIButton!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
