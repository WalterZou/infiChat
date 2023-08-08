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
        VStack {
            if isLoading {
                LoadingSpinner()
            }
            if self.prompts.count > 0 {
                List {
                    ForEach(promptCategories, id: \.self) { category in

                        Section(header: Text(category)) {
                            ForEach(prompts.filter { $0.category == category }) { prompt in
                                PromptLibraryItem(prompt: prompt)
                            }
                        }
                    }
                }

            } else if !isLoading {
                Text("No Data")
            }
        }
        .onAppear {
            self.loadPromptLibrary()
        }
    }

    var promptCategories: [String] {
        return Array(Set(prompts.map { $0.category })).sorted()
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

struct PromptInLibrary: Decodable, Identifiable, Hashable {
    var id: Int
    var icon: String
    var name: String
    var desc: String
    var content: String
    var language: String
    var category: String
}

#Preview {
    PromptLibrary().previewDevice("Macbook Pro")
}
