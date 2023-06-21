//
//  InputBarView.swift
//  infiChat
//
//  Created by Walter on 2023/6/16.
//

import SwiftUI

struct InputBarView: View {
//    @ObservedObject var chatData: ChatData
    @Binding var inputText: String
    @Binding var isPromptPanelShow: Bool
    @Binding var filteredPrompts: [Prompt]
    @Binding var prompts: [Prompt]

    func sendMessage() {
//        let message = Message(
//            id: UUID(),
//            thirdPartyID: "",
//            role: .user,
//            content: inputText,
//            prompt: "",
//            createdAt: Date()
//        )
//        chatData.getChatRes(message)
//        inputText = ""
    }

    var body: some View {
        VStack {
            HStack(alignment: .bottom, spacing: 10) {
                // 输入框
                ZStack(alignment: .leading) {
                    if inputText.isEmpty {
                        Text("/触发命令，Enter提交，Shift+Enter换行")
                            .foregroundColor(Color("WeakGreyBGFontColor"))
                            .padding(.leading, 25)
                    }
                    TextEditor(text: $inputText)
                        .scrollContentBackground(.hidden)
                        .accentColor(Color("PrimaryColor"))
                    #if os(iOS)
                        .padding(EdgeInsets(top: 4, leading: 20, bottom: 0, trailing: 20))

                    #elseif os(macOS)
                        .padding(EdgeInsets(top: 10, leading: 20, bottom: 0, trailing: 20))
                    #endif
                        .frame(minHeight: 40, maxHeight: 200)
                        .fixedSize(horizontal: false, vertical: true)
                        .onSubmit {
                            sendMessage()
                        }
                        .onChange(of: inputText) { _ in
//                            if newValue.hasPrefix("/") {
//                                if !isPromptPanelShow {
//                                    isPromptPanelShow = true
//                                    print("Prompt ON")
//                                }
//                            } else {
//                                if isPromptPanelShow {
//                                    isPromptPanelShow = false
//                                    print("Prompt OFF")
//                                }
//                            }
//                            if isPromptPanelShow {
//                                if newValue == "/" {
//                                    filteredPrompts = prompts
//                                } else {
//                                    let _newValue = newValue.replacingOccurrences(of: "/", with: "")
//                                    filteredPrompts = prompts.filter { $0.alias?.hasPrefix(_newValue) }
//                                }
//                            }
                        }
                }
                .background(Color("GreyBGColor"))
                .cornerRadius(20)
                .font(.system(size: 14))

                // 提交按钮
                VStack {
                    Button(action: {
                        sendMessage()
                    }, label: {
                        Image("arrow.up")
                    })
                    .buttonStyle(RoundedButtonStyle())
                    .frame(width: 30, height: 30)
                }.padding(.bottom, 5)
            }
            .frame(minHeight: 40)
            .padding(10)
            .overlay(Rectangle().frame(width: nil, height: 1, alignment: .top).foregroundColor(Color("WeakBorderColor")), alignment: .top)
        }
    }

    struct RoundedButtonStyle: ButtonStyle {
        func makeBody(configuration: Configuration) -> some View {
            configuration.label
                .padding()
                .background(Color("PrimaryColor"))
                .foregroundColor(.white)
                .frame(width: 30.0, height: 30.0)
                .cornerRadius(30)
                .scaleEffect(configuration.isPressed ? 0.9 : 1.0)
        }
    }
}

// struct InputBarView_Previews: PreviewProvider {
//    static var previews: some View {
//        InputBarView()
//    }
// }
