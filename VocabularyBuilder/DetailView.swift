//
//  DetailView.swift
//  LangbuiderTwo
//
//  Created by John Merrill on 5/14/26.
//

import SwiftUI

struct DetailView: View {
    let index: Int

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                
                
                
                // Source word
                let Source :String = LanguageUtility.publishWordVerbose(outString: currentQuizLanguage.sourceLanguageItem[index]!)
                
                    Text(Source)
                        .font(.largeTitle)
                        .bold()
                
                
//                 if let source = currentQuizLanguage.sourceLanguageItem[index] {
//                            Text(source)
//                                .font(.largeTitle)
//                                .bold()
//                        }

    //                    // Target word
            let target :String = LanguageUtility.publishWordVerbose(outString: currentQuizLanguage.targetLanguageItem[index]!)
            
 
                Text(target)
                    .font(.title2)
                    .foregroundColor(.secondary)
               

                Divider()

                // Transliteration (optional)
                if let trans = currentQuizLanguage.transLit2Item[index],
                   !trans.isEmpty {
                    if currentQuizLanguage.sourceLanguage == "Japanese" {
                        Text("Hiragana")
                            .font(.headline)
                    } else {
                        Text("Transliteration 2")
                            .font(.headline)
                    }
                    Text(trans)
                }
                
                // Transliteration (optional)
                if let trans = currentQuizLanguage.transLitItem[index],
                   !trans.isEmpty {
                    Text("Transliteration")
                        .font(.headline)
                    Text(trans)
                }

                // Extra info (optional)
                if let extra = currentQuizLanguage.extraLanguageItem[index],
                   !extra.isEmpty {
                    Text("Notes")
                        .font(.headline)
                    Text(extra)
                }
                Spacer()
                Spacer()
                Spacer()
                // raw string
                if let raw = currentQuizLanguage.rawLanguageItem[index],
                   !raw.isEmpty {
                    Text("raw data")
                        .font(.headline)
                    Text(raw)
                }

                Spacer()
            }
            .padding()
        }
        .presentationDetents([.medium, .large])
    }
}


#Preview {
    DetailView(index: 10)
}
