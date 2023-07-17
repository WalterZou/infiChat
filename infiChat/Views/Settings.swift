//
//  Settings.swift
//  infiChat
//
//  Created by Walter on 2023/7/17.
//

import OpenAI
import SwiftUI

struct Settings: View {
    @AppStorage("gptModel") private var gptModel: Model = UserDefaults.standard.gptModel
    @AppStorage("contextMessageCount") private var contextMessageCount: Int = UserDefaults.standard.contextMessageCount
    @AppStorage("apiToken") private var apiToken: String = UserDefaults.standard.apiToken
    @AppStorage("shortcut") private var shortcut: String = UserDefaults.standard.appShortcu
    private let availableModels: [Model] = [.gpt3_5Turbo, .gpt3_5Turbo_16k, .gpt4, .gpt4_32k]

    class APIKeyFormatter: Formatter {
        override func getObjectValue(_ obj: AutoreleasingUnsafeMutablePointer<AnyObject?>?,
                                     for string: String,
                                     errorDescription _: AutoreleasingUnsafeMutablePointer<NSString?>?) -> Bool
        {
            obj?.pointee = string as AnyObject
            return true
        }

        override func string(for obj: Any?) -> String? {
            guard let apiKey = obj as? String else { return nil }
            return formatAPIKey(apiKey)
        }

        override func editingString(for obj: Any) -> String? {
            return obj as? String
        }

        private func formatAPIKey(_ apiKey: String) -> String {
            guard apiKey.count >= 15 else { return apiKey }
            let startIndex = apiKey.index(apiKey.startIndex, offsetBy: 10)
            let endIndex = apiKey.index(apiKey.endIndex, offsetBy: -5)
            #if os(iOS)
                let encryptedPart = "..."
            #elseif os(macOS)
                let encryptedPart = String(repeating: "*", count: apiKey.count - 10)
            #endif
            return apiKey.replacingCharacters(in: startIndex ..< endIndex, with: encryptedPart)
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Chat") {
                    HStack {
                        #if os(iOS)
                            Text("API Key")
                        #endif
                        TextField(
                            "API Key",
                            value: $apiToken,
                            formatter: APIKeyFormatter()
                        )
                        #if os(iOS)
                        .foregroundColor(Color("PlaceholderColor"))
                        .multilineTextAlignment(.trailing)
                        #endif
                        #if os(iOS)
                            if !apiToken.isEmpty {
                                Image(systemName: "xmark.circle")
                                    .foregroundColor(Color("PlaceholderColor"))
                                    .font(.system(size: 12))
                                    .onTapGesture {
                                        apiToken = ""
                                    }
                            }
                        #endif
                    }
                    Picker("Model", selection: $gptModel) {
                        ForEach(availableModels, id: \.self) { model in
                            Text(verbatim: model)
                        }
                    }
                    Picker("Context Messages", selection: $contextMessageCount) {
                        ForEach(0 ..< 101, id: \.self) { count in
                            Text(String(count))
                        }
                    }
                }

                Section("System") {
                    HStack {
                        #if os(iOS)
                            Text("Shortcut")
                        #endif
                        TextField(
                            "Shortcut Key",
                            text: $shortcut
                        )
                        #if os(iOS)
                        .foregroundColor(Color("PlaceholderColor"))
                        .multilineTextAlignment(.trailing)
                        #endif
                        #if os(iOS)
                            if !shortcut.isEmpty {
                                Image(systemName: "xmark.circle")
                                    .foregroundColor(Color("PlaceholderColor"))
                                    .font(.system(size: 12))
                                    .onTapGesture {
                                        shortcut = ""
                                    }
                            }
                        #endif
                    }
                }

                Spacer()
            }
            #if os(macOS)
            .padding(20)
            #endif
            .navigationTitle("Settings")
        }
    }
}

struct Settings_Previews: PreviewProvider {
    static var previews: some View {
        Settings().previewDevice("iPhone 14 Pro Max")
    }
}
