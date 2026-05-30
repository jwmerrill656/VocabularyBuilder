//
//  SettingsView.swift
//  LangbuiderTwo
//
//  Created by John Merrill on 5/19/26.
//

import SwiftUI


struct SettingsView: View {

    // MARK: - State
    @State private var defaultLanguage: String
    @State private var randomTestSize: Int
    @State private var bPhonetic: Bool
    @State private var bNoVowelMarks: Bool
    @State private var bVerbose: Bool
    @State private var bKana: Bool
    @State private var bRandom: Bool
    @Environment(\.dismiss) private var dismiss


    // MARK: - Callbacks
    let deleteScores: () -> Void
    let showMarkedEntries: () -> Void
    let deleteMarkedEntries: () -> Void

    // MARK: - Init
    init(
        deleteScores: @escaping () -> Void,
        showMarkedEntries: @escaping () -> Void,
        deleteMarkedEntries: @escaping () -> Void
    ) {
        self.deleteScores = deleteScores
        self.showMarkedEntries = showMarkedEntries
        self.deleteMarkedEntries = deleteMarkedEntries

        // Initialize @State using the underscore form
        _defaultLanguage = State(initialValue: currentQuizLanguage.defaultLanguage)
        _randomTestSize = State(initialValue: currentQuizLanguage.randomTestSize)
        _bPhonetic = State(initialValue: currentQuizLanguage.bPhonetic)
        _bNoVowelMarks = State(initialValue: currentQuizLanguage.bNoVowelMarks)
        _bVerbose = State(initialValue: currentQuizLanguage.bVerbose)
        _bKana = State(initialValue: currentQuizLanguage.bKana)
        _bRandom = State(initialValue: currentQuiz.bRandomOn)
    }

    // MARK: - Body
    var body: some View {
        NavigationView {
            Form {

                // MARK: - General Settings
                Section("General Settings") {

                    HStack {
                        Text("Default Language")
                        Spacer()
                        TextField("", text: $defaultLanguage)
                            .multilineTextAlignment(.trailing)
                    }

                    HStack {
                        Text("Random Test Size")
                        Spacer()
                        TextField("", value: $randomTestSize, format: .number)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                    }

                    Toggle("Random On/Off", isOn: $bRandom)
                }

                // MARK: - Phonetic / Display Settings
                Section("Phonetic / Display Settings") {
                    Toggle("Show Phonetic", isOn: $bPhonetic)
                    Toggle("Ignore Vowel Marks (Diacritics)", isOn: $bNoVowelMarks)
                    Toggle("Show Verbose Entry", isOn: $bVerbose)
                    Toggle("Show Kana", isOn: $bKana)
                }

                // MARK: - Maintenance
                Section("Maintenance") {
                    Button("Delete Scores") { deleteScores() }
                    Button("Show Marked Entries") { showMarkedEntries() }
                    Button("Delete Marked Entries") { deleteMarkedEntries() }
                }

                // MARK: - Save Button
                Section {
                    Button("Save Settings") {
                        // Update model
                        currentQuizLanguage.defaultLanguage = defaultLanguage
                        currentQuizLanguage.randomTestSize = randomTestSize
                        currentQuizLanguage.bPhonetic = bPhonetic
                        currentQuizLanguage.bNoVowelMarks = bNoVowelMarks
                        currentQuizLanguage.bVerbose = bVerbose
                        currentQuizLanguage.bKana = bKana
                        currentQuiz.bRandomOn = bRandom

                        // Persist to UserDefaults
                        UserDefaults.standard.set(defaultLanguage, forKey: "defaultLanguage")
                        UserDefaults.standard.set(randomTestSize, forKey: "randomTestSize")
                        UserDefaults.standard.set(bPhonetic, forKey: "bPhonetic")
                        UserDefaults.standard.set(bNoVowelMarks, forKey: "bNoVowelMarks")
                        UserDefaults.standard.set(bVerbose, forKey: "bVerbose")
                        UserDefaults.standard.set(bKana, forKey: "bKana")
                        UserDefaults.standard.set(bRandom, forKey: "bRandom")
                        
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()

                        dismiss()

                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

