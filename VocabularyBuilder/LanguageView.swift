//
//  LanguageView.swift
//  LangbuiderTwo
//
//  Created by John Merrill on 5/5/26.
//

import SwiftUI


struct LanguageView: View {

    let myArray = ldLanguagePicks()
    @State var currentIndex = 0
    @Environment(\.dismiss) private var dismiss
    
    @State private var fromIndex = pickerSourceIndex
    @State private var toIndex = pickerTargetIndex

    @EnvironmentObject var studyVM: StudyViewModel
    
    var body: some View {
        VStack {
            HStack {
               // var selectedLanguage = ""

                let selectedLanguage = currentQuizLanguage.sourceLanguage + " to " + currentQuizLanguage.targetLanguage

                Text(selectedLanguage)
               // Text("Language Source")
               // Text("Language Target")
            }
            .padding()
            HStack {
               
                Picker("From", selection: $fromIndex) {
                    ForEach(myArray.indices, id: \.self) { i in
                        Text(myArray[i])
                    }
                }
                .pickerStyle(.navigationLink)
                .padding()

                Picker("To", selection: $toIndex) {
                    ForEach(myArray.indices, id: \.self) { i in
                        Text(myArray[i])
                    }
                }
                .pickerStyle(.navigationLink)
                .padding()
                
            }
            .padding(.vertical, 50)
            
            Button("OK") {
                let fromLanguage = myArray[fromIndex]
                let toLanguage = myArray[toIndex]

            //    ldLanguages(source: fromLanguage, target: toLanguage)
                let items = ldLanguages(source: fromLanguage, target: toLanguage)
                studyVM.items = items
                
  //              studyVM.loadItems(Cannot
  //              source: currentQuizLanguage.sourceLanguageItem,
  //              target: currentQuizLanguage.targetLanguageItem
                
                dismiss()
            }

            //.padding(50)

        }

    }
        
}


//if currentQuizLanguage.sourceLanguage != ""  && currentQuizLanguage.targetLanguage != ""  {
//    showQuizSelection.text = "Source : \(currentQuizLanguage.sourceLanguage)      Target: \(currentQuizLanguage.targetLanguage)"
//
//} else {
//    showQuizSelection.text = "No Language Selected"
//}
var pickerSourceIndex = 0
var pickerTargetIndex = 0

func ldLanguagePicks() ->[String] {
    var indexFile:String?
    currentQuizLanguage.sourceLanguagePosition = 1
    currentQuizLanguage.targetLanguagePosition = 2
    
    //    navigationItem.largeTitleDisplayMode = .never
    //  pickerTargets.delegate = self
    
    //    pickerTargets.dataSource = self
    
    sources = ["English"]
    
    targets = ["English"]
    
    let bundle = Bundle.main
    let filePath = bundle.path(forResource: "Languages//index", ofType: "txt")
    
    let manager = FileManager.default
    if let data = manager.contents(atPath: filePath!) {
        indexFile = String(data: data, encoding: .utf8)
    }
    
    
    
    
    
    var line:String = ""
    var snippet:String = ""
    //  var bFoundSource:Bool = false
    //  var bFoundTarget:Bool = false
    
    
    var lineNum:Int = 0
    
    for char in indexFile!{
        
        if char == "\n" {
            for i in 0...maxTargets {
                if let lineIndex = line.firstIndex(of: ":") {
                    snippet = String(line.prefix(upTo: lineIndex))
                    line = String(line.suffix(from: lineIndex))
                    line.removeFirst()
                    
                    if  snippet == "level" || snippet == "rom" || snippet == "extra" || i == 0 {
                        continue
                    }
                    
                    if !sources.contains(snippet) {
                        sources.append(snippet)
                    }
                    if !targets.contains(snippet) {
                        targets.append(snippet)
                    }
                } else {
                    if  line == "level" || line == "rom" || line == "extra" ||  i == 0 {
                        continue
                    }
                    
                    if !sources.contains(line) {
                        sources.append(line)
                    }
                    if !targets.contains(line) {
                        targets.append(line)
                    }
                }
                
                
            }
            line = ""
            lineNum += 1
            
        } else {
            line.append(char)
        }
        
    }
    
    
    if currentQuizLanguage.sourceLanguage != ""  && currentQuizLanguage.sourceLanguage != "none"{
        if let index = targets.firstIndex(of: currentQuizLanguage.sourceLanguage) {
       //     pickerTargets.selectRow(index, inComponent: 0, animated: false)
            pickerSourceIndex = index
        }
        if currentQuizLanguage.targetLanguage != "" {
            if let index = targets.firstIndex(of: currentQuizLanguage.targetLanguage) {
      //          pickerTargets.selectRow(index, inComponent: 1, animated: false)
                pickerTargetIndex = index
            }
        }
    } else if let index = targets.firstIndex(of: "English") {
     //   pickerTargets.selectRow(index, inComponent: 1, animated: false)
        pickerTargetIndex = index
    }
   
    return sources
}


