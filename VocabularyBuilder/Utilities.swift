//
//  Utilities.swift
//  LangbuiderTwo
//
//  Created by John Merrill on 5/5/26.
//

import Foundation
import UIKit



class entryCounter {

    let itemUsed:Int = 0x55
    let itemNotUsed:Int =  0xaa
    
    var bRandom:Bool
    var boundary:Int
    var counter:Int
    var counterMode:mode
    var Used = [Int]()
    
    
    init(bRand: Bool, boundarySize: Int, newMode:  mode) {
        
        self.bRandom = bRand
        self.boundary = boundarySize
        self.counter = 0
        self.counterMode = newMode
        setBoundarySize(boundarySize: boundarySize)
        
    }
    func get() -> Int {
        return counter
    }
    
    func setUsed() {
        Used[1] = 1
        Used[get()] = itemUsed
    }
    
    func setUnUnsed() {
        Used[get()] = itemNotUsed
    }
    
    func Next() {
        if bRandom {
            if counterMode == .pureRandom {
                counter = Int.random(in: 0 ..< boundary)
            } else if counterMode == .guaranteed  {
                counter = Int.random(in: 0 ..< boundary)
                let fullMark:Int = counter
                while Used[counter] == itemUsed {
                    counter += 1
                    if counter == boundary {
                        counter = 0
                    }
                    if counter == fullMark {
                        counter = -1
                        return
                    }
                }
                Used[counter] = itemUsed
            }
        } else {
            counter += 1
            if counter >= boundary {
                counter = -1
            }
        }
        return
    }
    
    
    func setBoundarySize(boundarySize: Int) {
        boundary = boundarySize
        
        if bRandom {
            counter = Int.random(in: 0 ..< boundary)
            if counterMode  == .guaranteed            {
                Used.removeAll()
                for i in 0 ..< boundary {
                    Used.append(0)
                 }
                Used[counter] = itemUsed;
            }
        } else {
            counter = 0
        }
    }
    
    
}

var bInQuiz:Bool = false
var quizCurrentIndex:Int = 0
var userWordTemplate:String = ""
var bNewUserWord:Bool = false
var newUserWordSource:String = ""
var newUserWordTarget:String = ""

var currentRawUserEntry:String = ""
var bUseRawEntry:Bool = false


enum mode {
    case pureRandom
    case guaranteed
    case numModes
}

enum quizType {
    case normal
    case missed
}

enum testType: CaseIterable{
    case written
    case multipleChoice
    case matching
}
 

  



    
struct LanguageUtility {
    
    // static var showVerbose:Bool  // need to make it have a get set
    
    static func publishWord(outString: String) -> String {
        
        //      if showVerbose {
        //
        //    }
        var publishString:String = ""
        
        var bEat:Bool = false
        var bInBracket:Bool = false
        var bDone:Bool = false
        
        for char in outString {
            if bDone {
                break
            }
            
            switch char {
            case "|":
                if bInBracket {
                    bEat = true
                } else {
                    bEat = true
                    bDone = true
                }
            case "]":
                bInBracket = false
                if bEat {
                    bEat = false
                }
            case "}":
                break
            case "[":
                bInBracket = true
            case "{":
                break
            default:
                if !bEat {
                    publishString += String(char)
                }
            }
        }
        
        return publishString
    }
    
    
    static func publishWordVerbose(outString: String) -> String {
        
        var publishString:String = ""
        var alternateStrings:[String] = Array(repeating: "", count: 20)
        var currentAlt:Int = 0
        
        
        for char in outString {
            
            switch char {
            case "|":
                currentAlt += 1
            case "]":
                break
            case "}":
                break
            case "[":
                break
            case "{":
                break
            default:
                alternateStrings[currentAlt] += String(char)
            }
        }
        publishString = alternateStrings[0]
        
        var i:Int = 1
        while i <= currentAlt {
            publishString += String(",") + alternateStrings[i]
            i += 1
            if i > currentAlt {
                break
            }
        }
        return publishString
    }
    
