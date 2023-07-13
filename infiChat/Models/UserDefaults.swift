//
//  UserDefaults.swift
//  infiChat
//
//  Created by Walter on 2023/6/28.
//

import Foundation
import SwiftUI

extension UserDefaults {
    enum UserDefaultsKeys: String {
        case apiToken
        case messageStartFrom
        case contextMessageCount
        case conversationId
    }

    // 使用泛型避免代码重复
    func getValue<T>(forKey key: UserDefaultsKeys) -> T? {
        return object(forKey: key.rawValue) as? T
    }

    // 使用泛型避免代码重复
    func setValue<T>(_ value: T?, forKey key: UserDefaultsKeys) {
        set(value, forKey: key.rawValue)
    }

    // 重构后的apiToken属性
    var apiToken: String {
        get {
            return getValue(forKey: .apiToken) ?? ""
        }
        set {
            setValue(newValue, forKey: .apiToken)
        }
    }

    // 重构后的messageStartFrom属性
    var messageStartFrom: Date? {
        get {
            return getValue(forKey: .messageStartFrom) ?? Date(timeIntervalSince1970: 0)
        }
        set {
            setValue(newValue, forKey: .messageStartFrom)
        }
    }

    // 重构后的contextMessageCount属性
    var contextMessageCount: Int {
        get {
            return getValue(forKey: .contextMessageCount) ?? 0
        }
        set {
            setValue(newValue, forKey: .contextMessageCount)
        }
    }

    var conversationId: UUID? {
        get {
            return getValue(forKey: .conversationId) ?? nil
        }
        set {
            setValue(newValue, forKey: .conversationId)
        }
    }
}