//
//func numberOfComponents(in pickerView: UIPickerView) -> Int {
//    return 2
//}
//
//func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
// 
//    if component == 0 {
//        return sources.count
//    } else {
//        return targets.count
//    }
//    
//}
//
//func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
//    
//    if component == 0 {
//        return sources[row]
//    } else {
//        return targets[row]
//    }
//}




func ldLanguages(source: String, target: String) -> [StudyItem] {



//func ldLanguages(source: String, target: String) {
            var indexFile:String?
    currentQuizLanguage.sourceLanguage = source
    currentQuizLanguage.targetLanguage = target
    currentQuizLanguage.orgSourceLanguage = currentQuizLanguage.sourceLanguage
    currentQuizLanguage.orgTargetLanguage = currentQuizLanguage.targetLanguage
    
    print("Bundle identifier:", Bundle.main.bundleIdentifier ?? "nil")
    print("Bundle path:", Bundle.main.bundlePath)

    let resourcePath = Bundle.main.resourcePath!
    let contents = try! FileManager.default.contentsOfDirectory(atPath: resourcePath)
    print(contents)
    
    if let langPath = Bundle.main.path(forResource: "Languages", ofType: nil) {
        let files = try! FileManager.default.contentsOfDirectory(atPath: langPath)
        print("Languages folder contains:", files)
    } else {
        print("Languages folder NOT FOUND in bundle")
    }


    
    
//    if let url = Bundle.main.url(forResource: "index", withExtension: "txt", subdirectory: "Languages") {
//        if let data = try? Data(contentsOf: url) {
//            let indexFile = String(decoding: data, as: UTF8.self)
//            print(indexFile)
//        }
//    }

    
    
    let bundle = Bundle.main
    let filePath = bundle.path(forResource: "Languages//index", ofType: "txt")
    
    let manager = FileManager.default
    if let data = manager.contents(atPath: filePath!) {
        indexFile = String(data: data, encoding: .utf8)
    }
    
    LanguageUtility.createFolder(name: "scores")
    LanguageUtility.createFolder(name: "multiplechoice")
    LanguageUtility.createFolder(name: "matching")
    
    
    loadLanguageFile(indexFile: indexFile!)
    
    
    
  //  viewModel.update(with: newData)
    return buildStudyItems2()
   // buildStudyItems()
}

//func buildStudyItems2() -> [StudyItem] {
//    var items = [StudyItem]()
//    let indexes: [Int]
//        indexes = Array(0..<currentQuizLanguage.sourceLanguageItem.count)
//
//    for index in indexes.sorted() {
//        items.append(
//            StudyItem(
//                source: currentQuizLanguage.sourceLanguageItem[index] ?? "",
//                target: currentQuizLanguage.targetLanguageItem[index] ?? "",
//                transliteration: currentQuizLanguage.transLitItem[index] ?? "",
//                partOfSpeech: "",
//                example: currentQuizLanguage.extraLanguageItem[index] ?? "",
//                primaryCategory: currentQuizLanguage.levels[index],
//                extraCategories: [currentQuizLanguage.levels[index]]
//                
//                
//                /*, categories: [currentQuizLanguage.levels[index]]*/
//            )
//        )
//    }
//
//    return items
//}

