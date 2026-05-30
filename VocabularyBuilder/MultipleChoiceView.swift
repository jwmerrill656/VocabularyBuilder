//
//  MultipleChoiceView.swift
//  LangbuiderTwo
//
//  Created by John Merrill on 5/15/26.
//

import SwiftUI
import Combine

struct ChoiceButton: View {
    let title: String
    let background: Color
    let action: () -> Void

    init(_ title: String, background: Color = .gray.opacity(0.15), action: @escaping () -> Void = {}) {
        self.title = title
        self.background = background
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack {
                Text(title)
                    .fontWeight(.medium)
                    .font(.title3)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .foregroundColor(.blue)
            .background(background)
            .cornerRadius(40)
            .font(.title)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .allowsTightening(true)

        }
    }
}


struct MultipleChoiceView: View {
    @State private var showSheet = false
    @StateObject private var vm = MultipleChoiceViewModel()
    @EnvironmentObject var studyVM: StudyViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showExitConfirm = false
    enum StudyRoute: Hashable {
        case missed
        case correct
        case all
    }
    @State private var route: StudyRoute?
    @State private var hasLoaded = false
    
    
    var body: some View {
        VStack(spacing:1) {
            HStack {
                Spacer()
                Image(systemName: "ellipsis")
                    .font(.system(size: 36))
                    .padding(.horizontal)
                    .onTapGesture {
                        showSheet = true
                        
                    }
                    .sheet(isPresented: $showSheet) {
                        MenuView()
                            .presentationDetents([.medium])   // half-height
                    }
            }
            //       .padding(.bottom, 10)
            HStack {
                
                Text(vm.currentValue)
                    .padding(.horizontal)
                Spacer()
                Text("Mutiple Choice")
                    .font(.title)
                    .fontWeight(.bold)
                Spacer()
                Text(vm.numWords)
                    .padding(.horizontal)
            }
            Spacer()
            VStack {
                HStack {
                    UserButton("Save Results")
                        .onTapGesture {
                            dismiss()
                        }
                        .padding(.leading, 20)
                    Spacer()
                }
                Spacer()
                
                
                Text(vm.question)
                    .font(.title)
             
                ForEach(0..<4) { index in
                    ChoiceButton(
                        vm.buttonTitles[index],
                        background: vm.buttonColors[index]
                    ) {
                        vm.choiceTapped( choiceString: vm.buttonTitles[index], index: index)
                        //vm.buttonColors[index] = .yellow
                    }
                }
           

                Spacer()
                
            }
            

            HStack {
                Text(vm.score)
                    .id("screenScore")
                    .font(.system(.callout))
                    .padding(.leading, 20)
                Spacer()
            }
            Spacer()
            Spacer()
            Spacer()
            Spacer()
            HStack {
                
                BottomIcon2(
                    title: "Missed",
                    systemImage: "xmark.circle",
                    action: {
                        
                        
                        //   buildMissedList()   // your function runs FIRST
                        route = .missed
                        //    goToMissed = true   // THEN navigation happens
                    }
                )
                .padding(.leading, 20)
                
                BottomIcon2(title: "Correct",
                            systemImage: "checkmark",
                            action: {
                    
                    //         buildCorrectList()   // your function runs FIRST
                    route = .correct  // THEN navigation happens
                }
                            
                )
                
                BottomIcon2(title: "Study List",
                            systemImage: "book",
                            action: {
                    
                    //            buildAllList()   // your function runs FIRST
                    route = .all  // THEN navigation happens
                }
                )
                .padding(.trailing, 10)
            }
            
            
            Spacer()
            
        }
        .onAppear {
            if !hasLoaded {
                vm.loadButtons()
                hasLoaded = true
            }
        }
        .task {

        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    showExitConfirm = true
                } label: {
                    Image(systemName: "chevron.left")
                }
            }
        }
        .confirmationDialog(
            "End Test?",
            isPresented: $showExitConfirm
        ) {
            Button("End Test. Don't Save", role: .destructive) {
                dismiss()
            }
        }
        .navigationDestination(item: $route) { route in
            switch route {
            case .missed:
                if currentQuiz.missedQuestions.count == 0 {
                    StudyView(indexes: [], treatEmptyAsAll: false)
                }
                StudyView(indexes: Array(currentQuiz.missedQuestions.values).sorted())
                
            case .correct:
                if currentQuiz.correctAnswers.count == 0 {
                    StudyView(indexes: [], treatEmptyAsAll: false)
                }
                StudyView(indexes: Array(currentQuiz.correctAnswers.values).sorted())
                
            case .all:
                StudyView(indexes: Array(currentQuiz.levelChoiceEntries.values).sorted())
                
            }
        }
    }
    func buildMissedList(){
        let missed =  buildStudyItems(filter: .missed)
        studyVM.items = missed
    }
    func buildCorrectList(){
        let correct =  buildStudyItems(filter: .correct)
        studyVM.items = correct
    }
    func buildAllList(){
        let all =  buildStudyItems(filter: .all)
        studyVM.items = all
    }
}

