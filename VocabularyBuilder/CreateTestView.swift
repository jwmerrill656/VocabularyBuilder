//
//  CreateTest2.swift
//  LangbuiderTwo
//
//  Created by John Merrill on 5/19/26.
//

import SwiftUI

let UserWordIndex:Int = 99999

struct CreateTestView: View {
    
    @Environment(\.dismiss) private var dismiss

    @State private var selectedTab = 0
    @State private var sourceItems: [WordItem] = WordItem.sampleData
    @State private var newTestItems: [WordItem] = []
    @State private var selectedItem: WordItem? = nil
    @State private var showingNewEntry = false
    @State private var showCancelConfirm = false
    @State private var newTestSaved = false
    @State private var searchText = ""
    @State private var currentMatchIndex = 0
  //  @State private var studyString: String = ""
   // @State private var testBeingNamed: NewTest?
    @State private var testBeingNamed: NewTest? = nil
    @State private var currentNewTest: NewTest?
    @State private var createError: RenameError?

    
    let wordItems: [WordItem] =
            currentQuizLanguage.sourceLanguageItem.keys.sorted().compactMap { key in
            guard let source = currentQuizLanguage.sourceLanguageItem[key],
                  let target = currentQuizLanguage.targetLanguageItem[key]
                else {
                return nil
            }

                let notes = currentQuizLanguage.extraLanguageItem[key]

            return WordItem(
                index: key,
                source: source,
                target: target,
                notes: notes,
                category: nil
            )
        }


    var body: some View {
        NavigationStack {
            VStack {
                Picker("Mode", selection: $selectedTab) {
                    Text("Source Items").tag(0)
                    Text("New Test").tag(1)
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                Divider()

                if selectedTab == 0 {
                    SourceListView(
                        sourceItems: wordItems,
                        newTestItems: $newTestItems,
                        searchText: $searchText,
                        currentMatchIndex: $currentMatchIndex
                    )
                    .searchable(text: $searchText)
                    .onSubmit(of: .search) {
                        NotificationCenter.default.post(name: .findNextMatch, object: nil)
                    }



                } else {
                    NewTestListView(
                        newTestItems: $newTestItems,
                        selectedItem: $selectedItem
                    )
                }
            }
            .navigationTitle("Create Test")
            .navigationBarTitleDisplayMode(.inline)
            .interactiveDismissDisabled(true)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        if newTestItems.isEmpty {
                            dismiss()
                        } else {
                            showCancelConfirm = true
                        }
                    }
                }

                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveTest()
                        if newTestSaved {
                            dismiss()
                        }
                    }
                    .disabled(newTestItems.isEmpty)
                }

                // Add new custom entry
                ToolbarItem(placement: .bottomBar) {
                    Button {
                        showingNewEntry = true
                    } label: {
                        Label("Add Custom Entry", systemImage: "plus.circle")
                    }
                }
            }
            
           
