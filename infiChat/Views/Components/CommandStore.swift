//
//  CommandStore.swift
//  infiChat
//
//  Created by Walter on 2023/8/4.
//
import SwiftUI

struct CommandStore: View {
    @EnvironmentObject var appState: AppState
    @State var commands: [FeaturedCommand] = []
    @State var isLoading: Bool = false

    var body: some View {
        VStack {
            if isLoading {
                LoadingSpinner()
            }
            if self.commands.count > 0 {
                List {
                    ForEach(commandCategories, id: \.self) { category in

                        Section(header: Text(category)) {
                            ForEach(commands.filter { $0.category == category }) { command in
                                FeaturedCommandItem(command: command)
                            }
                        }
                    }
                }

            } else if !isLoading {
                Text("No Data")
            }
        }
        .onAppear {
            self.loadCommandLibrary()
        }
    }

    var commandCategories: [String] {
        return Array(Set(commands.map { $0.category })).sorted()
    }

    func loadCommandLibrary() {
        isLoading = true
        let pathString = Bundle.main.path(forResource: "CommandLibrary", ofType: "json")
        if let path = pathString {
            let url = URL(fileURLWithPath: path)

            do {
                let data = try Data(contentsOf: url)

                let decoder = JSONDecoder()
                DispatchQueue.main.async {
                    do {
                        self.commands = try decoder.decode([FeaturedCommand].self, from: data)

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

struct FeaturedCommand: Decodable, Identifiable, Hashable {
    var id: Int
    var icon: String
    var name: String
    var desc: String
    var content: String
    var language: String
    var category: String
}

#Preview {
    CommandStore().previewDevice("Macbook Pro")
}