#Preview {
    MultipleChoiceView()
}

class MultipleChoiceViewModel: ObservableObject {
    @Published var currentValue = "0"
    @Published var numWords = "99"
    @Published var question = "Question"

    @Published var score = "100 right, 100 wrong, 100 guesses - 50%"
    @Published var status = ""
    @Published var buttonTitles = ["Choice 1", "Choice 2", "Choice 3", "Choice 3"]
    @Published var buttonColors: [Color] = [.gray.opacity(0.15), .gray.opacity(0.15), .gray.opacity(0.15), .gray.opacity(0.15)]


    
    //   @Published var category = ""
    @Published var statusColor: Color = .primary
    @Published var answerColor: Color = .primary
    
    func checkAnswer(_ text: String) {
        
    }
    
    
    
    func loadButtons() {

    

               
        
        startQuiz(type: .normal)
//        currentQuiz.currentScoreCard =   Scoring.getCurrentScoreCard(testName: currentQuizLanguage.sourceLanguage + currentQuizLanguage.targetLanguage)
//        currentQuiz.bestRights = currentQuiz.currentScoreCard.bestRights
//        currentQuiz.bestWrongs = currentQuiz.currentScoreCard.bestWrongs
        
        score = "\(currentQuiz.rights)  right,  \(currentQuiz.wrongs)  wrong,  score  = 0 %)"
    
        if currentQuizLanguage.bHasLevels && currentQuiz.levelChoiceEntries.count > 0 {
            itemCount = currentQuiz.numEntriesInLevel
        } else {
            itemCount = currentQuizLanguage.numEntries
        }
        multipleChoiceCounter.setBoundarySize(boundarySize: itemCount)
        wrongAnswerCounter.setBoundarySize(boundarySize: itemCount)
        
        bFirstEntry = true

        loadMultipleChoice()
        
  //      setupNavBarButtons()
        
    }
    
    var retries:Int = 2
    
    //    func userInput(_ sender: UITextField) {
    //
    //        if let inputResponse:String = guess.text?.trimmingCharacters(in: .whitespaces) {
    //            processResponse(response:   inputResponse    )
    //        } else {
    //            status = "Error"
    //        }
    //        guess.becomeFirstResponder()
    //    }
    
    
    var currentIndex:Int =  0
    var itemCount:Int = 0
    var bFirstEntry:Bool = false
    let multipleChoiceCounter = entryCounter(bRand: true, boundarySize: 10, newMode: .guaranteed)
    let wrongAnswerCounter = entryCounter(bRand: true, boundarySize: 10, newMode: .pureRandom)
    var multipleChoiceNextCount:Int = 0
    
    
    @IBAction func addToList(_ sender: UIButton) {
        if !currentQuizLanguage.quizList.contains(itemKey) {
            currentQuizLanguage.quizList.append(itemKey)
        }
    }
    
    
    @IBAction func nextButton(_ sender: Any) {
        if bNoHit {
            currentQuiz.missedQuestions[currentQuiz.wrongs] = itemKey
            currentQuiz.wrongs += 1
            currentIndex += 1
            currentQuiz.percentage = Int((Double(currentQuiz.rights) / Double(currentIndex - 1))  * 100)
            //            score.text = "\(currentQuiz.rights)  right,  \(currentQuiz.wrongs)  wrong, score  = \(currentQuiz.percentage) %\nBest rights \(currentQuiz.bestRights)   Best Wrongs \(currentQuiz.bestWrongs)"
        }
        bDoesntCount = false
        loadMultipleChoice()
        bWrongHit = false
    }
    

    
    var lastEntry:Int = 0
    var previousTranslitString: String = ""
    var category: String = ""
    
    
    func placeHolder() {
        
    }
    
    
    var itemKey:Int = 0
    var bDoesntCount:Bool = false
    var targetString:String = ""
    var correctAnswerIndex:Int = 1
    var bSecondGoodHit:Bool = false
    var bNoHit = true;
    var bWrongHit:Bool = false
    
