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
        NavigationStack {
            Form {
                Section("Chat") {
                    HStack {
                        #if os(iOS)
                        Label("API Key", systemImage: "key.viewfinder")
                        TextField("", text: $apiToken, prompt: Text("OpenAI API Key"))
                            .foregroundColor(Color("PlaceholderColor"))
                            .multilineTextAlignment(.trailing)
                        #endif
                        #if os(macOS)
                        TextField(text: $apiToken, label: {
                            Label("API Key", systemImage: "key.viewfinder")
                        }).textFieldStyle(.roundedBorder)
                        #endif
                        if apiToken.isEmpty {
                            Image(systemName: "exclamationmark.circle.fill")
                                .foregroundColor(.red)
                                .font(.system(size: 16))
                        } else {
                            Image(systemName: "xmark.circle")
                                .foregroundColor(Color("SecondaryFGColor"))
                                .font(.system(size: 12))
                                .onTapGesture {
                                    apiToken = ""
                                }
                        }
                    }
                    HStack {
                        Picker(selection: $gptModel) {
                            ForEach(availableModels, id: \.self) { model in
                                Text(verbatim: model)
                            }
                        } label: {
                            Label("Model", systemImage: "cube.transparent")
                        }
                    }
                    HStack {
                        Picker(selection: $contextMessageCount) {
                            ForEach(0 ..< 51, id: \.self) { count in
                                Text(String(count))
                            }
                        } label: {
                            Label("Memory", systemImage: "brain.head.profile")
                        }
                    }
                }

                #if os(macOS)
                Spacer().frame(height: 30)
                Section("System") {
                    Picker(selection: $hotKey, content: {
                        ForEach(avalableHotKeys, id: \.self) { hotkey in
                            Text(hotkey)
                        }
                    }, label: {
                        Label("Hotkey", systemImage: "keyboard")
                    })
                }
                Spacer()
                #endif
            }
            #if os(macOS)
            .padding(30)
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
