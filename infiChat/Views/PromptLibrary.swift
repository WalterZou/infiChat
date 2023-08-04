//
//  PromptLibrary.swift
//  infiChat
//
//  Created by Walter on 2023/8/4.
//

import SwiftUI

struct PromptLibrary: View {
    @EnvironmentObject var appState: AppState
    @State var prompts: [PromptInLibrary] = []
    @State var isLoading: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if isLoading {
                Text("loading...")
            }
            if self.prompts.count > 0 {
                List {
                    ForEach(self.$prompts, id: \.self) { $prompt in
                        HStack(spacing: 10) {
                            VStack {
                                Text(prompt.icon).font(.system(size: 24))
                            }
                            .frame(width: 40, height: 40)
                            VStack(alignment: .leading) {
                                Text(prompt.name)
                                Text(prompt.desc)
                                    .lineLimit(/*@START_MENU_TOKEN@*/2/*@END_MENU_TOKEN@*/)
                                    .foregroundColor(.textSubdued)
                                    .font(.system(size: 12))
                            }
                            Spacer()
                        }
                        .frame(maxWidth: .infinity)
                        .padding(10)
                        .background(.backgroundSecondary)
                        .cornerRadius(5)
                    }
                }
                .listStyle(.plain)
            } else {
                Text("No Data")
            }
        }
        .frame(width: 400, height: 1000)
        .onAppear {
            self.loadPromptLibrary()
        }
    }

    struct PromptInLibrary: Decodable, Identifiable, Hashable {
        var id: Int
        var icon: String
        var name: String
        var desc: String
        var content: String
        var language: String
    }

    func loadPromptLibrary() {
        isLoading = true
        let pathString = Bundle.main.path(forResource: "PromptLibrary", ofType: "json")
        if let path = pathString {
            let url = URL(fileURLWithPath: path)

            do {
                let data = try Data(contentsOf: url)

                let decoder = JSONDecoder()
                DispatchQueue.main.async {
                    do {
                        self.prompts = try decoder.decode([PromptInLibrary].self, from: data)
                        isLoading = false
                    } catch {
                        isLoading = false
                        print("Decode Json Error")
                    }
                }
            } catch {
                isLoading = false
                print("Parse Data Error")
            }
        }
    }
}

#Preview {
    PromptLibrary().previewDevice("Macbook Pro")
}
