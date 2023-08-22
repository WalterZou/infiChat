//
//  BlinkingCursor.swift
//  infiChat
//
//  Created by Walter on 2023/8/22.
//

import SwiftUI

struct BlinkingCursor: View {
    @State var isBlinking = false
    var body: some View {
        Rectangle().frame(width: 2, height: 16).foregroundColor(.textBase).opacity(isBlinking ? 1 : 0)
            .onAppear {
                Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in
                    withAnimation(.easeInOut(duration: 0.5)) {
                        isBlinking.toggle()
                    }
                }
            }
    }
}

#Preview {
    BlinkingCursor()
}
