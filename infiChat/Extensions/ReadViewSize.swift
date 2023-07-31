//
//  ViewReadSize.swift
//  infiChat
//
//  Created by Walter on 2023/7/31.
//

import SwiftUI
extension View {
    @ViewBuilder
    func readSize(onChange: @escaping (CGSize) -> Void) -> some View {
        background(
            GeometryReader { geometry in
                Color.clear
                    .onAppear {
                        onChange(geometry.size)
                    }
                    .onChange(of: geometry.size) { newSize in
                        onChange(newSize)
                    }
            }
        )
    }
}