func buildStudyItems2() -> [StudyItem] {
    var items = [StudyItem]()

    let count = currentQuizLanguage.sourceLanguageItem.count
    let indexes = Array(0..<count)

    for index in indexes {
        let source = currentQuizLanguage.sourceLanguageItem[index] ?? ""
        let target = currentQuizLanguage.targetLanguageItem[index] ?? ""
        let translit = currentQuizLanguage.transLitItem[index] ?? ""
        let example = currentQuizLanguage.extraLanguageItem[index] ?? ""

        // Primary category (your "level")
     //   let primary = currentQuizLanguage.levels[index] ?? ""

        // Extra categories — for now just duplicate primary
        // (you can expand this later when you add real extra levels)
      //  let extras = [primary]

        items.append(
            StudyItem(
                source: source,
                target: target,
                transliteration: translit,
                partOfSpeech: "",
                example: example,

            )
        )
    }

    return items
}


func parseLevels(_ raw: String?) -> [String] {
    guard let raw = raw, !raw.isEmpty else { return [] }
    return raw.split(separator: "|").map { $0.trimmingCharacters(in: .whitespaces) }
}


func buildFilteredStudyItems(for selectedLevels: Set<String>) -> [StudyItem] {
    var result = [StudyItem]()

    let count = currentQuizLanguage.sourceLanguageItem.count

    for index in 0..<count {

        let itemLevels = parseLevels(currentQuizLanguage.rawLevel[index])

        // Does this item belong to ANY selected level?
        if !selectedLevels.isDisjoint(with: itemLevels) {

            result.append(
                StudyItem(
                    source: currentQuizLanguage.sourceLanguageItem[index] ?? "",
                    target: currentQuizLanguage.targetLanguageItem[index] ?? "",
                    transliteration: currentQuizLanguage.transLitItem[index] ?? "",
                    partOfSpeech: "",
                    example: currentQuizLanguage.extraLanguageItem[index] ?? ""
                )
            )
        }
    }
    print("Selected levels:", selectedLevels)

    return result
}





enum StudyFilter {
    case all
    case missed
    case correct
}

func buildStudyItems(filter: StudyFilter) -> [StudyItem] {
    var items = [StudyItem]()
    let indexes: [Int]

    switch filter {
    case .all:
        if (currentQuiz.levelChoiceEntries.count == 0) {
            indexes = Array(0..<currentQuizLanguage.sourceLanguageItem.count)
        } else {
            indexes = Array(0..<currentQuiz.levelChoiceEntries.count)
        }

    case .missed:
        indexes = Array(currentQuiz.missedQuestions.values)

    case .correct:
        indexes = Array(currentQuiz.correctAnswers.values)
    }

    for index in indexes.sorted() {
        items.append(
            StudyItem(
                source: currentQuizLanguage.sourceLanguageItem[index] ?? "",
                target: currentQuizLanguage.targetLanguageItem[index] ?? "",
                transliteration: currentQuizLanguage.transLitItem[index] ?? "",
                partOfSpeech: "",
                example: currentQuizLanguage.extraLanguageItem[index] ?? "",

                
                
            )
        )
    }

    return items
}

func buildCategoryItems() -> [CategoryItem] {
    var items = [CategoryItem]()
    let indexes = Array(0..<currentQuizLanguage.levels.count)

    for index in indexes.sorted() {
        let level = currentQuizLanguage.levels[index]
        let numValue = currentQuizLanguage.levelStrings[level] ?? ""

        items.append(
            CategoryItem(
                value: level,
                numValues: numValue
            )
        )
    }

    return items
}