    static func publishSourceAndTranslit(itemKey: Int, outString: String) -> String {
        
        var publishString:String = outString
        
        if currentQuizLanguage.sourceLanguage == "English" {
            return LanguageUtility.publishWordVerbose(outString: publishString)
        }
        
        if currentQuizLanguage.bPhonetic && currentQuizLanguage.transLitItem.count > 0 {
            if currentQuizLanguage.bKana  &&  currentQuizLanguage.transLit2Item.count > 0 {
                publishString += "  " + LanguageUtility.publishWordVerbose(outString: currentQuizLanguage.transLit2Item[itemKey]!)
            } else {
                publishString += "  " + LanguageUtility.publishWordVerbose(outString: currentQuizLanguage.transLitItem[itemKey]!)
            }
        } else if currentQuizLanguage.bPhonetic &&  (currentQuizLanguage.sourceLanguage == "Sanskrit"
                                                     || currentQuizLanguage.sourceLanguage == "Hindi" )  {
            publishString += "  " + LanguageUtility.phoneticSanskrit(nativeString: LanguageUtility.publishWordVerbose(outString: currentQuizLanguage.sourceLanguageItem[itemKey]!))
        } else if currentQuizLanguage.bKana  &&  currentQuizLanguage.transLit2Item.count > 0 {
            publishString += "  " + LanguageUtility.publishWordVerbose(outString: currentQuizLanguage.transLit2Item[itemKey]!)
        }
        
        return LanguageUtility.publishWordVerbose(outString: publishString)
    }
    
    static func publishTargetAndTranslit(itemKey: Int, outString: String) -> String {
        
        var publishString:String = outString
        
        if currentQuizLanguage.targetLanguage == "English" {
            return LanguageUtility.publishWordVerbose(outString: publishString)
        }
        
        if currentQuizLanguage.bPhonetic && currentQuizLanguage.transLitItem.count > 0 {
            if currentQuizLanguage.bKana  &&  currentQuizLanguage.transLit2Item.count > 0 {
                publishString += "  " + LanguageUtility.publishWordVerbose(outString: currentQuizLanguage.transLit2Item[itemKey]!)
            } else {
                publishString += "  " + LanguageUtility.publishWordVerbose(outString: currentQuizLanguage.transLitItem[itemKey]!)
            }
        } else if currentQuizLanguage.bPhonetic &&  (currentQuizLanguage.sourceLanguage == "Sanskrit"
                                                     || currentQuizLanguage.sourceLanguage == "Hindi" )  {
            publishString += "  " + LanguageUtility.phoneticSanskrit(nativeString: LanguageUtility.publishWordVerbose(outString: currentQuizLanguage.sourceLanguageItem[itemKey]!))
        } else if currentQuizLanguage.bKana  &&  currentQuizLanguage.transLit2Item.count > 0 {
            publishString += "  " + LanguageUtility.publishWordVerbose(outString: currentQuizLanguage.transLit2Item[itemKey]!)
        }
        return LanguageUtility.publishWordVerbose(outString: publishString)
    }
    
    
    
    
    static func findKeyForValue(value: Int, dictionary: [Int : Int]) ->Int?
    {
        for (key, val) in dictionary {
            if val == value {
                return key
            }
        }
        
        return nil
    }
    
    
    static func removeValueFromArray(_ array: [Int], _ value: Int)  -> Int? {
        var index: Int = 0
        for i in array{
            if i == value {
                return index
            }
            index += 1
        }
        return nil
    }
    
