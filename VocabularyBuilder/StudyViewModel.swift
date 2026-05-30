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

//class StudyVM: ObservableObject {
//
//    @Published var selectedLevels: Set<String> = []
//    @Published var filteredItems: [StudyItem] = []
//    @Published var NumEntries: Int
//
//    init() {
//        NumEntries = 0
//    }
//
//    // MARK: - Use the full dictionary (no filtering)
//    func useFullDictionary() {
//        selectedLevels.removeAll()
//        applyFilter()
//    }
//
//    // MARK: - Select all levels explicitly
//    func selectAllLevels(_ allLevels: [String]) {
//        selectedLevels = Set(allLevels)
//        applyFilter()
//    }
//
//    // MARK: - Rebuild filteredItems based on selectedLevels
//    func applyFilter() {
//        // If nothing is selected → use everything
//        if selectedLevels.isEmpty {
//            filteredItems = allStudyItems()   // however you load the full list
//        } else {
//            filteredItems = allStudyItems().filter { item in
//                selectedLevels.contains(item.level)
//            }
//        }
//
//        NumEntries = filteredItems.count
//    }
//
//    // MARK: - Placeholder for your full dictionary source
//    func allStudyItems() -> [StudyItem] {
//        // You already have this logic somewhere — this is just a placeholder
//        return []
//    }
//}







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





