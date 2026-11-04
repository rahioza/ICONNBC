//
//  ExtendedFunctionalities.swift
//  ICONNBC
//
//  Created by Intelli on 2019-04-04.
//  Copyright © 2019 Intelli. All rights reserved.
//

import Foundation
import UIKit

extension UIColor
{
    struct ColorCodes
    {
        static let statusbar  = UIColor(red: 27.0/255.0, green: 23.0/255.0, blue: 86.0/255.0, alpha: 1)
    }
}

// MARK:-  Error
extension NSError {
    class func error(with message: String) -> NSError {
        let error = NSError.init(domain: "Local", code: 0, userInfo: [NSLocalizedDescriptionKey : message])
        return error
    }
}
