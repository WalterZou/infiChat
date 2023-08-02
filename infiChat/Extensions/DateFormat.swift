//
//  DateFormat.swift
//  infiChat
//
//  Created by Walter on 2023/8/2.
//

import Foundation

extension Date {
    func formatted() -> String {
        // 默认格式
        return formatted(format: "yyyy-MM-dd HH:mm:ss")
    }

    func formatted(format: String) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = format
        return dateFormatter.string(from: self)
    }
}