    func loadMultipleChoice() {
        
        var index:Int = 0
        buttonColors[0] = .gray.opacity(0.15)
        buttonColors[1] = .gray.opacity(0.15)
        buttonColors[2] = .gray.opacity(0.15)
        buttonColors[3] = .gray.opacity(0.15)
        
        if bFirstEntry {
            itemKey = getCurrentEntry()
            bFirstEntry = false
            //  bDoesntCount = true
        } else {
            index = multipleChoiceCounter.get()
            if index == -1 {
                return
            }
            multipleChoiceCounter.Next()
            multipleChoiceNextCount += 1
            
            if currentQuizLanguage.bHasLevels && currentQuiz.levelChoiceEntries.count > 0 {
                itemKey = currentQuiz.levelChoiceEntries[index]!
            } else {
                itemKey = index
            }
        }
        
        var sourceString = LanguageUtility.publishWord(outString: currentQuizLanguage.sourceLanguageItem[itemKey]!)
        if (currentQuizLanguage.bVerbose == true) {
            sourceString = LanguageUtility.publishWordVerbose(outString: currentQuizLanguage.sourceLanguageItem[itemKey]!)
            
        }
        
        
//        if currentQuizLanguage.bPhonetic && currentQuizLanguage.transLitItem.count > 0 {
//            if currentQuizLanguage.bKana  &&  currentQuizLanguage.transLit2Item.count > 0 {
//                sourceString += "  " + LanguageUtility.publishWord(outString: currentQuizLanguage.transLit2Item[itemKey]!)
//            } else {
//                sourceString += "  " + LanguageUtility.publishWord(outString: currentQuizLanguage.transLitItem[itemKey]!)
//            }
//        } else if currentQuizLanguage.bPhonetic &&  (currentQuizLanguage.sourceLanguage == "Sanskrit"
//                                                     || currentQuizLanguage.sourceLanguage == "Hindi" )  {
//            sourceString += "  " + LanguageUtility.phoneticSanskrit(nativeString: LanguageUtility.publishWord(outString: currentQuizLanguage.sourceLanguageItem[itemKey]!))
//        } else if currentQuizLanguage.bKana  &&  currentQuizLanguage.transLit2Item.count > 0 {
//            sourceString += "  " + LanguageUtility.publishWord(outString: currentQuizLanguage.transLit2Item[itemKey]!)
//        }
        
        sourceString = LanguageUtility.publishSourceAndTranslit(itemKey: itemKey, outString: sourceString)
        question = sourceString
        if (currentQuizLanguage.bVerbose == true) {
            targetString = LanguageUtility.publishWordVerbose(outString: currentQuizLanguage.targetLanguageItem[itemKey]!)
        }
        else {
            targetString = LanguageUtility.publishWord(outString: currentQuizLanguage.targetLanguageItem[itemKey]!)
        }
        
        currentValue = String(multipleChoiceNextCount + 1)
        numWords = String(itemCount)
        
        var wrongAnswerIndex:Int = 0
        var wrongAnswerKey:Int = 0
        
        correctAnswerIndex  = Int.random(in: 0 ..< 4)
        
        //  targetString = targetString.truncate(length: 60)
        switch correctAnswerIndex {
        case 0:
            buttonTitles[0] = targetString
        case 1:
            buttonTitles[1] = targetString
        case 2:
            buttonTitles[2] = targetString
        case 3:
            buttonTitles[3] = targetString
        default:
            break
        }
        
        for  i in 0 ..< 4 {
            if correctAnswerIndex == i {
                continue
            }
            wrongAnswerCounter.Next()
            wrongAnswerIndex = wrongAnswerCounter.get()
            if wrongAnswerIndex == -1 {
                return
            }
            if currentQuizLanguage.bHasLevels && currentQuiz.levelChoiceEntries.count > 0 {
                wrongAnswerKey = currentQuiz.levelChoiceEntries[wrongAnswerIndex]!
            } else {
                wrongAnswerKey = wrongAnswerIndex
            }
            var wrongAnswer:String
            if (currentQuizLanguage.bVerbose == true) {
                wrongAnswer = LanguageUtility.publishWordVerbose(outString: currentQuizLanguage.targetLanguageItem[wrongAnswerKey]!)
            }
            else {
                wrongAnswer = LanguageUtility.publishWord(outString: currentQuizLanguage.targetLanguageItem[wrongAnswerKey]!)
            }
            
            switch i {
            case 0:
                buttonTitles[0] = wrongAnswer
            case 1:
                buttonTitles[1] = wrongAnswer
            case 2:
                buttonTitles[2] = wrongAnswer
            case 3:
                buttonTitles[3] = wrongAnswer
            default:
                break
            }
            bSecondGoodHit = false
            bNoHit = true;
        }
        
    }
    
