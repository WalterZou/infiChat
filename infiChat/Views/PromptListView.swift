//
//  PromptListView.swift
//  infiChat
//
//  Created by Walter on 2023/7/6.
//

import SwiftUI

struct PromptListView: View {
    @ObservedObject var chatData: ChatDataController
    var body: some View {
        List(chatData.prompts) { prompt in
            VStack {
                Text(prompt.name!)
                Text(prompt.content!)
            }
        }
    }
}

// struct PromptListView_Previews: PreviewProvider {
//    static var previews: some View {
//        PromptListView(chatData: <#ChatDataController#>)
//    }
// }
