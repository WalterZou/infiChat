//
//  Settings.swift
//  infiChat
//
//  Created by Walter on 2023/7/17.
//

import OpenAI
import SwiftUI

struct Settings: View {
    @State private var gptModel: Model = UserDefaults.standard.gptModel
    @State private var contextMessageCount: Int = UserDefaults.standard.contextMessageCount
    @State private var apiToken: String = UserDefaults.standard.apiToken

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
            let encryptedPart = "..."
//            let encryptedPart = String(repeating: "*", count: apiKey.count - 10)
            return apiKey.replacingCharacters(in: startIndex ..< endIndex, with: encryptedPart)
        }
    }

    var body: some View {
        NavigationView {
            Form {
//                Section("Display") {
//                    Picker("Font Size", selection: $contextMessageCount) {
//                        ForEach(10 ..< 28, id: \.self) { count in
//                            Text(String(count))
//                        }
//                    }
//                }
                Section("Chat") {
                    Picker("Model", selection: $gptModel) {
                        ForEach(availableModels, id: \.self) { model in
                            Text(verbatim: model)
                        }
                    }
                    HStack {
                        Text("API Key")
                        TextField(
                            "Input Your Open AI API Key",
                            value: $apiToken,
                            formatter: APIKeyFormatter()
                        )
                        .foregroundColor(Color("PlaceholderColor"))
                        .multilineTextAlignment(.trailing)
                        if !apiToken.isEmpty {
                            Image(systemName: "xmark.circle")
                                .foregroundColor(Color("PlaceholderColor"))
                                .font(.system(size: 12))
                                .onTapGesture {
                                    apiToken = ""
                                }
                        }
                    }
                    Picker("Context Messages", selection: $contextMessageCount) {
                        ForEach(0 ..< 101, id: \.self) { count in
                            Text(String(count))
                        }
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }
}

struct Settings_Previews: PreviewProvider {
    static var previews: some View {
        Settings().previewDevice("iPhone 14 Pro Max")
    }
}