    static func findEntriesInLevel2 () {
        let curLang = currentQuizLanguage
        let curQuiz = currentQuiz
        curLang.levelInQuiz.removeAll()
        curLang.bLevelInQuiz.removeAll()
        curQuiz.levelChoiceEntries.removeAll()
        curQuiz.numEntriesInLevel = 0
        if curLang.bHasLevels && curLang.selectedItems.count > 0 {
            let numLevels:Int = curLang.selectedItems.count
            
            
            // put code here to handle the all selection to get rid of z?  put it in the level selector instead
            
            
            for _ in  1 ..< curLang.maxLevels {
                curLang.bLevelInQuiz.append(false)
            }
            for i in 0 ..< curLang.numEntries {
                
                var numFound:Int = 0
                if let value = curLang.levelValue[i] {
                    
                    let listLevelValue = value + "     " + curLang.levelStrings[value]!
                    
                    if let index:Int = curLang.selectedItems.firstIndex(of: listLevelValue) {
                        curLang.bLevelInQuiz[index] = true
                        if curQuiz.bIntersectLists {
                            numFound += 1
                        } else {
                            curQuiz.levelChoiceEntries[curQuiz.numEntriesInLevel] = i
                            curQuiz.numEntriesInLevel += 1
                            
                        }
                    }
                }
                
                for j in 0 ..< curLang.extraLevels {
                    
                    if let val = curLang.extraLevelValue[j][i] {
                        //   if val == "" {
                        //        continue
                        //    }
                        
                        let listLevelValue = val + "     " + curLang.levelStrings[val]!
                        if let index:Int = curLang.selectedItems.firstIndex(of: listLevelValue) {
                            curLang.bLevelInQuiz[index] = true
                            if curQuiz.bIntersectLists {
                                numFound += 1
                            } else {
                                curQuiz.levelChoiceEntries[curQuiz.numEntriesInLevel] = i
                                curQuiz.numEntriesInLevel += 1
                            }
                        }
                    }
                }
                if numFound == numLevels {
                    curQuiz.levelChoiceEntries[curQuiz.numEntriesInLevel] = i
                    curQuiz.numEntriesInLevel += 1
                }
            }
            
            if curQuiz.numEntriesInLevel == 0 {
                return
            }
            curLang.localCounter.bRandom = curQuiz.bRandomOn
            curLang.localCounter.setBoundarySize(boundarySize: curQuiz.numEntriesInLevel)
            
            
            curQuiz.numInQuiz = curQuiz.numEntriesInLevel
            for i in 0 ..< curLang.maxLevels {
                if curLang.bLevelInQuiz[i] {
                    curLang.levelInQuiz[i] = curLang.selectedItems[i]
                } else {
                    break
                }
            }
        }
        
    }
    
    static func findEntriesInLevel(selectedLevels: Set<String>) {
        let curLang = currentQuizLanguage
        let curQuiz = currentQuiz

        curLang.levelInQuiz.removeAll()
        curLang.bLevelInQuiz.removeAll()
        curQuiz.levelChoiceEntries.removeAll()
        curQuiz.numEntriesInLevel = 0

        // none selected = all selected
        let effectiveSelectedLevels: Set<String>
        if selectedLevels.isEmpty {
            effectiveSelectedLevels = Set(curLang.levels)   // or whatever holds all level names
        } else {
            effectiveSelectedLevels = selectedLevels
        }

        guard curLang.bHasLevels, !effectiveSelectedLevels.isEmpty else {
            return
        }

        let numLevels = effectiveSelectedLevels.count

        // init bLevelInQuiz
        for _ in 0..<curLang.maxLevels {
            curLang.bLevelInQuiz.append(false)
        }

        // loop over all entries
        for i in 0..<curLang.numEntries {

            var numFound = 0

            // primary level
            if let value = curLang.levelValue[i] {
                if effectiveSelectedLevels.contains(value) {
                    markLevelInQuiz(levelName: value, curLang: curLang)
                    if curQuiz.bIntersectLists {
                        numFound += 1
                    } else {
                        curQuiz.levelChoiceEntries[curQuiz.numEntriesInLevel] = i
                        curQuiz.numEntriesInLevel += 1
                    }
                }
            }

            // extra levels
            for j in 0..<curLang.extraLevels {
                if let val = curLang.extraLevelValue[j][i] {
                    if effectiveSelectedLevels.contains(val) {
                        markLevelInQuiz(levelName: val, curLang: curLang)
                        if curQuiz.bIntersectLists {
                            numFound += 1
                        } else {
                            curQuiz.levelChoiceEntries[curQuiz.numEntriesInLevel] = i
                            curQuiz.numEntriesInLevel += 1
                        }
                    }
                }
            }

            // intersect mode: entry must match all selected levels
            if curQuiz.bIntersectLists && numFound == numLevels {
                curQuiz.levelChoiceEntries[curQuiz.numEntriesInLevel] = i
                curQuiz.numEntriesInLevel += 1
            }
        }

        if curQuiz.numEntriesInLevel == 0 {
            return
        }

        curLang.localCounter.bRandom = curQuiz.bRandomOn
        curLang.localCounter.setBoundarySize(boundarySize: curQuiz.numEntriesInLevel)
        curQuiz.numInQuiz = curQuiz.numEntriesInLevel

        // fill levelInQuiz from effectiveSelectedLevels
        var idx = 0
        for level in curLang.levels {
            if effectiveSelectedLevels.contains(level) {
                curLang.bLevelInQuiz[idx] = true
                curLang.levelInQuiz[idx] = level
            }
            idx += 1
            if idx >= curLang.maxLevels { break }
        }
    }

