//
//  UserTestView.swift
//  LangbuiderTwo
//
//  Created by John Merrill on 5/18/26.
//

import SwiftUI




struct UserTestsView: View {
    @Binding var isPresented: Bool
    @Binding var didReturn: Bool
    @Binding var returnedString: String
    
    
    
    
    static let sampleTests: [UserTest] = [
        UserTest(name: "Japan 1 random", filename: "japan1.txt"),
        UserTest(name: "hiros room", filename: "hiros_room.txt"),
        UserTest(name: "jlpt4-jlpt5", filename: "jlpt4_5.txt")
    ]
    
    @State private var tests: [UserTest] = sampleTests
    @State private var showShareSheet = false
    @State private var showImporter = false
   // @State private var fileToShare: URL?
    @State private var activeSheet: ActiveSheet?
    @State private var exportURL: URL?


    enum ActiveSheet: Identifiable {
        case export(URL)
        case importPicker(UUID)

        var id: UUID {
            switch self {
            case .export: return UUID()
            case .importPicker(let id): return id
            }
        }
    }



    
    
 //   @State private var activeSheet: ActiveSheet?

    
    @State private var showingCreate = false
    @State private var editingTest: UserTest?
    @State private var testToDelete: UserTest?
    @State private var testBeingRenamed: UserTest?
    @State private var renameError: RenameError?
    @State private var showingModifyError: Bool = false
    @State private var modifyErrorMessage: String = ""
    @State private var testToModify: UserTest?
    @EnvironmentObject var vm: StudyVM


    
    var body: some View {
        NavigationStack {
            List {
                ForEach(tests) { test in
                    NavigationLink(value: test.filename) {
                        Text(test.name)
                    }
                    
                    .onTapGesture {
                        runTest(test)
                        didReturn = true
                        returnedString = test.name
                        isPresented = false   // pops back to parent
                    }


                    .swipeActions(edge: .leading) {
                        
                        Button("Edit") {
                            testBeingRenamed = test
                        }
                        .tint(.blue)

                        Button("Modify") {
                            handleModify(test)
                        }
                        .tint(.orange)

                        
                        Button("Export") {
                            exportTest(test)
                        }
                        .tint(.green)

                    }
                    .swipeActions(edge: .trailing) {
                        Button("Delete", role: .destructive) {
                            testToDelete = test
                        }
                        .tint(.red)
                    }
                    
                }
            }
            .onAppear {
                returnedString = ""
                let filenames = LanguageUtility.directory()
                print (filenames)
                
                tests = filenames.map { filename in
                    UserTest(
                        name: filename.replacingOccurrences(of: ".txt", with: ""),
                        filename: filename
                    )
                }
            }
            
           // .navigationTitle("User Tests")

            .sheet(item: $testBeingRenamed) { test in
                RenameTestView(test: test) { newName in
                    renameTest(test, to: newName)
                }
            }

            .sheet(isPresented: $showingCreate, onDismiss: {
                reloadTests()
            }) {
                CreateTestView()
                    .interactiveDismissDisabled(true)
            }

            .sheet(item: $activeSheet) { sheet in
                switch sheet {
                case .export(let url):
                    ShareSheet(items: [url])



                case .importPicker:
                    DocumentPicker { importedURL in
                        handleImportedFile(importedURL)
                    }
                }
            }
            .sheet(item: $testToModify) { test in
                Text("Modify screen for \(test.filename) coming soon")
                    .font(.title)
            }


            .alert(item: $renameError) { error in
                Alert(
                    title: Text("Error"),
                    message: Text(error.message),
                    dismissButton: .default(Text("OK"))
                )
            }

            .alert("Cannot Modify", isPresented: $showingModifyError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(modifyErrorMessage)
            }


            
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Import") {
                        activeSheet = .importPicker(UUID())
                    }
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        if currentQuizLanguage.bUserTest {
                            if currentQuizLanguage.quizFile != "" {
                                loadQuiz()
                                vm.selectedLevels.removeAll()
                                vm.selectedLevels.insert("All Categories")
                                vm.NumEntries = currentQuizLanguage.sourceLanguageItem.count
                            }
                        }
                        showingCreate = true
                    } label: {
                        Label("Create Test", systemImage: "plus")
                    }
                }
            }

            .confirmationDialog(
                "Delete this test?",
                isPresented: Binding(
                    get: { testToDelete != nil },
                    set: { if !$0 { testToDelete = nil } }
                ),
                presenting: testToDelete
            ) { test in
                Button("Delete", role: .destructive) {
                    delete(test)
                }
            } message: { test in
                Text("Are you sure you want to delete “\(test.name)”? This cannot be undone.")
            }
        }
    }
    
    func delete(_ test: UserTest) {
        LanguageUtility.saveFile(fileName: test.filename)
        LanguageUtility.performDelete()
        tests.removeAll { $0.id == test.id }
        
    }
    
    func exportTest(_ test: UserTest) {
        let manager = FileManager.default
        let documents = manager.urls(for: .documentDirectory, in: .userDomainMask)
        let docURL = documents.first!

        let url = docURL.appendingPathComponent(test.filename + ".txt")
      //  let url = docURL.appendingPathComponent(test.filename)
        
        if FileManager.default.fileExists(atPath: url.path) {

            print("File is found:", url)
            activeSheet = .export(url)

        } else {
            print("File not found:", url)
        }
    }



    
    func handleImportedFile(_ url: URL) {
        let manager = FileManager.default
        let documents = manager.urls(for: .documentDirectory, in: .userDomainMask)
        let docURL = documents.first!

        do {
            let destination = docURL.appendingPathComponent(url.lastPathComponent)
            
//            guard isValidTestFile(url) else {
//                print("Invalid test file:", url.lastPathComponent)
//                return
            
            try FileManager.default.copyItem(at: url, to: destination)

            // 1. Build the new test
            let filename = destination.lastPathComponent
            let name = filename.replacingOccurrences(of: ".txt", with: "")
            let newTest = UserTest(name: name, filename: filename)

            // 2. Append to the list
            tests.append(newTest)

            // 3. Dismiss the sheet
            activeSheet = nil

        } catch {
            print("Import failed:", error)
        }
    }

    
    
    
    func isValidTestFile(_ url: URL) -> Bool {
        do {
            let contents = try String(contentsOf: url, encoding: .utf8)

            // Example rules — replace with your real ones later
            if contents.isEmpty { return false }
            if !contents.contains(":") { return false }   // maybe your format uses key:value
            if contents.count < 10 { return false }       // too small to be real

            return true
        } catch {
            print("Validation failed:", error)
            return false
        }
    }

    
    func handleModify(_ test: UserTest) {
        if  checkforUserTest(testName: test.filename) {
            // Good test — prepare to send to CreateTestView later
            testToModify = test
            // For now, just print or set a flag
            print("Ready to modify:", test.filename)
        } else {
            // Not modifiable — show error
            modifyErrorMessage = "This test cannot be modified."
            showingModifyError = true
        }
    }
    
    
    func renameTest(_ test: UserTest, to newName: String) {
       
        
        if LanguageUtility.checkFileExists(fileName: test.filename) {
            LanguageUtility.saveFileTo(fileName: newName)
            if LanguageUtility.moveFile() {
                reloadTests()
            } else {
                renameError = RenameError(message: "Rename failed — could not move file.")
            }
        } else {
            renameError = RenameError(message: "Rename failed — original file not found.")
        }
    }

    func reloadTests() {
        let filenames = LanguageUtility.directory()
        tests = filenames.map { filename in
            UserTest(
                name: filename.components(separatedBy: ".").first ?? filename,
                filename: filename
            )
        }
    }

    


  



    // Let's see if this thing gets committed
    
    
    
    
    
    struct ShareSheet: UIViewControllerRepresentable {
        let items: [Any]

        func makeUIViewController(context: Context) -> UIActivityViewController {
            UIActivityViewController(activityItems: items, applicationActivities: nil)
        }

        func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
    }

    func loadQuiz() {
        var indexFile:String?
     //   currentQuizLanguage.sourceLanguage = currentQuizLanguage.orgSourceLanguage
      //  currentQuizLanguage.targetLanguage = currentQuizLanguage.orgTargetLanguage
        
        let bundle = Bundle.main
        let filePath = bundle.path(forResource: "Languages//index", ofType: "txt")
        
        let manager = FileManager.default
        if let data = manager.contents(atPath: filePath!) {
            indexFile = String(data: data, encoding: .utf8)
        }
        loadLanguageFile(indexFile: indexFile!)
        
    }
    
    
    
    func runTest(_ test: UserTest) {
        currentQuizLanguage.bUserTest = true
        //print (directoryArray[row])
        LanguageUtility.saveFile(fileName: test.filename)
        let content = LanguageUtility.performRead()
        print ( content!)
        setupStudyList(studyFile: content!)
        currentQuizLanguage.testName = test.filename
        
    }
    
    func setupStudyList(studyFile: String) {
        
        var snippet:String = ""
        
        currentQuizLanguage.sourceLanguage = ""
        currentQuizLanguage.sourceLanguagePosition = -1
        currentQuizLanguage.targetLanguage = ""
        currentQuizLanguage.targetLanguagePosition = -1
        
        
        var index:Int = 0
        for char in studyFile{
            
            
            
            if char == ":"  || char == "\n" {
                if snippet == "level" {
                    // this is for the special files
                } else if currentQuizLanguage.sourceLanguage == "" {
                    currentQuizLanguage.sourceLanguage = snippet
                } else if currentQuizLanguage.sourceLanguagePosition == -1 {
                    currentQuizLanguage.sourceLanguagePosition = Int(snippet) ?? 1
                } else if currentQuizLanguage.targetLanguage == "" {
                    currentQuizLanguage.targetLanguage = snippet
                } else if currentQuizLanguage.targetLanguagePosition == -1 {
                    currentQuizLanguage.targetLanguagePosition = Int(snippet) ?? 2
                }
                if char == "\n" {
                    break
                }
                snippet = ""
                index += 1
                continue
                
            }
            index += 1
            snippet.append(char)
        }
        
        var langFile: String
        
        
        if let lineIndex = studyFile.firstIndex(of: "\n") {
            
            langFile = String(studyFile.suffix(from: lineIndex))
            langFile.remove(at: langFile.startIndex)
            currentQuizLanguage.bInvalidQuiz = false
            currentQuizLanguage.selectedItems.removeAll()
            prepareQuiz(languageFile: langFile)
        }
        
        
    }
    
 


    
    
    func checkforUserTest(testName: String) -> Bool {
        LanguageUtility.saveFile(fileName: testName)
        let content = LanguageUtility.performRead()
        var snippet:String = ""
        for char in content!{
            if char == ":" {
                snippet = ""
            } else if char == "\n" {
                if snippet == "usertest" {
                    return true
                } else {
                    return false
                }
                
            } else {
                snippet.append(char)
            }
        }
        return false
    }
    
