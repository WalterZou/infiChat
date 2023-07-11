//
//  PromptListView.swift
//  infiChat
//
//  Created by Walter on 2023/7/6.
//

import SwiftUI

struct PromptListView: View {
    @ObservedObject var chatData: ChatData
    @State private var isPresenting = false
    @State private var promptName = ""
    @State private var promptContent = ""

    func didDismiss() {}

    var body: some View {
        VStack(spacing: 0) {
            VStack {
                Button(action: {}) {
                    Label("Create new prompt", systemImage: "plus")
                }
                .frame(height: 40)
                .frame(maxWidth: .infinity)
                .background(Color("PageBGColor"))
                .cornerRadius(20)
            }
            .padding(.top, 20)
            .padding(.horizontal, 20)
            List {
                ForEach(chatData.prompts) { prompt in
                    VStack(alignment: .leading) {
                        HStack {
                            Text(prompt.name!)
                            Spacer()
                            Button(action: {
                                promptName = prompt.name ?? ""
                                promptContent = prompt.content ?? ""
                                isPresenting.toggle()
                            }) {
                                Image(systemName: "square.and.pencil")
                                    .foregroundColor(Color("SecondaryFGColor"))
                            }
                            .sheet(isPresented: $isPresenting,
                                   onDismiss: didDismiss)
                            {
                                
                            }
                        }

                        HStack {
                            Rectangle()
                                .frame(width: 4)
                                .foregroundColor(Color("MsgBGColor"))
                            Text(prompt.content!)
                                .lineLimit(2)
                        }
                        .font(.system(size: 14))
                        .foregroundColor(Color("SecondaryFGColor"))
                    }
                    .padding(.vertical, 10)
                }
                .onDelete { chatData.prompts.remove(atOffsets: $0) }
                .onMove { chatData.prompts.move(fromOffsets: $0, toOffset: $1) }
            }

            #if os(iOS)
            .toolbar {
                EditButton()
            }
            #endif
        }

        .navigationTitle("Prompts")
        .background(Color("ContentBGColor"))
    }
}
