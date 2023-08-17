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
    @AppStorage("contextMessageCount") private var contextMessageCount: Int = UserDefaults.standard.contextMessageCount
    @AppStorage("apiToken") private var apiToken: String = UserDefaults.standard.apiToken
    @State private var hotKey: String = "Command+Option+Space"
    private let availableModels: [Model] = [
        .gpt3_5Turbo,
        .gpt3_5Turbo_16k,
        .gpt4,
        .gpt4_32k,
    ]
    var body: some View {
        #if os(iOS)
            Section("Chat") {
                HStack {
                    Label("API Key", systemImage: "key.viewfinder").font(.system(size: 14)).foregroundStyle(.textBase)
                    TextField("", text: $apiToken, prompt: Text("OpenAI API Key"))
                        .foregroundStyle(.textSubdued)
                        .multilineTextAlignment(.trailing)

                    if apiToken.isEmpty {
                        Image(systemName: "exclamationmark.circle.fill")
                            .foregroundColor(.red)
                            .font(.system(size: 16))
                    } else {
                        Image(systemName: "xmark.circle")
                            .foregroundStyle(.textBase)
                            .font(.system(size: 12))
                            .onTapGesture {
                                apiToken = ""
                            }
                    }
                }
                Picker(selection: $gptModel) {
                    ForEach(availableModels, id: \.self) { model in
                        Text(verbatim: model)
                    }
                } label: {
                    Label("Model", systemImage: "cube.transparent").font(.system(size: 14)).foregroundStyle(.textBase)
                }

                Picker(selection: $contextMessageCount) {
                    ForEach(0 ..< 51, id: \.self) { count in
                        Text(String(count))
                    }
                } label: {
                    Label("Memory", systemImage: "brain.head.profile").font(.system(size: 14)).foregroundStyle(.textBase)
                }
            }
        #else
            TextField("APIKey", text: $apiToken).textFieldStyle(.roundedBorder)
            Picker("Model", selection: $gptModel) {
                ForEach(availableModels, id: \.self) { model in
                    Text(verbatim: model)
                }
            }
            Picker("Memory", selection: $contextMessageCount) {
                ForEach(0 ..< 51, id: \.self) { count in
                    Text(String(count))
                }
            }
        #endif
    }
}

#Preview {
    ChatSettings()
}
