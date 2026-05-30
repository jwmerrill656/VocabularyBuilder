//
//  DetailedHelpView.swift
//  VocabularyBuilder
//
//  Created by John Merrill on 5/24/26.
//
import SwiftUI

enum HelpTopic: String, CaseIterable, Identifiable {
    case writtenQuiz = "Written Quiz"
    case multipleChoice = "Multiple Choice"
    case matchingQuiz = "Matching Quiz"
    case levelsAndCategories = "Test Levels and Categories"
    case userTests = "User Tests"
    case userTestCreation = "User Test Creation"
    case testScoring = "Test Scoring"

    var id: String { rawValue }

    var text: String {
        switch self {
        case .writtenQuiz:
            return """
            Explain how written quizzes work...
            """
        case .multipleChoice:
            return """
            Explain how multiple choice quizzes work...
            """
        case .matchingQuiz:
            return """
            Explain how matching quizzes work...
            """
        case .levelsAndCategories:
            return """
            Explain levels and categories...
            """
        case .userTests:
            return """
            Explain user tests...
            """
        case .userTestCreation:
            return """
            Explain user test creation...
            """
        case .testScoring:
            return """
            Explain test scoring...
            """
        }
    }
}






struct HelpHomeView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section("General Help") {
                    NavigationLink("Overview") {
                        HelpDetailView(
                            title: "General Overview",
                            text: loadFile(named: "mainhelp")
//                            text: """
//                            This app helps you create, manage, and run language tests.
//
//                            It supports:
//                            - Written quizzes
//                            - Multiple choice quizzes
//                            - Matching quizzes
//                            - User-created tests
//                            - Test levels and categories
//                            - Scoring and progress tracking
//
//                            Use this section to understand the overall concept and workflow.
//                            """
                        )
                    }
                }

                Section("Quiz Types") {
                    NavigationLink("Written Quiz") {
                        HelpDetailView(
                            title: "Written Quiz",
                            text: loadFile(named: "writtenhelp")
                        )
                    }

                    NavigationLink("Multiple Choice") {
                        HelpDetailView(
                            title: "Multiple Choice",
                            text: loadFile(named: "choicehelp")
                        )
                    }

                    NavigationLink("Matching Quiz") {
                        HelpDetailView(
                            title: "Matching Quiz",
                            text: loadFile(named: "matchinghelp")
                        )
                    }
                }

                Section("Test Structure") {
                    NavigationLink("Test Levels and Categories") {
                        HelpDetailView(
                            title: "Test Levels and Categories",
                            text: "Explain levels, categories, and how they affect quizzes..."
                        )
                    }
                }

                Section("User Tests") {
                    NavigationLink("User Tests") {
                        HelpDetailView(
                            title: "User Tests",
                            text: "Explain what user tests are and how they work..."
                        )
                    }

                    NavigationLink("User Test Creation") {
                        HelpDetailView(
                            title: "User Test Creation",
                            text: "Explain how to create user tests..."
                        )
                    }
                }

                Section("Scoring") {
                    NavigationLink("Test Scoring") {
                        HelpDetailView(
                            title: "Test Scoring",
                            text: "Explain how scoring works..."
                        )
                    }
                }
            }
            .navigationTitle("Help")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
    func loadFile(named name: String) -> String {
        guard let url = Bundle.main.url(forResource: name, withExtension: "txt"),
              let contents = try? String(contentsOf: url) else {
            return "File not found."
        }
        return contents
    }

}


// This for calling by topic from the different screens

//NavigationLink("Multiple Choice") {
//    HelpDetailView(topic: .multipleChoice)
//}
//
//
//.sheet(isPresented: $showingHelp) {
//    HelpDetailView(topic: .multipleChoice)
//}




//struct HelpDetailView: View {
//    let topic: HelpTopic
//
//    var body: some View {
//        ScrollView {
//            VStack(alignment: .leading, spacing: 16) {
//
//                Text(topic.rawValue)
//                    .font(.title2)
//                    .fontWeight(.semibold)
//
//                Text(topic.text)
//                    .font(.body)
//                    .padding(.top, 4)
//            }
//            .padding()
//        }
//        .navigationTitle(topic.rawValue)
//        .navigationBarTitleDisplayMode(.inline)
//    }
//}


struct HelpDetailView: View {
    let title: String
    let text: String

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {

                Text(title)
                    .font(.title2)
                    .fontWeight(.semibold)

                Text(text)
                    .font(.body)
                    .padding(.top, 4)
            }
            .padding()
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