//            .sheet(item: $selectedItem) { item in
//                WordItemDetailView(item: item)
//            }
            .sheet(item: $selectedItem) { item in
                if item.index == UserWordIndex {
                    WordItemDetailView(item: item)
                } else {
                    DetailView(index: item.index)
                }
            }

            .sheet(isPresented: $showingNewEntry) {
                NewWordEntryView { newItem in
                    sourceItems.append(newItem)
                    newTestItems.append(newItem)
                }
            }
            
            .sheet(item: $testBeingNamed) { test in
                NameTestView(
                    newTestName: test.filename,
                    onSave: { newName in
                        makeNewTest(newName: newName)        // now in scope
                    }
                )
            }

            .confirmationDialog(
                "Discard changes?",
                isPresented: $showCancelConfirm
            ) {
                Button("Discard Changes", role: .destructive) {
                    dismiss()
                }
                Button("Keep Editing", role: .cancel) { }
            }
        }
    }

    func findNextMatchInSourceList() {
        // forward the event to the SourceListView logic
        NotificationCenter.default.post(name: .findNextMatch, object: nil)
    }
    
    func saveTest() {
        makeStudyList()
        currentNewTest = NewTest(filename: "myTest")
        testBeingNamed = currentNewTest
      
    }
    


    func makeStudyList() {
        
        let englishIndex: Int = LanguageUtility.findEnglishIndex(in: currentQuizLanguage.rawLanguageItem[0]!)
        // need to force English,  it is the only valid user test target for now
        
        studyString = currentQuizLanguage.sourceLanguage + ":\(currentQuizLanguage.sourceLanguagePosition):" + currentQuizLanguage.targetLanguage + ":\(englishIndex)" + ":usertest\n"
        //  var index:Int = 0
        var numItems:Int = 0
        
        
        let listSize = newTestItems.count
        
        for item in newTestItems {
            numItems += 1
            
            
            if item.index == UserWordIndex {
                studyString += "level:"
                studyString += item.source + ":"
                studyString += item.target + ":"
                studyString += "extra"
            }
            else {
                
                studyString += currentQuizLanguage.rawLanguageItem[item.index]!
                studyString += ":\(item.index)"
            }
            if numItems < listSize {
                studyString += "\n"
            }
            
        }
        
        
        
        // setup to save in file
        print (studyString)  // debug
        
        
 
        var directoryArray = [String]()
        directoryArray = LanguageUtility.directory()
        for test in directoryArray {
            print (test)
        }
    }
    



    
    func makeNewTest(newName: String ) {
        
 
        
        if newName != "" {
            LanguageUtility.saveFile(fileName: newName)
            

            LanguageUtility.performWrite(text: studyString)
         }
        if LanguageUtility.checkFileExists(fileName: newName) {
            LanguageUtility.saveFileTo(fileName: newName)
            dismiss()
        } else {
             createError = RenameError(message: "failed — could not create file.")
            
        }
    }

        
        
}
    

    
    


extension WordItem {
    static let sampleData: [WordItem] = [
        WordItem(index: 0,source: "こんにちは", target: "Hello", notes: "note", category: "general"),
        WordItem(index: 0,source: "ありがとう", target: "Thank you", notes: "note", category: "general"),
        WordItem(index: 0,source: "さようなら", target: "Goodbye", notes: "note", category: "general"),
        WordItem(index: 0,source: "犬", target: "Dog", notes: "note", category: "general"),
        WordItem(index: 0,source: "猫", target: "Cat", notes: "note", category: "general"),
        WordItem(index: 0,source: "水", target: "Water", notes: "note", category: "general"),
        WordItem(index: 0,source: "火", target: "Fire", notes: "note", category: "general"),
        WordItem(index: 0,source: "木", target: "Tree", notes: "note", category: "general"),
        WordItem(index: 0,source: "空", target: "Sky", notes: "note", category: "general"),
        WordItem(index: 0,source: "山", target: "Mountain", notes: "note", category: "general")
    ]
}



struct SourceListView: View {
    let sourceItems: [WordItem]
    @Binding var newTestItems: [WordItem]
    @Binding var searchText: String
    @Binding var currentMatchIndex: Int

    var body: some View {
        ScrollViewReader { proxy in
            List {
                ForEach(sourceItems) { item in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(item.source)
                            Text(item.target)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }

                        Spacer()

                        if newTestItems.contains(item) {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                        }
                    }
                    .contentShape(Rectangle())
                    .id(item.id)   // REQUIRED for scrollTo
                    .onTapGesture {
                        toggle(item)
                    }
                }
            }
            .onReceive(NotificationCenter.default.publisher(for: .findNextMatch)) { _ in
                findNextMatch(using: proxy)
            }
            .onSubmit(of: .search) {
                findNextMatch(using: proxy)
            }
            .onChange(of: searchText) { _ in
                currentMatchIndex = 0   // reset when user types
            }
        }
    }

    private func toggle(_ item: WordItem) {
        if let index = newTestItems.firstIndex(of: item) {
            newTestItems.remove(at: index)
        } else {
            newTestItems.append(item)
        }
    }

    private func findNextMatch(using proxy: ScrollViewProxy) {
        let matches = sourceItems.enumerated().filter { index, item in
            item.source.localizedCaseInsensitiveContains(searchText) ||
            item.target.localizedCaseInsensitiveContains(searchText)
        }

        guard !matches.isEmpty else { return }

        if currentMatchIndex >= matches.count {
            currentMatchIndex = 0
        }

        let match = matches[currentMatchIndex]
        currentMatchIndex += 1

        withAnimation {
            proxy.scrollTo(match.element.id, anchor: .center)
        }
    }


}

