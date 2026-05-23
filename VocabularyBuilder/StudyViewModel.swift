//
//  StudyViewModel.swift
//  LangbuiderTwo
//
//  Created by John Merrill on 5/7/26.
//
import SwiftUI
import Combine

import Observation

class StudyViewModel: ObservableObject {
    @Published var items: [StudyItem] = []
    
    @Published var showTarget: Bool = false
    
    init() {
        // loadItems()
    }
    func loadItems(_ newItems: [StudyItem]) {
        items = newItems
    }
    
}

class CategoryViewModel: ObservableObject {
    @Published var items: [CategoryItem] = []
    
        
    init() {
        // loadItems()
    }
    func loadItems(_ newItems: [CategoryItem]) {
        items = newItems
    }
    
}


class StudyVM: ObservableObject {

    @Published var selectedLevels: Set<String> = []
    @Published var filteredItems: [StudyItem] = []
    @Published var NumEntries: Int

    init() {
        NumEntries = 0
    }
//    func updateFilteredItems() {
//        filteredItems = buildFilteredStudyItems(for: selectedLevels)
//    }
}


//class StudyViewModel: ObservableObject {
//    @Published var items: [StudyItem] = []

//    var allCategories: [String] {
//        let cats = items.flatMap { $0.categories }
//        return Array(Set(cats)).sorted()
//    }

//    func items(matching selected: Set<String>) -> [StudyItem] {
//        guard !selected.isEmpty else { return items }
//        return items.filter { item in
//            !selected.isDisjoint(with: item.categories)
//        }
//    }
//}





