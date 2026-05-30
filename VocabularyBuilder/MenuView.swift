//
//  MenuView.swift
//  LangbuiderTwo
//
//  Created by John Merrill on 5/9/26.
//

import SwiftUI



struct MenuView: View {
    @State private var showSettings = false
    @State private var showHelp = false
    @State private var showFullHelp = false
    
    var body: some View {
        VStack(spacing: 24) {

            HStack(spacing: 32) {
                Button {
                    showSettings = true
                } label: {
                    Image(systemName: "gearshape")
                        .imageScale(.large)
                        .font(.title2)
                }

                Button {
                    showFullHelp = true
                } label: {
                    Image(systemName: "questionmark.circle")
                        .font(.system(.title))
                }

                Button {
                    // action 3
                } label: {
                    Image(systemName: "text.badge.checkmark")
                        .font(.system(.title))
                }
                Button {
                    showHelp = true
                } label: {
                    Image(systemName: "questionmark.circle")
                        .font(.system(.title2))
                }

            }
            .padding(.top, 20)

            Spacer()
        }
        .padding()
        .sheet(isPresented: $showSettings) {
            SettingsView(
                deleteScores: {
                    Task { @MainActor in
                        LanguageUtility.deleteScores()
                    }
                },
                showMarkedEntries: {
                    Task { @MainActor in
                        LanguageUtility.showMarkedEntries()
                    }
                },
                deleteMarkedEntries: {
                    Task { @MainActor in
                        LanguageUtility.deleteMarkedEntries()
                    }
                }
            )
        }
        .sheet(isPresented: $showHelp) {
            HelpView()
        }
        .sheet(isPresented: $showFullHelp) {
            HelpHomeView()
        }
    }
    


}


#Preview {
    MenuView()
}