    private static func markLevelInQuiz(levelName: String, curLang: Language) {
        if let idx = curLang.levels.firstIndex(of: levelName),
           idx < curLang.maxLevels {
            curLang.bLevelInQuiz[idx] = true
        }
    }

    
    
    
    struct TempTestScore : Codable {
        var name:String
        var category:[String]
        var numRights:Int
    }
    
    struct BestScore : Codable {
        var bestRights:Int
        var bestWrongs:Int
        
        init() {
            self.bestRights = 0
            self.bestWrongs = 0
        }
    }
    
    struct TestScore : Codable{
        var name:String
        var category:[String]
        var numRights:Int
        var numWrongs:Int
        var bestRights:Int
        var bestWrongs:Int
        var bestScores:[BestScore]
        //  var lastRights:[Int]
        //  var lastWrongs:[Int]
        
        init() {
            self.name = ""
            self.category = [""]
            self.numRights = 0
            self.numWrongs = 0
            self.bestRights = 0
            self.bestWrongs = 0
            self.bestScores = [BestScore()]
            
            // self.bestScores
            
            //  self.lastRights = [0]
            //  self.lastWrongs = [0]
        }
    }
    
    static func caclulateScore(scoreCard: TestScore) ->TestScore {
        var tempScore: TestScore = scoreCard
        var tempVals =  BestScore()
        
        tempVals.bestRights = currentQuiz.rights
        tempVals.bestWrongs = currentQuiz.wrongs
        tempScore.bestScores.insert(tempVals, at: 0)
        
        tempScore.bestScores.sort {
            if $0.bestRights != $1.bestRights {
                return $0.bestRights > $1.bestRights
            } else {
                return $0.bestWrongs < $1.bestWrongs
            }
        }
        
        while tempScore.bestScores.count >= 11 {
            tempScore.bestScores.remove(at: 10)
        }
        
        tempScore.numRights = currentQuiz.rights
        tempScore.numWrongs = currentQuiz.wrongs
        
        if tempScore.bestRights < tempScore.numRights {
            tempScore.bestRights = tempScore.numRights
            tempScore.bestWrongs = tempScore.numWrongs
        }
        
        return tempScore
    }
    
    static func findEnglishIndex(in text: String) -> Int {
        // Find where "English" starts
        guard let englishRange = text.range(of: "English") else {
            // If "English" isn't found, count all colons
            return text.filter { $0 == ":" }.count
        }

        // Take everything before "English"
        let beforeEnglish = text[..<englishRange.lowerBound]

        // Count ':' in that slice
        return beforeEnglish.filter { $0 == ":" }.count
    }
    
    static func directory() -> [String]{
        let fileManager = FileManager.default
        let documentsURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
        var directoryArray =  [String]()
        do {
            let fileURLs = try fileManager.contentsOfDirectory(at: documentsURL, includingPropertiesForKeys: nil)
            // process files
            for fileURL in fileURLs {
                print ( fileURL.path)
                print (URL(fileURLWithPath: fileURL.path).lastPathComponent)
                print (URL(fileURLWithPath: fileURL.path).deletingPathExtension().lastPathComponent)
                if (URL(fileURLWithPath: fileURL.path).lastPathComponent).contains(".txt") {
                    directoryArray.append(URL(fileURLWithPath: fileURL.path).deletingPathExtension().lastPathComponent)
                }
            }
        } catch {
            print("Error while enumerating files \(documentsURL.path): \(error.localizedDescription)")
        }
        return directoryArray
    }
    
