//
//  ChatView.swift
//  infiChat
//
//  Created by Walter on 2023/6/16.
//
import PopupView
import SwiftUI

struct ChatView: View {
    @EnvironmentObject var appState: AppState

    var presentUniSheet: Binding<Bool> {
        Binding<Bool>(
            get: { appState.uniSheetView != nil },
            set: { isPresented in
                if !isPresented {
                    appState.uniSheetView = nil
                }
            }
        )
    }

    var hasAPIToken: Bool {
        !UserDefaults.standard.apiToken.isEmpty
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ZStack(alignment: .bottom) {
                    MessageList()
                    VStack {
                        CommandIndicator()
                        Spacer()
                    }
                    CommandActionPanel()
                }
                MessageEditor()
            }
            #if os(iOS)
            .sheet(item: $appState.uniSheetView) { uniSheetView in
                uniSheetView
            }
            #endif
            #if os(macOS)
            .popup(isPresented: presentUniSheet) {
                appState.uniSheetView
            } customize: { config in
                config
                    .type(.floater(verticalPadding: 0, horizontalPadding: 0, useSafeAreaInset: false))
                    .closeOnTap(false)
            }
            #endif
            .onAppear {
                guard !hasAPIToken else { return }
                appState.showSettingsSheet()
            }
        }
    }
}

struct ChatView_Previews: PreviewProvider {
    static var previews: some View {
        ChatView().environmentObject(AppState())
    }
}