extension Notification.Name {
    static let findNextMatch = Notification.Name("findNextMatch")
}









struct NewTestListView: View {
    @Binding var newTestItems: [WordItem]
    @Binding var selectedItem: WordItem?
 //   @State private var testBeingNamed: newTest?
    
    var body: some View {
        List {
            if newTestItems.isEmpty {
                Text("No items added yet.")
                    .foregroundColor(.secondary)
            } else {
                ForEach(newTestItems) { item in
                    VStack(alignment: .leading) {
                        Text(item.source)
                        Text(item.target)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        selectedItem = item
                    }
                }
                .onDelete { indexSet in
                    newTestItems.remove(atOffsets: indexSet)
                }
            }
        }
        
//        .sheet(testBeingNamed) { test in
//            NameTestView(test: test) 
//      }
    }
}


struct WordItem: Identifiable, Hashable {
    let id = UUID()
    let index: Int
    let source: String
    let target: String
    let notes: String?        // optional extra info
    let category: String?
 //   let transliteration: String? // optional grouping
}



// MARK: - Detail Sheet Placeholder

struct WordItemDetailView: View {
    let item: WordItem

    var body: some View {
        NavigationStack {
            Form {
                Section("Source") {
                    Text(item.source)
                }
                Section("Target") {
                    Text(item.target)
                }
                if let notes = item.notes {
                    Section("Notes") {
                        Text(notes)
                    }
                }
                if let category = item.category {
                    Section("Category") {
                        Text(category)
                    }
                }
            }
            .navigationTitle("Details")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

// MARK: - Add Custom Entry Placeholder

//struct newTest: Identifiable, Hashable {
//    var id: String { filename }   // filename is unique and stable
//    let name: String
//    let filename: String
//}


struct NewTest: Identifiable, Hashable {
    var id: String { filename }   // filename is unique and stable
    let filename: String
}

var studyString: String = ""
//struct studyString: Identifiable {
//    let id = UUID()
//    let contents: String
//}


struct NewWordEntryView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var index = 0
    @State private var source = ""
    @State private var target = ""
    @State private var notes = ""
    @State private var category = ""

    let onSave: (WordItem) -> Void

    var body: some View {
        NavigationStack {
            Form {
                TextField("Source", text: $source)
                TextField("Target", text: $target)
                TextField("Notes", text: $notes)
                TextField("Category", text: $category)
            }
            .navigationTitle("New Entry")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let item = WordItem(
                            index: UserWordIndex,
                            source: source,
                            target: target,
                            notes: notes.isEmpty ? nil : notes,
                            category: category.isEmpty ? nil : category
                        )
                        onSave(item)
                        dismiss()
                    }
                    .disabled(source.isEmpty || target.isEmpty)
                }
            }
        }
    }
}



struct NameTestView: View {
    @Environment(\.dismiss) private var dismiss
    @State var newTestName: String
    let onSave: (String) -> Void
    
     
    var body: some View {
        NavigationStack {
            Form {
                TextField("New name", text: $newTestName)
            }
            .navigationTitle("New Test")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onSave(newTestName)   // call parent function
 //                       makeNewTest(newName: newName)
                        dismiss()
                    }
                }
            }
        }
    }
    
    
    
}



