//
//  MessageEditorView.swift
//  infiChat
//
//  Created by Walter on 2023/6/19.
//
import CoreData
import OpenAI
import SwiftUI

struct MessageEditorView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Prompt.name, ascending: true)],
        animation: .default
    )
    private var prompts: FetchedResults<Prompt>

    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Message.created, ascending: true)],
        animation: .default
    )
    private var messages: FetchedResults<Message>

    @State private var inputText: String = ""
    @State private var selectedPrompt: String = ""
    @State private var filteredPrompts: [Prompt] = []
    @FocusState private var focusedField: Field?

    enum Field {
        case textEditor
        case placeholder
    }

    @State var isResponding: Bool = false

    var body: some View {
        VStack(spacing: 0) {
            // 快捷 SystemPrompt
            HStack {
                Button(action: {}, label: {
                    Image(systemName: "sparkles")
                        .foregroundColor(Color("SencondaryFGColor"))
                }).buttonStyle(.plain)
                ScrollView([.horizontal]) {
                    HStack(spacing: 10) {
                        ForEach(filteredPrompts) { command in
                            VStack {
                                Text(command.name!).font(.system(size: 12))
                            }
                            .padding(.horizontal, 12)
                            .frame(height: 24, alignment: .leading)
                            .foregroundColor(Color(command.name == selectedPrompt ? "PrimaryBGTextColor" : "SencondaryFGColor"))
                            .background(Color(command.name == selectedPrompt ? "PrimaryColor" : "DefaultBGColor"))
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .stroke(Color(command.name == selectedPrompt ? "PrimaryColor" : "SencondaryFGColor"), lineWidth: 1)
                            )
                            .cornerRadius(12)
                            .onTapGesture {
                                selectedPrompt = (selectedPrompt == command.name ? "" : command.name)!
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 15)
            .padding(.vertical, 10)

            HStack {
                Button(action: {}, label: {
                    Image(systemName: "eraser")
                }).buttonStyle(.plain)
                // 输入框：TextEditor 拓展支持 placeholder
                ZStack(alignment: .leading) {
                    TextEditor(text: $inputText)
                        .scrollIndicators(.hidden)
                        .scrollContentBackground(.hidden)
                        .autocorrectionDisabled()
                        .accentColor(Color("PrimaryColor"))
                        .font(.system(size: 14))
                        .frame(maxHeight: 200)
                        .fixedSize(horizontal: false, vertical: true)
                        .focused($focusedField, equals: .textEditor)
                        .onAppear {
                            focusedField = .textEditor
                        }
                        .onChange(of: inputText) { newValue in
                            focusedField = .textEditor
                            if newValue.hasPrefix("/") {
                                let trimmedValue = newValue.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
                                if !trimmedValue.isEmpty {
                                    filteredPrompts = prompts.filter { ($0.name ?? "").localizedCaseInsensitiveContains(trimmedValue) }
                                } else {
                                    filteredPrompts = Array(prompts)
                                }
                            }
                        }
                    if inputText.isEmpty {
                        TextField("/搜索命令，Enter提交，Shift+Enter换行", text: $inputText)
                            .accentColor(Color("PrimaryColor"))
                            .foregroundColor(Color("PlaceholderColor"))
                            .focused($focusedField, equals: .placeholder)
                            .onAppear {
                                focusedField = .placeholder
                            }
                            .textFieldStyle(.plain)
                    }
                }
                .padding(.vertical, 0)
                .padding(.horizontal, 15)
                .frame(minHeight: 40)
                .background(Color("TextEditorBGColor"))
                .cornerRadius(20)
                .font(.system(size: 14))

                // 提交按钮
                VStack {
                    Button(action: {
                        fetchChatCompletion()
                    }, label: {
                        Image(systemName: "arrow.up.circle.fill")
                            .resizable()
                            .frame(width: 30, height: 30)
                            .foregroundColor(Color("PrimaryColor"))
                    })
                    .buttonStyle(.plain)
                    .disabled(isResponding)
                }
            }
            .padding(.horizontal, 15)
        }.onAppear {
            filteredPrompts = Array(prompts)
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

    func fetchChatCompletion() {
        let apiToken = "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"
        let openAI = OpenAI(apiToken: apiToken)
        let contextMessageCount = 3

        withAnimation {
            let userMessage = Message(context: viewContext)
            userMessage.id = UUID()
            userMessage.content = self.inputText
            userMessage.role = "user"
            userMessage.prompt = self.selectedPrompt
            userMessage.created = Date()

            do {
                try viewContext.save()
            } catch {
                print("Failed to save user message: \(error.localizedDescription)")
            }

            let contextMessages = messages.suffix(contextMessageCount + 1).map { message in
                Chat(role: Chat.Role(rawValue: message.role!) ?? .user, content: message.content!)
            }

            let chatQuery = ChatQuery(model: .gpt3_5Turbo, messages: contextMessages)
            self.isResponding = true

            openAI.chatsStream(query: chatQuery) { partialResult in
                switch partialResult {
                case .success(let result):
                    for choice in result.choices {
                        let fetchRequest: NSFetchRequest<Message> = Message.fetchRequest()
                        fetchRequest.predicate = NSPredicate(format: "externalId == %@", result.id)

                        do {
                            let fetchedMessages = try viewContext.fetch(fetchRequest)
                            if let streamingMessage = fetchedMessages.first {
                                let content = (streamingMessage.content ?? "") + (choice.delta.content ?? "")
                                streamingMessage.content = content

                                do {
                                    try viewContext.save()

                                } catch {
                                    print("Failed to save streaming message: \(error.localizedDescription)")
                                }
                            } else {
                                let message = Message(context: viewContext)
                                message.id = UUID()
                                message.externalId = result.id
                                message.content = choice.delta.content ?? ""
                                message.role = choice.delta.role?.rawValue ?? "assistant"
                                message.created = Date()

                                do {
                                    try viewContext.save()
                                } catch {
                                    print("Failed to save new message: \(error.localizedDescription)")
                                }
                            }

                        } catch {
                            print("Failed to fetch messages: \(error.localizedDescription)")
                            self.isResponding = false
                        }
                    }
                case .failure(let error):
                    print("partialResult.failure", error)
                }
            } completion: { error in
                self.isResponding = false
                print("chatsStream.completion:error", error as Any)
            }
        }
    }
}

// struct MessageEditorView_Previews: PreviewProvider {
//    static var previews: some View {
//        MessageEditorView().environment(\.managedObjectContext, PersistenceController.preview.container.viewContext).previewDevice(PreviewDevice(rawValue: "iPhone 14 Pro Max"))
//    }
// }