//    @State private var showShareSheet = false
//    @State private var fileToShare: URL?
//    
//    Button("Export Test File") {
//        fileToShare = urlToYourFile
//        showShareSheet = true
//    }
//    .sheet(isPresented: $showShareSheet) {
//        ShareSheet(items: [fileToShare!])
//    }
//
//    
//    @State private var showImporter = false
//
//    Button("Import Test File") {
//        showImporter = true
//    }
//    .sheet(isPresented: $showImporter) {
//        DocumentPicker { importedURL in
//            handleImportedFile(importedURL)
//        }
//    }

    
}


extension URL: Identifiable {
    public var id: String { self.absoluteString }
}

struct UserTest: Identifiable, Hashable {
    var id: String { filename }   // filename is unique and stable
    let name: String
    let filename: String
}


struct RenameError: Identifiable {
    let id = UUID()
    let message: String
}




struct RenameTestView: View {
    let test: UserTest
    var onRename: (String) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var newName: String

    init(test: UserTest, onRename: @escaping (String) -> Void) {
        self.test = test
        self.onRename = onRename
        _newName = State(initialValue: test.name)
    }

    var body: some View {
        NavigationStack {
            Form {
                TextField("New name", text: $newName)
            }
            .navigationTitle("Rename Test")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        onRename(newName)
                        dismiss()
                    }
                }
            }
        }
    }
}


