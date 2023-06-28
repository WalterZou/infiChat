//
//  LoadingSpinner.swift
//  infiChat
//
//  Created by Walter on 2023/6/28.
//

import Foundation
import SwiftUI

struct LoadingSpinner: View {
    @State private var dotCount = 1
    @State private var timer: Timer?

    var body: some View {
        HStack(spacing: 3) {
            ForEach(0 ..< dotCount, id: \.self) { _ in
                Circle()
                    .frame(width: 5, height: 5)
                    .foregroundColor(Color("MsgTextColor"))
            }
            Spacer()
        }
        .onAppear {
            self.startTimer()
        }
        .onDisappear {
            self.stopTimer()
        }
        .frame(width: 30, height: 16)
    }

    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in
            withAnimation {
                if dotCount < 3 {
                    dotCount += 1
                } else {
                    dotCount = 1
                }
            }
            print("scheduledTimer", dotCount)
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
}

struct LoadingSpinner_Previews: PreviewProvider {
    static var previews: some View {
        LoadingSpinner()
    }
}
