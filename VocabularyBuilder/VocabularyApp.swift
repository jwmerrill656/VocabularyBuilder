//
//  VocabularyApp.swift
//  VocabularyBuilder
//
//  Created by John Merrill on 5/20/26.
//

import SwiftUI

@main
struct VocabularyBuilderApp: App {
    @StateObject private var studyVM = StudyViewModel()
    @StateObject  var vm = StudyVM()
    init() {
        
        
        UserDefaults.standard.register(defaults: [
            "defaultLanguage": "Greek",
            "randomTestSize": 100,
            "bPhonetic": false,
            "bNoVowelMarks": false,
            "bVerbose": false,
            "bKana": false,
            "bRandomOn": true
        ])
        // This runs ONCE when the app launches
        currentQuizLanguage.defaultLanguage =
            UserDefaults.standard.string(forKey: "defaultLanguage") ?? ""

        currentQuizLanguage.randomTestSize =
            UserDefaults.standard.integer(forKey: "randomTestSize")

        currentQuizLanguage.bPhonetic =
            UserDefaults.standard.bool(forKey: "bPhonetic")
        
        currentQuizLanguage.bNoVowelMarks =
            UserDefaults.standard.bool(forKey: "bNoVowelMarks")
        
        currentQuizLanguage.bVerbose =
            UserDefaults.standard.bool(forKey: "bVerbose")
        
        currentQuizLanguage.bKana =
            UserDefaults.standard.bool(forKey: "bKana")
        
        currentQuiz.bRandomOn =
            UserDefaults.standard.bool(forKey: "bRandomOn")
        
        
        if currentQuizLanguage.sourceLanguage == "none" {
            currentQuizLanguage.sourceLanguage = currentQuizLanguage.defaultLanguage
            currentQuizLanguage.targetLanguage = "English"
            ldLanguages(source: currentQuizLanguage.sourceLanguage, target: currentQuizLanguage.targetLanguage)
//            let items = ldLanguages(source: currentQuizLanguage.sourceLanguage, target: currentQuizLanguage.targetLanguage)
 //           studyVM.items = items
        }

    }
    var body: some Scene {
        WindowGroup {

           
            
            if currentQuizLanguage.sourceLanguage != ""  && currentQuizLanguage.targetLanguage != ""  {
                ContentView2(initialFrom: currentQuizLanguage.sourceLanguage, initialTo: currentQuizLanguage.targetLanguage)
                    .environmentObject(studyVM)
                    .environmentObject(vm)

              } else {
                ContentView2(initialFrom: "No Language", initialTo: "")
                      .environmentObject(studyVM)
                      .environmentObject(vm)

            }
            
            
          //  ContentView()
          //  ContentView2(fromLanguage: "Greek", toLanguage: "English")
        }

    }

}


let currentQuizLanguage = Language(source : "none")
let currentQuiz = Quiz(random: true )
    
class Language {
    
    var defaultLanguage:String = "Greek"
    var sourceLanguage:String = ""
    var targetLanguage:String = ""
    var sourceLanguagePosition:Int = 0
    var targetLanguagePosition:Int = 0
    var transLitPosition:Int = 0
    var transLitPosition2:Int = 0
    var levelPosition:Int = 0
    var extraPosition:Int = 0
    var numEntries:Int = 0
    var bInvalidQuiz:Bool = true
    var bPhonetic:Bool = false
    var bKana:Bool = false
    var bNoVowelMarks = false
    var bVerbose = false
    var langFile:String?

    let maxTargets = 10
    let maxLevels = 50
    let extraLevels = 8
    var bLevelInQuiz = [Bool]()
    var sourceLanguageItem = [Int:String]()
    var targetLanguageItem = [Int:String]()
    var extraLanguageItem  = [Int:String]()
    var rawLanguageItem = [Int:String]()
    var transLitItem = [Int:String]()
    var transLit2Item = [Int:String]()
    var rawLevel = [Int:String]()
    var levels = [String]()
    var levelCounts = [String:Int]()
    var levelStrings = [String:String]()
    var extraLevelValue = [[Int:String]]()
    var bUserTest:Bool = false
    var currentUserTest:String = ""
    var orgSourceLanguage:String = ""
    var orgTargetLanguage:String = ""
    var markedItemList = [String]()
    var quizList = [Int]()
    var bReviewMode:Bool = false
    var randomTestSize:Int = 100
    var testName = "General Test"
   
  //  var extraLevelValue = [[Dictionary <Int,String>]]()
  
  //  var extraLevelValue = [Dictionary <Int, [Int,String]>]()
    
    var curIndex:Int = 0
    let localCounter = entryCounter(bRand: currentQuiz.bRandomOn, boundarySize: 10, newMode: .guaranteed)

    
    var currentlangTemplate:String = ""
    var currentLanguageFile:String = ""
    var quizFile:String = ""
    
    var bHasLevels:Bool = false
    var bExtras:Bool = false
    var selectedItems = [String]()
    var levelValue = [Int:String]()
    var levelInQuiz = [Int:String]()

    
    init(source: String ) {
        self.sourceLanguage = source
    }
    
}

class Quiz {
    
    
    var bRandomOn:Bool
    var bVerboseOn:Bool
    var state:QuizState = .stopped
    var qType:testType = .written
    
    enum QuizState : Int {
        case stopped
        case started
        case select
        case written
        case multipleChoice
        case matching
        
    }
    
    var guesses:Int = 0
    var rights:Int = 0
    var wrongs:Int = 0
    var bestRights:Int = 0
    var bestWrongs:Int = 0
    var wrongGuesses:Int = 0
    var percentage:Int = 0
    var NextMissed:Int = 0
    var maxMissed:Int = 0
    var numInQuiz:Int = 0
    var bMissedMode:Bool = false
    var bMarkedItems:Bool = false
    var bCorrectList:Bool = false
    var bShowSavedList = false
    var bRestrictMode:Bool = false
    var levelInQuiz = [Int:String]()
    var numEntriesInLevel:Int = 0
    var bIntersectLists:Bool = false
    var levelChoiceEntries = [Int:Int]()
    var keyIndex = [Int]()
    var missedQuestions = [Int:Int]()
    var bMissedQuiz:Bool = false
    var matchCurrentStart:Int = 0
    var bMatchCounterInitialized = false
    var correctAnswers = [Int:Int]()
 //   var currentScoreCard = TestScore()
 //   var multipleChoiceScoreCard = TestScore()
 //   var matchingScoreCard = TestScore()

    
    
    
    init(random : Bool) {
        self.bRandomOn = random
        self.bVerboseOn  = false
        self.levelInQuiz.removeAll()
    }
    
    func reset() {
        rights = 0
        wrongs = 0
        guesses = 0
    }
}