    var bSetScore :Bool = false
    
    //override func didMove(toParent parent: UIViewController?) {
    //
    //    if bSetScore {
    //        if currentQuiz.rights == 0 && currentQuiz.wrongs == 0 {
    //        } else {
    //            currentQuiz.currentScoreCard =  LanguageUtility.caclulateScore(scoreCard: currentQuiz.currentScoreCard)
    //            Scoring.saveScoreCard(scoreCard: currentQuiz.currentScoreCard)
    //            print("Set Scores")
    //        }
    //    }
    //    bSetScore.toggle()
    //   super.didMove(toParent: parent)
    //}
    
    func choiceTapped( choiceString: String, index: Int) {
        if choiceString == targetString {
            // button.titleLabel?.textColor = UIColor.green
            bNoHit = false
            buttonColors[index] = Color.green.opacity(0.50)
            if bSecondGoodHit {
                loadMultipleChoice()
                bDoesntCount = false
                bWrongHit = false
                return
            }
            
            if bDoesntCount {
                bSecondGoodHit = true
                return
            }
            
            if bWrongHit == false {
                currentQuiz.correctAnswers[currentQuiz.rights] = itemKey
                currentQuiz.rights += 1
                
                currentIndex += 1
                
                currentQuiz.percentage = Int((Double(currentQuiz.rights) / Double(currentIndex - 1))  * 100)
                score = "\(currentQuiz.rights)  right,  \(currentQuiz.wrongs)  wrong, score  = \(currentQuiz.percentage) "
            }
            bSecondGoodHit = true
        } else {
            //  button.titleLabel?.textColor = UIColor.red
            buttonColors[index] = Color.red.opacity(0.70)

            if bDoesntCount {
                return
            }
            if bWrongHit == false && bSecondGoodHit == false {
                currentQuiz.missedQuestions[currentQuiz.wrongs] = itemKey
                currentQuiz.wrongs += 1
                currentIndex += 1
                currentQuiz.percentage = Int((Double(currentQuiz.rights) / Double(currentIndex - 1))  * 100)
                score = "\(currentQuiz.rights)  right,  \(currentQuiz.wrongs)  wrong, score  = \(currentQuiz.percentage)"
                
                bWrongHit = true
            }
        }
    }
    
    
    
