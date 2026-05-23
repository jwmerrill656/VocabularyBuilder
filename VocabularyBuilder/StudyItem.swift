//
//  StudyItem.swift
//  LangbuiderTwo
//
//  Created by John Merrill on 5/8/26.
//

import Foundation

//struct StudyItem: Identifiable {
//    let id = UUID()
//    let source: String
//    let target: String
//    let transliteration: String
//    let partOfSpeech: String
//    let example: String
//}

//struct StudyItem: Identifiable {
//    let id = UUID()
//    let source: String
//    let target: String
//    let transliteration: String
//    let partOfSpeech: String
//    let example: String
////    let categories: [String]   // multiple categories per item
//}
struct StudyItem: Identifiable {
    let id = UUID()
    let source: String
    let target: String
    let transliteration: String
    let partOfSpeech: String
    let example: String

//    let primaryCategory: String
//    let extraCategories: [String]
}


struct CategoryItem: Identifiable {
    let id = UUID()
    let value: String
    let numValues: String
}