//let allStudyItems = buildStudyItems()
//
//
//class StudyVM: ObservableObject {
//    @Published var items: [StudyItem] = []
//
//    func filter(by selected: Set<String>) -> [StudyItem] {
//
//        // none selected = all items
//        if selected.isEmpty { return items }
//
//        return items.filter { item in
//            selected.contains(item.primaryCategory)
//            || item.extraCategories.contains(where: { selected.contains($0) })
//        }
//    }
//}


//let allItems = buildStudyItems()
//studyVM.items = allItems
//
//let filteredItems = studyVM.filter(by: selectedCategories)
//
//filteredItems: [StudyItem]
//
//
//struct QuizView: View {
//    let items: [StudyItem]
//    // ...
//}
//
//
//QuizView(items: filteredItems)
//
//
//
//let items: [StudyItem]
//
//
//func filter(by selected: Set<String>) -> [StudyItem] {
//    if selected.isEmpty { return items }
//
//    return items.filter { item in
//        selected.contains(item.primaryCategory)
//        || item.extraCategories.contains(where: { selected.contains($0) })
//    }
//}




//func buildCategoroyItems() -> [CategoryItem] {
//    var items = [CategoryItem]()
//    let indexes: [Int]
//        indexes = Array(0..<currentQuizLanguage.levels.count)
//
//    for index in indexes.sorted() {
//        items.append(
//            CategoryItem(
//                value: currentQuizLanguage.levels[index] ,
//                 numValues = currentQuizLanguage.levelStrings[currentQuizLanguage.levels[index]] ?? ""
//            )
//            )
//
//    }

//    return items
//}

//let missed = buildStudyItems(filter: .missed)



//func filterVocabularyList(StudyItem)-> Bool {
//    var index:Int = 1
//
//    
//
//    if  currentQuiz.bMarkedItems {
//        currentQuiz.keyIndex.removeAll()  // I need keyIndex because is is ordered
//        for value in currentQuizLanguage.markedItemList{
//            items.append(String(index) + "  " + value)
//            currentQuiz.keyIndex.append(index)
//            index += 1
//            
//        }
//        currentQuiz.bMarkedItems = false
//    } else if  currentQuiz.bMissedMode {
//        currentQuiz.keyIndex.removeAll()  // I need keyIndex because is is ordered
//        for (key , value) in currentQuiz.missedQuestions{
//            items.append(String(index) + "  " + LanguageUtility.publishWordVerbose(outString: currentQuizLanguage.sourceLanguageItem[value]!)
//                + "\n" +  LanguageUtility.publishWordVerbose(outString: currentQuizLanguage.targetLanguageItem[value]!))
//            
//            currentQuiz.keyIndex.append(currentQuiz.missedQuestions[key]!)
//            index += 1
//            
//        }
//    } else if  currentQuiz.bCorrectList {
//        currentQuiz.keyIndex.removeAll()  // I need keyIndex because is is ordered
//        for (key , value) in currentQuiz.correctAnswers {
//            items.append(String(index) + "  " + LanguageUtility.publishWordVerbose(outString: currentQuizLanguage.sourceLanguageItem[value]!)
//                + "\n" +  LanguageUtility.publishWordVerbose(outString: currentQuizLanguage.targetLanguageItem[value]!))
//            
//            currentQuiz.keyIndex.append(currentQuiz.correctAnswers[key]!)
//            index += 1
//            
//        }
//        
//    } else if  currentQuiz.bShowSavedList {
//        currentQuiz.keyIndex.removeAll()  // I need keyIndex because is is ordered
//
//       // let listSize = currentQuizLanguage.quizList.count
//        for key in currentQuizLanguage.quizList {
//            items.append(String(index) + "  " + LanguageUtility.publishWordVerbose(outString: currentQuizLanguage.sourceLanguageItem[key]!)
//                + "\n" +  LanguageUtility.publishWordVerbose(outString: currentQuizLanguage.targetLanguageItem[key]!))
//            
//            currentQuiz.keyIndex.append(key)
//            index += 1
//        }
//    } else  if currentQuizLanguage.bHasLevels && currentQuizLanguage.selectedItems.count > 0 {
//        currentQuiz.keyIndex.removeAll()  // I need keyIndex because is is ordered
//        for (key , value) in currentQuiz.levelChoiceEntries{
//            items.append(String(index) + "  " + LanguageUtility.publishWordVerbose(outString: currentQuizLanguage.sourceLanguageItem[value]!)
//                + "\n" +  LanguageUtility.publishWordVerbose(outString: currentQuizLanguage.targetLanguageItem[value]!))
//            
//            currentQuiz.keyIndex.append(currentQuiz.levelChoiceEntries[key]!)
//            index += 1
//            
//        }
//    } else {
//        for i in 0 ..< currentQuizLanguage.numEntries {
//            items.append(String(index) + "  " + LanguageUtility.publishWordVerbose(outString: currentQuizLanguage.sourceLanguageItem[i]!) + "\n" +
//                LanguageUtility.publishWordVerbose(outString: currentQuizLanguage.targetLanguageItem[i]!))
//            
//            index += 1
//            
//        }
//    }
//    
//    if items.count == 0 {
//        items!.append("No Values")
//    }
//    
//    
//    
//    
//    studyTable.dataSource = self
//    studyTable.delegate = self
//    
//}