    func startQuiz(type: quizType) {
        
        
        let curLang = currentQuizLanguage
        curLang.curIndex = 0
        let curQuiz = currentQuiz
        
        curQuiz.guesses = 0
        curQuiz.rights = 0
        curQuiz.wrongs = 0
        curQuiz.reset()
        curLang.levelInQuiz.removeAll()
        curQuiz.missedQuestions.removeAll()
        curQuiz.correctAnswers.removeAll()
        curQuiz.numEntriesInLevel = 0
        multipleChoiceNextCount = 0
        curQuiz.qType = .multipleChoice
        
        
        currentQuiz.maxMissed = 0
        if type != .missed {
            currentQuiz.missedQuestions.removeAll()
    //        currentQuiz.levelChoiceEntries.removeAll()
            curQuiz.bMissedQuiz = false
        } else {
            curQuiz.bMissedQuiz = true
        }
        score = "\(currentQuiz.rights)  right,  \(currentQuiz.wrongs)  wrong, score  = 0 %)"
        
        //curLang.bHasLevels = false
        if type == .missed {
            curLang.localCounter.setBoundarySize(boundarySize: curQuiz.missedQuestions.count)
            curQuiz.numInQuiz = curQuiz.missedQuestions.count
            
   //     } else if curLang.bHasLevels && curLang.selectedItems.count > 0 {
        } else if curLang.bHasLevels && curQuiz.levelChoiceEntries.count > 0 {
            let numLevels:Int = curQuiz.levelChoiceEntries.count
            
            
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
//                            curQuiz.levelChoiceEntries[curQuiz.numEntriesInLevel] = i
//                            curQuiz.numEntriesInLevel += 1
                            
                        }
                    }
                }
                for j in 0 ..< curLang.extraLevels {
                    //  if curLang.extraLevelValue[j].keys.contains(i) {  // I put ""s in the dict
                    if   let val = curLang.extraLevelValue[j][i]  {
                        //   if val == "" {
                        //        continue
                        //    }
                        let listLevelValue = val + "     " + curLang.levelStrings[val]!
                        if let index:Int = curLang.selectedItems.firstIndex(of: listLevelValue) {
                            curLang.bLevelInQuiz[index] = true
                            if curQuiz.bIntersectLists {
                                numFound += 1
                            } else {
//                                curQuiz.levelChoiceEntries[curQuiz.numEntriesInLevel] = i
//                                curQuiz.numEntriesInLevel += 1
                            }
                        }
                    }
                }
                if numFound == numLevels {
//                    curQuiz.levelChoiceEntries[curQuiz.numEntriesInLevel] = i
//                    curQuiz.numEntriesInLevel += 1
                }
            }
            
            if curQuiz.numEntriesInLevel == 0 {
                
            }
            curQuiz.numEntriesInLevel = curQuiz.levelChoiceEntries.count
            curLang.localCounter.bRandom = curQuiz.bRandomOn
            curLang.localCounter.setBoundarySize(boundarySize: curQuiz.numEntriesInLevel)
            
            curQuiz.numInQuiz = curQuiz.numEntriesInLevel
            for i in 0 ..< curLang.maxLevels {
                if curLang.bLevelInQuiz[i] {
//                    curLang.levelInQuiz[i] = curLang.selectedItems[i]
                } else {
                    break
                }
            }
        } else {
            curLang.localCounter.setBoundarySize(boundarySize: curLang.numEntries)
            curQuiz.numInQuiz = curLang.numEntries
        }
        
        
        if type == .missed {
            numWords = String(curQuiz.missedQuestions.count)
        } else if curLang.bHasLevels && curQuiz.levelChoiceEntries.count > 0 {
            numWords = String(curQuiz.numEntriesInLevel)
        } else {
            numWords = String(curLang.numEntries)
        }
        
         question = LanguageUtility.publishWord(outString: currentQuizLanguage.sourceLanguageItem[getCurrentEntry()]!)
        
        currentIndex = 1
        currentValue = String(currentIndex)
        
    }
    

}
    
