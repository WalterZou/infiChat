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
        case gptModel
        case contextSize
        case conversationId
        case commandsOrder
        case hapticFeedback
        case outputLanguage
        case textFromClipboard
    }

    func getValue<T>(forKey key: UserDefaultsKeys) -> T? {
        return object(forKey: key.rawValue) as? T
    }

    func setValue<T>(_ value: T?, forKey key: UserDefaultsKeys) {
        set(value, forKey: key.rawValue)
    }

    var apiToken: String {
        get {
            return getValue(forKey: .apiToken) ?? ""
        }
        set {
            setValue(newValue, forKey: .apiToken)
        }
    }

    var gptModel: String {
        get {
            return getValue(forKey: .gptModel) ?? .gpt3_5Turbo
        }
        set {
            setValue(newValue, forKey: .gptModel)
        }
    }

    var contextSize: Int {
        get {
            return getValue(forKey: .contextSize) ?? 10
        }
        set {
            setValue(newValue, forKey: .contextSize)
        }
    }

    var conversationId: UUID? {
        get {
            guard let data = data(forKey: UserDefaultsKeys.conversationId.rawValue),
                  let conversationId = try? JSONDecoder().decode(UUID.self, from: data)
            else {
                return nil
            }
            return conversationId
        }
        set {
            if let data = try? JSONEncoder().encode(newValue) {
                set(data, forKey: UserDefaultsKeys.conversationId.rawValue)
            }
        }
    }

    var commandsOrder: [UUID] {
        get {
            guard let data = data(forKey: UserDefaultsKeys.commandsOrder.rawValue),
                  let commandsOrder = try? JSONDecoder().decode([UUID].self, from: data)
            else {
                return []
            }
            return commandsOrder
        }
        set {
            if let data = try? JSONEncoder().encode(newValue) {
                set(data, forKey: UserDefaultsKeys.commandsOrder.rawValue)
            }
        }
    }

    var hapticFeedback: Bool {
        get {
            return getValue(forKey: .hapticFeedback) ?? true
        }
        set {
            setValue(newValue, forKey: .hapticFeedback)
        }
    }

    var outputLanguage: String {
        get {
            return getValue(forKey: .outputLanguage) ?? "non-specific"
        }
        set {
            setValue(newValue, forKey: .outputLanguage)
        }
    }

    var textFromClipboard: Bool {
        get {
            return getValue(forKey: .textFromClipboard) ?? true
        }
        set {
            setValue(newValue, forKey: .textFromClipboard)
        }
    }
}