    static func statDirectory(type: testType) -> [String]{
        let fileManager = FileManager.default
        let documentsURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
        var scoreURL = documentsURL.appendingPathComponent("/scores")
        switch type {
        case .written:
            scoreURL = documentsURL.appendingPathComponent("/scores")
        case .multipleChoice:
            scoreURL = documentsURL.appendingPathComponent("/multiplechoice")
        case .matching:
            scoreURL = documentsURL.appendingPathComponent("/matching")
        }
        var directoryArray =  [String]()
        do {
            let fileURLs = try fileManager.contentsOfDirectory(at: scoreURL, includingPropertiesForKeys: nil)
            // process files
            for fileURL in fileURLs {
                print ( fileURL.path)
                print (URL(fileURLWithPath: fileURL.path).lastPathComponent)
                print (URL(fileURLWithPath: fileURL.path).deletingPathExtension().lastPathComponent)
                if (URL(fileURLWithPath: fileURL.path).lastPathComponent).contains(".json") {
                    directoryArray.append(URL(fileURLWithPath: fileURL.path).deletingPathExtension().lastPathComponent)
                }
            }
        } catch {
            print("Error while enumerating files \(documentsURL.path): \(error.localizedDescription)")
        }
        return directoryArray
    }
    
    
    static var fileURL: URL!
    static var toFileURL: URL!
    static var statURL: URL!
    
    static func saveFile(fileName: String) {
        //  let bundle = Bundle.main
        //  let filePath = bundle.path(forResource: "tests//test1", ofType: "txt")
        let manager = FileManager.default
        let documents = manager.urls(for: .documentDirectory, in: .userDomainMask)
        let docURL = documents.first!
        fileURL = docURL.appendingPathComponent(fileName + ".txt")
        let filePath = fileURL.path
        if manager.fileExists(atPath: filePath) {
            // if let content = manager.contents(atPath: filePath) {
            //      languageText = String(data: content, encoding: .utf8)!
            //  }
        } else {
            manager.createFile(atPath: filePath, contents: nil, attributes: nil)
            
        }
    }
    
    static func saveFileTo(fileName: String) {
        //  let bundle = Bundle.main
        //  let filePath = bundle.path(forResource: "tests//test1", ofType: "txt")
        let manager = FileManager.default
        let documents = manager.urls(for: .documentDirectory, in: .userDomainMask)
        let docURL = documents.first!
        toFileURL = docURL.appendingPathComponent(fileName + ".txt")
    }
    
    static func checkFileExists(fileName: String) -> Bool {
        let manager = FileManager.default
        let documents = manager.urls(for: .documentDirectory, in: .userDomainMask)
        let docURL = documents.first!
        fileURL = docURL.appendingPathComponent(fileName + ".txt")
        let filePath = fileURL.path
        if manager.fileExists(atPath: filePath) {
            return true
        }
        return false
    }
    
   
    
    
    static func saveStatFile(fileName: String) {
        //  let bundle = Bundle.main
        //  let filePath = bundle.path(forResource: "tests//test1", ofType: "txt")
        let manager = FileManager.default
        let documents = manager.urls(for: .documentDirectory, in: .userDomainMask)
        let docURL = documents.first!
        switch currentQuiz.qType  {
        case .written:
            statURL = docURL.appendingPathComponent("scores/" + fileName + ".json")
        case .multipleChoice:
            statURL = docURL.appendingPathComponent("multiplechoice/" + fileName + ".json")
        case .matching:
            statURL = docURL.appendingPathComponent("matching/" + fileName + ".json")
        }
        let filePath = statURL.path
        if manager.fileExists(atPath: filePath) {
            // if let content = manager.contents(atPath: filePath) {
            //      languageText = String(data: content, encoding: .utf8)!
            //  }
        } else {
            manager.createFile(atPath: filePath, contents: nil, attributes: nil)
            
        }
    }
    
