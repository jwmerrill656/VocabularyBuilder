//
//  SettingsView.swift
//  LangbuiderTwo
//
//  Created by John Merrill on 5/19/26.
//

import SwiftUI


struct SettingsView: View {
    //@Binding var currentQuizLanguage: Language
    @State private var defaultLanguage = currentQuizLanguage.defaultLanguage
    @State private var randomTestSize = currentQuizLanguage.randomTestSize
    @State private var bPhonetic = currentQuizLanguage.bPhonetic
    @State private var bNoVowelMarks = currentQuizLanguage.bNoVowelMarks
    @State private var bVerbose = currentQuizLanguage.bVerbose
    @State private var bKana = currentQuizLanguage.bKana
    @State private var bRandom = currentQuiz.bRandomOn


    let deleteScores: () -> Void
    let showMarkedEntries: () -> Void
    let deleteMarkedEntries: () -> Void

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
                        TextField(
                            "",
                            value: $randomTestSize,
                            format: .number
                        )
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
                    Button("Delete Scores") {
                        deleteScores()
                    }

                    Button("Show Marked Entries") {
                        showMarkedEntries()
                    }

                    Button("Delete Marked Entries") {
                        deleteMarkedEntries()
                    }
                    
                    // MARK: - Save Button
                    Section {
                        Button("Save Settings") {
                            currentQuizLanguage.defaultLanguage = defaultLanguage
                            currentQuizLanguage.randomTestSize = randomTestSize
                            currentQuizLanguage.bPhonetic = bPhonetic
                            currentQuizLanguage.bNoVowelMarks = bNoVowelMarks
                            currentQuizLanguage.bVerbose = bVerbose
                            currentQuizLanguage.bKana = bKana
                            currentQuiz.bRandomOn = bRandom
                        }
                    }
                    .onAppear {
                        // Load values from your global object
                        defaultLanguage = currentQuizLanguage.defaultLanguage
                        randomTestSize = currentQuizLanguage.randomTestSize
                        bPhonetic = currentQuizLanguage.bPhonetic
                        bNoVowelMarks = currentQuizLanguage.bNoVowelMarks
                        bVerbose = currentQuizLanguage.bVerbose
                        bKana = currentQuizLanguage.bKana
                        bRandom = currentQuiz.bRandomOn
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

