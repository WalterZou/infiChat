//
//  ChatSettings.swift
//  infiChat
//
//  Created by Walter on 2023/8/14.
//

import OpenAI
import SwiftUI

struct ChatSettings: View {
    @AppStorage("gptModel") private var gptModel: Model = UserDefaults.standard.gptModel
    @AppStorage("contextSize") private var contextSize: Int = UserDefaults.standard.contextSize
    @AppStorage("apiToken") private var apiToken: String = UserDefaults.standard.apiToken
    @AppStorage("hapticFeedback") private var hapticFeedback: Bool = UserDefaults.standard.hapticFeedback
    @AppStorage("outputLanguage") private var outputLanguage: String = "non-specific"

    @State private var hotKey: String = "Command+Option+Space"
    private let availableModels: [Model] = [
        .gpt3_5Turbo,
        .gpt3_5Turbo_16k,
        .gpt4,
        .gpt4_32k,
    ]

    private let availableLanguages: [String] = [
        "non-specific",
        "English",
        "简体中文",
        "繁體中文",
        "日本語",
        "Português",
        "Русский",
        "Español",
        "Francais",
        "한국어",
    ]

    var body: some View {
        Section("Chat") {
            #if os(iOS)
                HStack {
                    Label("API Key", systemImage: "key.viewfinder")
                    TextField("", text: $apiToken, prompt: Text("OpenAI API Key"))
                        .foregroundStyle(.textSubdued)
                        .multilineTextAlignment(.trailing)

                    if apiToken.isEmpty {
                        Image(systemName: "exclamationmark.circle.fill")
                            .foregroundColor(.red)
                            .font(.system(size: 16))
                    }
                }
                Picker(selection: $gptModel) {
                    ForEach(availableModels, id: \.self) { model in
                        Text(verbatim: model)
                    }
                } label: {
                    Label("Model", systemImage: "cube.transparent")
                }

                Picker(selection: $contextSize) {
                    ForEach(0 ..< 51, id: \.self) { count in
                        Text(String(count))
                    }
                } label: {
                    Label("Context Messages", systemImage: "quote.bubble")
                }

                Picker(selection: $outputLanguage) {
                    ForEach(availableLanguages, id: \.self) { lang in
                        Text(verbatim: lang)
                    }
                } label: {
                    Label("Output Language", systemImage: "textformat")
                }

                Toggle(isOn: $hapticFeedback, label: {
                    Label("Haptic Feedback", systemImage: "water.waves")
                })

            #else
                TextField("APIKey", text: $apiToken).textFieldStyle(.roundedBorder)
                Picker("Model", selection: $gptModel) {
                    ForEach(availableModels, id: \.self) { model in
                        Text(verbatim: model)
                    }
                }
                Picker("Memory", selection: $contextSize) {
                    ForEach(0 ..< 51, id: \.self) { count in
                        Text(String(count))
                    }
                }
            #endif
        }
    }
}

#Preview {
    ChatSettings()
}