    static func checkStatFileExists(fileName: String) -> Bool {
        let manager = FileManager.default
        let documents = manager.urls(for: .documentDirectory, in: .userDomainMask)
        let docURL = documents.first!
        switch currentQuiz.qType  {
        case .written:
            statURL = docURL.appendingPathComponent("scores/" + fileName + ".json")
        case .multipleChoice:
            statURL = docURL.appendingPathComponent("multiplechoice/" + fileName + ".json")
        case .matching:
            statURL = docURL.appendingPathComponent("matching/" + fileName + ".json")
        }
        let filePath = statURL.path
        if manager.fileExists(atPath: filePath) {
            return true
        }
        return false
    }
    
    static func performWrite(text: String) {
        do {
            try text.write(to: fileURL, atomically: true, encoding: .utf8)
        } catch {
            print("Error")
        }
        //  directory()
    }
    
    static func moveFile() -> Bool {
        let oldPath = fileURL.path
        let newPath = toFileURL.path
        do {
            try FileManager.default.moveItem(atPath: oldPath, toPath: newPath)
            return true
        } catch {
            return false
        }
    }
    
    static func getStatisticsURL() -> URL {
        return statURL
    }
    
    static func performStatWrite(data: Data) {
        do {
            try data.write(to: statURL)
        } catch {
            print("Error")
        }
        //  directory()
    }
    
    static func performRead() -> String? {
        
        do {
            let text = try String(contentsOf: fileURL, encoding: .utf8)
            return text
        } catch {
            print("Error")
            return nil
        }
    }
    
    static func performDelete() {
        let fileManager = FileManager.default
        do {
            try fileManager.removeItem(at: fileURL)
        } catch {
            print("Error")
        }
        //  directory()
    }
    
    static func performStatDelete() {
        let fileManager = FileManager.default
        do {
            try fileManager.removeItem(at: statURL)
        } catch {
            print("Error")
        }
        //  directory()
    }
    
    
    
