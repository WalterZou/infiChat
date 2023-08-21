//
//  UniSheet.swift
//  infiChat
//
//  Created by Walter on 2023/8/16.
//

import PopupView
import SwiftUI

public extension View {
    func uniSheet<Content: View>(
        isPresented: Binding<Bool>,
        @ViewBuilder content: @escaping () -> Content,
        customize: @escaping (Popup<Content>.PopupParameters) -> Popup<Content>.PopupParameters
    ) -> some View {
        #if os(iOS)
        self.sheet(isPresented: isPresented) {
            content()
        }
        #elseif os(macOS)
        self.popup(isPresented: isPresented) {
            content()
        } customize: { parameters in
            customize(parameters)
        }
        #endif
    }
}

extension AnyView: Identifiable {
    public var id: UUID { UUID() }
}
