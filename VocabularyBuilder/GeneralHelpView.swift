//
//  GeneralHelpView.swift
//  VocabularyBuilder
//
//  Created by John Merrill on 5/24/26.
//

import SwiftUI

struct HelpView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {

                    // Main heading
                    Text("General Information")
                        .font(.title2)
                        .fontWeight(.semibold)

                    // Body text (Markdown supported)
                    
                    Text("""
                    Welcome to the Help section. Here you can find general information about how to use the app.

                    **What you can do here:**
                    - Learn how tests are created
                    - Understand how naming works
                    - Discover where files are stored
                    - Get tips for organizing your content

                    If you have questions or need more details, this is the place to look.
                    """)
                    .font(.body)
                    .foregroundStyle(.primary)
                    .padding(.top, 4)

                    // Placeholder for future graphics
                    // (You can drop in an Image("yourGraphic") here later)
                }
                .padding()
            }
            .navigationTitle("Help")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