    static func createFolder(name: String) {
        let paths = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true)
        // Get documents folder
        let documentsDirectory: String = paths.first ?? ""
        // Get your folder path
        let dataPath = documentsDirectory + "/\(name)"
        if !FileManager.default.fileExists(atPath: dataPath) {
            // Creates that folder if not exists
            try? FileManager.default.createDirectory(atPath: dataPath, withIntermediateDirectories: false, attributes: nil)
        }
    }
    
    static func deleteVowelMarks(char: Character) -> Character {
        
        var newVowel:Character = char
        let vowel = newVowel.unicodeScalars.map { $0.value }.reduce(0, +)
        // let vowel:Int = Int(String(char))!
        // Hebrew
        if vowel >= 0x5ab && vowel <= 0x5c4 {
            return "0"  // fix this
        }
        // romance a
        else if vowel >= 0xe0 && vowel <= 0xe5 {
            newVowel = "a"
        }
        // romance e
        else if vowel >= 0xe8 && vowel <= 0xeb {
            newVowel = "e"
        }
        // romance i
        else if vowel >= 0xec && vowel <= 0xef {
            newVowel = "i"
        }
        // romance o
        else if vowel >= 0xf2 && vowel <= 0xf6 {
            newVowel = "o"
        }
        // romance u
        else if vowel >= 0xf9 && vowel <= 0xfc {
            newVowel = "u"
        }
        // romance c
        else if vowel == 0xe7 {
            newVowel = "c"
        }
        // romance n
        else if vowel == 0xf1 {
            newVowel = "n"
        }
        // Greek alpha
        else if vowel == 0x3ac || vowel >= 0x1f70 && vowel <= 0x1f71 || vowel >= 0x1f00 && vowel <= 0x1f0f || vowel >= 0x1f80 && vowel <= 0x1f8f || vowel >= 0x1fb0 && vowel <= 0x1fbc {
            let scalar = UnicodeScalar(0x3b1)
            newVowel = Character(scalar!)
        }
        // Greek epsilon
        else if vowel == 0x3ad || vowel >= 0x1f72 && vowel <= 0x1f73 || vowel >= 0x1f10 && vowel <= 0x1f1d {
            let scalar = UnicodeScalar(0x3b5)
            newVowel = Character(scalar!)
        }
        // Greek eta
        else if vowel == 0x3ae || vowel >= 0x1f74 && vowel <= 0x1f75 || vowel >= 0x1f20 && vowel <= 0x1f2f || vowel >= 0x1f90 && vowel <= 0x1f9f || vowel >= 0x1fc2 && vowel <= 0x1fc7 {
            let scalar = UnicodeScalar(0x3b7)
            newVowel = Character(scalar!)
        }
        // Greek iota
        else if vowel == 0x3af || vowel >= 0x1f76 && vowel <= 0x1f77 || vowel >= 0x1f30 && vowel <= 0x1f3f || vowel >= 0x1fd0 && vowel <= 0x1fd8 {
            let scalar = UnicodeScalar(0x3b9)
            newVowel = Character(scalar!)
        }
        // Greek omicron
        else if vowel == 0x3cc || vowel >= 0x1f78 && vowel <= 0x1f79 || vowel >= 0x1f40 && vowel <= 0x1f4d {
            let scalar = UnicodeScalar(0x3bf)
            newVowel = Character(scalar!)
        }
        // Greek upsilon
        else if vowel == 0x3cd || vowel >= 0x1f7a && vowel <= 0x1f7b || vowel >= 0x1f50 && vowel <= 0x1f5f || vowel >= 0x1fe0 && vowel <= 0x1fe3 || vowel >= 0x1fe6 && vowel <= 0x1feb {
            let scalar = UnicodeScalar(0x3c5)
            newVowel = Character(scalar!)
        }
        // Greek omega
        else if vowel == 0x3ce || vowel >= 0x1f7a && vowel <= 0x1f7b || vowel >= 0x1f60 && vowel <= 0x1f6f || vowel >= 0x1fe0 && vowel <= 0x1fe3 || vowel >= 0x1ff2 && vowel <= 0x1ffc {
            let scalar = UnicodeScalar(0x3c9)
            newVowel = Character(scalar!)
        }
        
        return newVowel;
    }
    
    
    
    static func phoneticSanskrit(nativeString: String) -> String {
        
        var sIndex:Int = 0
        var transString:String = ""
        
        var PhoneticString:String = nativeString
        var length:Int = PhoneticString.utf16.count
        for i in  0 ..< length {
            
            /*    sIndex = PhoneticString[i];
             sIndex -= 0x900;
             
             if (sIndex > 0 && sIndex < 128)
             {
             if ((i + 1) == Length)
             transString += Sanskrit_Table[sIndex];
             else
             {
             int NextChar = PhoneticString[i + 1];
             if (NextChar == 0x94D || (NextChar >= 0x93e && NextChar <= 0x94c))
             transString += Sanskrit_Table2[sIndex];
             else
             transString += Sanskrit_Table[sIndex];
             }
             
             } */
        }
        return transString;
    }
    
    static func deleteScores() {
        
        var directoryArray = [String]()
        

        
        let alert = UIAlertController(title: "Delete all Test Scores", message: nil, preferredStyle: .alert)
        
        let cancel = UIAlertAction(title: "Cancel", style: .cancel, handler: {(action) in
            for  type in testType.allCases {
                directoryArray = LanguageUtility.statDirectory(type: type)
                for dir in directoryArray {
                    print (dir)
                }

            }
            print( "Dir done")
        })
        alert.addAction(cancel)
        
        let action = UIAlertAction(title: "Delete Test", style: .default, handler: {(action) in

            for  type in testType.allCases {
                directoryArray = LanguageUtility.statDirectory(type: type)
                for dir in directoryArray {
                    print (dir)
                }
                currentQuiz.qType = type
                for dir in directoryArray {
                LanguageUtility.saveStatFile(fileName: dir )
                LanguageUtility.performStatDelete()
                }
            }
            print("All deleted")
            

        })

    }
    
    static func showMarkedEntries() {

        currentQuiz.bMarkedItems = true
        currentQuiz.bMissedMode = false
        currentQuiz.bCorrectList = false
        currentQuiz.bShowSavedList = false

    }
    
    static func deleteMarkedEntries() {
        currentQuizLanguage.markedItemList.removeAll()
    }
    
}
