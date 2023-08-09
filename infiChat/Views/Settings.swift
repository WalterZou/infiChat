//
//  Settings.swift
//  infiChat
//
//  Created by Walter on 2023/7/17.
//

import OpenAI
import SwiftUI
#if os(macOS)
import KeyboardShortcuts
#endif

struct Settings: View {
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
    private let avalableHotKeys: [String] = [
        "Command+Option+Space",
        "Command+Shift+Space",
        "Command+Space",
        "Option+Space",
    ]

    var body: some View {
#if os(macOS)
        VStack {
            PopupHeader(title: "Settings", extra: { EmptyView() })
            Form {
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
                KeyboardShortcuts.Recorder("HotKey", name: .activeApp)
            }
            .padding(20)
            Spacer()
        }
        .background(.ultraThinMaterial)
        .cornerRadius(tl: 15, tr: 15)

#else
        NavigationStack {
            Form {
                Section("Chat") {
                    HStack {
                        Label("API Key", systemImage: "key.viewfinder")
                        TextField("", text: $apiToken, prompt: Text("OpenAI API Key"))
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.trailing)

                        if apiToken.isEmpty {
                            Image(systemName: "exclamationmark.circle.fill")
                                .foregroundColor(.red)
                                .font(.system(size: 16))
                        } else {
                            Image(systemName: "xmark.circle")
                                .foregroundColor(.textSubdued)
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
                        Label("Model", systemImage: "cube.transparent")
                    }

                    Picker(selection: $contextMessageCount) {
                        ForEach(0 ..< 51, id: \.self) { count in
                            Text(String(count))
                        }
                    } label: {
                        Label("Memory", systemImage: "brain.head.profile")
                    }
                }
            }
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Settings").fontWeight(.bold)
                }
            }
        }

#endif
    }
}

#Preview {
    Settings()
}