var sources:[String]!
var targets:[String]!

let maxTargets = 10



func loadLanguageFile(indexFile: String) {
    
    //  quizStatus.text = ""
    
    var line:String = ""
    var snippet:String = ""
    var bFoundSource:Bool = false
    var bFoundTarget:Bool = false
    var bFoundTransLit:Bool = false
    var bFoundTransLit2:Bool = false
    currentQuizLanguage.extraPosition = 0
    currentQuizLanguage.levelStrings.removeAll()
    
    
    
    currentQuizLanguage.bHasLevels = false
    currentQuizLanguage.bExtras = false
    currentQuizLanguage.bInvalidQuiz = true
    var template:String = ""
    var lineNum:Int = 0
    
    
    for char in indexFile{
        bFoundSource = false
        bFoundTarget = false
        bFoundTransLit = false
        currentQuizLanguage.bHasLevels = false
        currentQuizLanguage.transLitPosition = 0
        currentQuizLanguage.transLitPosition2 = 0
        
        
        if char == "\n" {
            for i in 0...maxTargets {
                
                currentQuizLanguage.bExtras = false
                
                if let lineIndex = line.firstIndex(of: ":") {
                    snippet = String(line.prefix(upTo: lineIndex))
                    line = String(line.suffix(from: lineIndex))
                    line.removeFirst()
                    
                    if i == 0 {
                        currentQuizLanguage.quizFile = snippet
                    }
                    if snippet == "level" {
                        currentQuizLanguage.bHasLevels = true
                        currentQuizLanguage.levelPosition = i - 1
                    }
                    if snippet == currentQuizLanguage.sourceLanguage {
                        bFoundSource = true
                        currentQuizLanguage.sourceLanguagePosition = i - 1
                    }
                    if snippet == currentQuizLanguage.targetLanguage   {
                        bFoundTarget = true
                        currentQuizLanguage.targetLanguagePosition = i - 1
                    }
                    if snippet == "extra" {
                        currentQuizLanguage.bExtras = true
                        currentQuizLanguage.extraPosition = i - 1
                    }
                    if snippet == "Pinyin" || snippet == "Japanese Romanization" || snippet == "Syriac transliteration" {
                        bFoundTransLit = true
                        currentQuizLanguage.transLitPosition = i - 1
                        if bFoundTarget && currentQuizLanguage.targetLanguagePosition == currentQuizLanguage.transLitPosition {
                            currentQuizLanguage.transLitPosition = i
                            // this is a little kludy  because assumes tranlit proceeds English
                        }
                    }
                    if snippet == "Kana" {
                        bFoundTransLit2 = true
                        currentQuizLanguage.transLitPosition2 = i - 1
                        if bFoundTarget && currentQuizLanguage.targetLanguagePosition == currentQuizLanguage.transLitPosition2 {
                            currentQuizLanguage.transLitPosition2 = i
                        }
                    }
                } else {
                    
                    if line == currentQuizLanguage.sourceLanguage  {
                        bFoundSource = true
                        currentQuizLanguage.sourceLanguagePosition = i - 1
                    }
                    if line == currentQuizLanguage.targetLanguage   {
                        bFoundTarget = true
                        currentQuizLanguage.targetLanguagePosition = i - 1
                    }
                    if line == "extra" {
                        currentQuizLanguage.bExtras = true
                        currentQuizLanguage.extraPosition = i - 1
                    }
                    line = ""
                }
                if bFoundSource  && bFoundTarget {
                    break
                }
                
                
            }
            line = ""
            lineNum += 1
            if bFoundSource && bFoundTarget {
                
            } else {
                template = ""
            }
            
            
            
        } else {
            line.append(char)
            template.append(char)
        }
        if bFoundSource && bFoundTarget {
            if currentQuizLanguage.sourceLanguage == currentQuizLanguage.targetLanguage {
                currentQuizLanguage.bInvalidQuiz = true
                
                break
            }
            currentQuizLanguage.bInvalidQuiz = false
            currentQuizLanguage.testName = "General Test"
            currentQuizLanguage.selectedItems.removeAll()
            currentQuizLanguage.currentlangTemplate = template
            break
        }
        
    }
    
    
    let bundle2 = Bundle.main
    //  let filePath = bundle.path(forResource: "Languages//hebrew", ofType: "txt")
    if let filePath2 =  bundle2.path(forResource: "Languages//" + currentQuizLanguage.quizFile, ofType: ".txt") {
        
        currentQuizLanguage.bUserTest = false
        let manager2 = FileManager.default
        if let data2 = manager2.contents(atPath: filePath2) {
            currentQuizLanguage.langFile = String(data: data2, encoding: .utf8)
        }
        prepareQuiz(languageFile: currentQuizLanguage.langFile!)
        
        
        
        
        
    } else {
        print ("bad file name")
        
        
        
    }
}

    func prepareQuiz(languageFile :String) {
         
           let curLang = currentQuizLanguage
            
         //   curLang.sourceLanguagePosition = 1
         //   curLang.targetLanguagePosition = 2
            
            
            
            var line:String = ""
            var snippet:String = ""
            var levelString:String = ""
            var levelLine:String = ""
        
            
            curLang.levels.removeAll()
            curLang.levelCounts.removeAll()
            curLang.levelStrings.removeAll()
            curLang.sourceLanguageItem.removeAll()
            curLang.targetLanguageItem.removeAll()
            curLang.rawLanguageItem.removeAll()
            curLang.extraLevelValue.removeAll()
            curLang.extraLanguageItem.removeAll()
            curLang.transLitItem.removeAll()
            curLang.transLit2Item.removeAll()
            curLang.quizList.removeAll()
                   
            var lineNum:Int = 0
         
            for _ in 0..<curLang.extraLevels {
                curLang.extraLevelValue.append([-1 : ""])
            }
            let last = languageFile.count
            var current:Int = 0
            for char in languageFile{
               current += 1
                if current == last {
                    line.append(char)
                }
               if char == "\n" || current == last {
                 curLang.rawLanguageItem[lineNum] = line
                 for i in 0...curLang.maxTargets {
                        
                        if let lineIndex = line.firstIndex(of: ":") {
                            snippet = String(line.prefix(upTo: lineIndex))
                            line = String(line.suffix(from: lineIndex))
                            line.removeFirst()
                      
                            if curLang.targetLanguagePosition == i {
                             curLang.targetLanguageItem[lineNum] = snippet
                            } else if curLang.sourceLanguagePosition == i {
                             curLang.sourceLanguageItem[lineNum] = snippet
                            } else if curLang.levelPosition == i {
                                var index:Int = 0
                                var bMoreLevelItems:Bool = true
                                curLang.rawLevel[lineNum] = snippet
                                while bMoreLevelItems {
                                    if let levelIndex = snippet.firstIndex(of: "|") {
                                        levelString = String(snippet.prefix(upTo: levelIndex))
                                        levelLine = String(snippet.suffix(from: levelIndex))
                                        levelLine.removeFirst()
                                        
                                        if let _ = curLang.levels.firstIndex(of: levelString) {
                                            if let _ = curLang.levelCounts[levelString] {
                                                curLang.levelCounts[levelString] = curLang.levelCounts[levelString]! + 1
                                            }
                                        } else {
                                            curLang.levels.append(levelString)
                                            curLang.levelCounts[levelString] = 1
                                        }
                                      //  curLang.extraLevelValue[lineNum][index] = levelString
                                        if levelString != "" {
                                            curLang.extraLevelValue[index][lineNum] = levelString
                                        }
                                        if index == 0 {
                                            curLang.levelValue[lineNum] = levelString
                                        }
                                        snippet = levelLine
                                        index += 1
                                         
                                    } else {
                                        if index == 0 {
                                            levelLine = snippet
                                        }
                                        if let _ = curLang.levels.firstIndex(of: levelLine) {
                                            if let _ = curLang.levelCounts[levelLine] {
                                                curLang.levelCounts[levelLine] = curLang.levelCounts[levelLine]! + 1
                                            }
                                        } else {
                                            curLang.levels.append(levelLine)
                                            curLang.levelCounts[levelLine] = 1
                                        }
                                      //  curLang.extraLevelValue[index] = levelLine
                                        curLang.levelValue[lineNum] = levelLine
                                        index += 1
                                        snippet = levelLine
                                        if let _ = snippet.firstIndex(of: "|") {
                                        } else {
                                            bMoreLevelItems = false
                                        }
                                        
                                    }
                 
                                
                                }
                            } else if curLang.extraPosition == i {
                                curLang.extraLanguageItem[lineNum] = snippet
                            } else if  i > 0 && curLang.transLitPosition == i {
                                curLang.transLitItem[lineNum] = snippet
                            } else if  i > 0 && curLang.transLitPosition2 == i {
                                curLang.transLit2Item[lineNum] = snippet
                            }
                            
                        } else {
                            if curLang.sourceLanguagePosition == i {
                             curLang.sourceLanguageItem[lineNum] = line
                            } else if curLang.targetLanguagePosition == i {
                             curLang.targetLanguageItem[lineNum] = line
                            } else if curLang.extraPosition == i {
                                let trimmed = line.trimmingCharacters(in: .whitespaces)
                                if trimmed != "" {
                                   curLang.extraLanguageItem[lineNum] = line
                                }
                            } else if  i > 0 && curLang.transLitPosition == i {
                               curLang.transLitItem[lineNum] = line
                            } else if  i > 0 && curLang.transLitPosition2 == i {
                               curLang.transLit2Item[lineNum] = line
                            }
                            line = ""
                        }
                        
                    
                    

                    }
                    line = ""
                    lineNum += 1;
                } else {
                    line.append(char)
                }
                
                
                
            }
        curLang.numEntries = lineNum
        
        if curLang.bHasLevels {
            for levelVal in curLang.levels {
                curLang.levelStrings[levelVal] = String(curLang.levelCounts[levelVal]!)
            }
        }
        
        
        curLang.localCounter.setBoundarySize(boundarySize: lineNum )
         
     }

    



#Preview {
    LanguageView()
}
