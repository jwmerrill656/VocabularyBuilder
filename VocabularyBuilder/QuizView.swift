//
//  QuizView.swift
//  LangbuiderTwo
//
//  Created by John Merrill on 5/8/26.
//

import SwiftUI
import Combine
struct ClearableTextField: View {
    @Binding var text: String
    @FocusState.Binding var isFocused: Bool
    var onSubmit: (() -> Void)? = nil


    var body: some View {
        HStack {
            TextField("Enter text", text: $text)
                .textInputAutocapitalization(.never)
                .onSubmit {
                    onSubmit?()
                }
                .focused($isFocused)
                .font(.system(size: 20))   // ← make the text larger
                .textFieldStyle(.roundedBorder)

            if !text.isEmpty {
                Button {
                    text = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 20))
                        .foregroundStyle(.secondary)
                }
            }
        }
        .animation(.default, value: text)
    }
}

struct UtilityButton: View {
    let title: String
    let systemImage: String


    init(_ title: String, _ systemImage: String) {
        self.title = title
        self.systemImage = systemImage
    }

    var body: some View {

//        Button {
//            // mock
//        } label: {
            HStack {
                Image(systemName: systemImage)
                Text(title)
                    .fontWeight(.medium)
                    .font(.footnote)
            }
            .padding()
            .foregroundColor(Color.blue)
            .background(Color.gray.opacity(0.15))
            .cornerRadius(40)
       // }
    }
}

struct BottomIcon2: View {
    let title: String
    let systemImage: String
    let action: () -> Void

    var body: some View {
        
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: systemImage)
                    .font(.caption)
                
                Text(title)
                    .font(.caption2)
            }
            .foregroundColor(Color.blue)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
        }
    }
}

struct BottomIcon3: View {
    let title: String
    let systemImage: String

    var body: some View {
        
            VStack(spacing: 6) {
                Image(systemName: systemImage)
                    .font(.caption)
                
                Text(title)
                    .font(.caption2)
            }
            .foregroundColor(Color.blue)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
        }
}



struct QuizView: View {
    @StateObject private var vm = QuizViewModel()
    @EnvironmentObject var studyVM: StudyViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var showExitConfirm = false
    @State private var goToMissed = false

    @State private var showSheet = false
    @State private var answer = ""
    @FocusState private var isAnswerFocused: Bool
    @State private var status = "Right!"
    enum StudyRoute: Hashable {
        case missed
        case correct
        case all
    }
    @State private var route: StudyRoute?
    @State private var hasLoaded = false
    



    var body: some View {

        NavigationStack {



          //  VStack(spacing: 5) {
            VStack(spacing:1) {
                
//                Button {
//                  //  if hasUnsavedChanges {
//                        showExitConfirm = true
//                //    } else {
//                //        dismiss()
//              //      }
//                } label: {
//                    Image(systemName: "chevron.left")
//                }
//                .confirmationDialog("Lose Quiz Results?", isPresented: $showExitConfirm) {
//                    Button("Lose Quiz Results", role: .destructive) {
//                        dismiss()
//                    }
//                    Button("Cancel", role: .cancel) { }
//                }

                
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
                    Text("Quiz")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    Spacer()
                    Text(vm.numWords)
                        .padding(.horizontal)
                }
                
                
                
                HStack {
                    UserButton("Save Results")
                        .onTapGesture {
                            dismiss()
                        }
                        .padding(.horizontal, 20)
                    Spacer(minLength: 4)
                    UserButton("Run Missed")
                        .padding(.horizontal, 20)
                    
                }
                .padding(.bottom, 30)
                HStack {
                    Text(vm.question)
                        .id("studyQueston")
                        .font(.system(size: 30))
                        .fontWeight(.medium)
                        .padding(.horizontal, 20)
                    Spacer()
                }
                .padding(.bottom, 20)
                HStack {
                    
                    ClearableTextField(text: $answer, isFocused:$isAnswerFocused,
                    onSubmit: {
                        


                       

                        let trimmed = answer.trimmingCharacters(in: .whitespaces)

                        if !trimmed.isEmpty {
                            vm.processResponse(response: trimmed, bDontKnow: false)
                        } else {
                            status = "Error"
                        }


                        
                     //   vm.processResponse(response: answer)   // call
                        answer = ""              // clear the field
                        isAnswerFocused = false   // become first responder
                        }
                    )
                         .id("quizAnswer")
                        .padding(.horizontal, 10)
                }
                Spacer()
                HStack {
                    Text(vm.status)
                        .id("quizResponse")
                        .font(.system(.headline))
                        .padding(.leading, 20)
                        .foregroundColor(vm.statusColor)
                    Spacer()
                }
                Spacer()
                Spacer()
                HStack {
                    Text(vm.previous)
                        .id("previousQuestion")
                        .font(.system(.title3))
                        .padding(.leading, 20)
                    Spacer()
                }
                Spacer()
                Spacer()
                HStack {
                    Text(vm.answer)
                        .id("previousAnswer")
                        .font(.system(.title3))
                        .padding(.leading, 20)
                        .foregroundColor(vm.answerColor)
                    Spacer()
                }
                Spacer()
                Spacer()
                Spacer()
                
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
                HStack {
                    BottomIcon2(
                        title: "I don't know",
                        systemImage: "questionmark.circle",
                        action: {
                            vm.processResponse(response: "", bDontKnow: true)
                        }
                    )
                    .padding(.leading, 20)


                    
                 //   Spacer(minLength: 2)
                    BottomIcon2(title:"Hint", systemImage:"lightbulb",
                        action: {
                        vm.hint()
                        }
                    )
                //    Spacer(minLength: 2)
                    BottomIcon3(title:"Keyboard", systemImage:"keyboard")       .padding(.trailing, 20)
                        .onTapGesture {
                            isAnswerFocused.toggle()      // hide keyboard
                            }
                   
                }

                HStack {
                    BottomIcon2(title:"AddtoList",systemImage:"plus.circle", action: vm.placeHolder)
                        .padding(.leading, 50)

                    BottomIcon2(title:"Mark for Edit", systemImage:"pencil", action: vm.placeHolder)
                        .padding(.trailing, 50)
                    
                }
   
                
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
        .onAppear {
     //       vm.startQuiz(type:.normal)     // or whatever you need to run once
            if !hasLoaded {
                vm.startQuiz(type: .normal)
                hasLoaded = true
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
    QuizView()
}


class QuizViewModel: ObservableObject {
    @Published var currentValue = "0"
    @Published var numWords = "99"
    @Published var question = ""
    @Published var score = "0 right, 0 wrong, 0 guesses - 0%"
    @Published var status = ""
    @Published var previous = ""
    @Published var answer = ""
    //   @Published var category = ""
    @Published var statusColor: Color = .primary
    @Published var answerColor: Color = .primary
    
    func checkAnswer(_ text: String) {
        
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
    
    
    
    var lastEntry:Int = 0
    var currentIndex:Int =  0
    var previousTranslitString: String = ""
    var category: String = ""
    
    
    func placeHolder() {
        
    }
    
    
    
    
    func hint() {
        if let item = currentQuizLanguage.extraLanguageItem[getCurrentEntry()]{
            status = ""
        }
        
        else {
            status = ""
            
            
            let orgString = currentQuizLanguage.targetLanguageItem[getCurrentEntry()]
            //            var resultChar = testHintString(hint: orgString!)
            //            if resultChar != nil {
            //                extraInfo.text = String(resultChar)
            //                return
            //            }
            
            if let firstChar = orgString?.first {
                if firstChar == "{" {
                    if let index = orgString?.firstIndex(of: "}") {
                        let nextIndex = orgString!.index(after: index)
                        if nextIndex < orgString!.endIndex {
                            let nextChar = orgString![nextIndex]
                            status = String(nextChar)
                            status = "First Character = " + String(nextChar)
                            
                            //                            let dict = currentQuizLanguage.extraLevelValue[getCurrentEntry()]
                            //                            for value in dict.values {
                            //                                status += ", \(value)"
                            //                            }
                            status += ", " + currentQuizLanguage.levelValue[getCurrentEntry()]!
                            statusColor = .gray
                            return
                        }
                    }
                }
                
                status = "First Character = " + String(firstChar)
                status += ", " + currentQuizLanguage.levelValue[getCurrentEntry()]!
                statusColor = .gray
                
                //                let dict = currentQuizLanguage.extraLevelValue[getCurrentEntry()]
                //                for value in dict.values {
                //                    status += ", \(value)"
                //                }
                
                
            }
            
            
        }
    }
    
    
    func processResponse(response: String, bDontKnow: Bool) {
        
        let curLang = currentQuizLanguage
        
        
        //alert.addAction(guess)
        
        //  extraInfo.text = ""
        
        let languageData = LanguageData()
        
        if getCurrentEntry() == -1 {
            status = "End of file"
            return
        }
        let currentMissed = getCurrentEntry()
        lastEntry = currentMissed

        if compareWords(template: curLang.targetLanguageItem[getCurrentEntry()]!, candidate: response, orgCanidate: response) {
            status  = "Right!"
            statusColor = .green
            currentQuiz.correctAnswers[currentQuiz.rights] = currentMissed  // index is good for correxct also
            currentQuiz.rights += 1
            
            //  got to figure out how to do this
            
            answerColor = .green
            if currentQuiz.bMissedQuiz {
                currentQuiz.missedQuestions.remove(at: currentQuiz.missedQuestions.index(forKey: getCurrentEntry())!)
                currentQuiz.missedQuestions.removeValue(forKey: LanguageUtility.findKeyForValue(value: getCurrentEntry(), dictionary: currentQuiz.missedQuestions) ?? 0)
            }
            
        } else {
            if bDontKnow {
                status = "here's the answer"
                statusColor = .gray
            } else {
                status = "Wrong Answer!"
                statusColor = .red
            }
            if  retries > 0 && response != "" {
                
                status =  "Wrong, Try again!"
                statusColor = .brown
                retries -= 1
                //  guess.becomeFirstResponder()
                currentQuiz.guesses += 1
                return
            }
            currentQuiz.missedQuestions[currentQuiz.wrongs] = currentMissed
            currentQuiz.wrongs += 1
            answerColor = .red
            
        }
        // hintButton.isHidden = true
        //    extraInfo.isHidden = true
        currentIndex += 1
        currentValue = String(currentIndex)
        if currentIndex  != 1 {
            currentQuiz.percentage = Int((Double(currentQuiz.rights) / Double(currentIndex - 1))  * 100)
        }
        displayScore()
        
        
        //   guess.becomeFirstResponder()
        let num:Int = getCurrentEntry()
        print(num)
        
        
        answer = LanguageUtility.publishWordVerbose(outString: curLang.targetLanguageItem[getCurrentEntry()]!)
        previous = LanguageUtility.publishWord(outString:curLang.sourceLanguageItem[getCurrentEntry()]!)
        var previousSourceLanguageString:String = LanguageUtility.publishWord(outString:curLang.sourceLanguageItem[getCurrentEntry()]!)
        
        previousTranslitString = ""
        if currentQuizLanguage.transLitItem.count > 0 {
            previousTranslitString = currentQuizLanguage.transLitItem[getCurrentEntry()]!
        }
        
        if (currentQuizLanguage.sourceLanguage == "Sanskrit" || currentQuizLanguage.sourceLanguage == "Hindi" )  && currentQuizLanguage.bPhonetic {
            
            //var sIndex:UInt16 = 0
            
            
            previous += "  "
            
            
            
            //  var  i:Int = 0
            for i in  0 ..< previousSourceLanguageString.utf16.count {
                
                let index =  previousSourceLanguageString.utf16.index(previousSourceLanguageString.utf16.startIndex, offsetBy: i)
                //sIndex = previousSourceLanguageString.utf16[index]
                
                var sIndex = Int(previousSourceLanguageString.utf16[index])
                sIndex -= 0x900
                
                
                if sIndex > 0 && sIndex < 128 {
                    if  (i + 1 ) ==  previousSourceLanguageString.utf16.count {
                        previous += languageData.Sanskrit_Table[Int(sIndex)]
                    } else {
                        
                        let index2 =  previousSourceLanguageString.utf16.index(previousSourceLanguageString.utf16.startIndex, offsetBy: i + 1)
                        let nextChar :UInt16 = previousSourceLanguageString.utf16[index2]
                        if nextChar == 0x94d || ( nextChar >= 0x93e && nextChar <= 0x94c) {
                            previous += languageData.Sanskrit_Table2[Int(sIndex)]
                        } else {
                            previous += languageData.Sanskrit_Table[Int(sIndex)]
                        }
                    }
                    
                }
            }
        }
        
        if currentQuizLanguage.bPhonetic {
            if currentQuizLanguage.bKana {
                if currentQuizLanguage.transLit2Item.count > 0 {
                    previousTranslitString = currentQuizLanguage.transLit2Item[getCurrentEntry()]!
                }
            }
            previous += "   \(previousTranslitString)"
        } else if currentQuizLanguage.bKana {
            if currentQuizLanguage.transLit2Item.count > 0 {
                previousTranslitString = currentQuizLanguage.transLit2Item[getCurrentEntry()]!
                previous += "   \(previousTranslitString)"
            }
        }
        
        curLang.localCounter.Next()
        if getCurrentEntry() == -1 {
            status = "Quiz has finished"
            currentIndex -= 1
            currentValue = String(currentIndex)
            return
        }
        //   checkForExtraInfo()
        if (currentQuizLanguage.bVerbose == true) {
            question = LanguageUtility.publishWordVerbose(outString: curLang.sourceLanguageItem[getCurrentEntry()]!)
        }
        else {
            question = LanguageUtility.publishSourceAndTranslit(itemKey: getCurrentEntry(), outString: curLang.sourceLanguageItem[getCurrentEntry()]!)
         //   question = LanguageUtility.publishWord(outString: curLang.sourceLanguageItem[getCurrentEntry()]!)
        }
        //answer = ""
        retries = 2
        
    }
    
    func displayScore() {
        
        score = "\(currentQuiz.rights)  right,  \(currentQuiz.wrongs)  wrong,  \(currentQuiz.guesses) guesses - \(currentQuiz.percentage)%"
        //nBest rights \(currentQuiz.bestRights)  Best  Wrongs \(currentQuiz.bestWrongs)"
    }
    
    

    
    
 
    
    
    func startQuiz(type: quizType) {
        
        
        //    let targetLanguagePosition = 2
        //     let sourceLanguagePosition = 1
        
        let curLang = currentQuizLanguage
        curLang.curIndex = 0
        let curQuiz = currentQuiz
        
        curQuiz.guesses = 0
        curQuiz.rights = 0
        curQuiz.wrongs = 0
        curQuiz.percentage = 0
        curQuiz.reset()
        curLang.levelInQuiz.removeAll()
        curQuiz.numEntriesInLevel = 0
        curQuiz.qType = .written
        
        
        currentQuiz.maxMissed = 0
        if type != .missed {
            currentQuiz.missedQuestions.removeAll()
            currentQuiz.correctAnswers.removeAll()
 //           currentQuiz.levelChoiceEntries.removeAll()
            curQuiz.bMissedQuiz = false
        } else {
            curQuiz.bMissedQuiz = true
        }
        
        
        //curLang.bHasLevels = false
        if type == .missed {
            curLang.localCounter.setBoundarySize(boundarySize: curQuiz.missedQuestions.count)
            curQuiz.numInQuiz = curQuiz.missedQuestions.count
//        } else if curLang.bHasLevels && curLang.selectedItems.count > 0 {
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
   //             numWords = String(curQuiz.numEntriesInLevel)
   //             return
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
            curLang.localCounter.bRandom = curQuiz.bRandomOn
            curLang.localCounter.setBoundarySize(boundarySize: curLang.numEntries)
            
            curQuiz.numInQuiz = curLang.numEntries
        }
        

        if type == .missed {
            numWords = String(curQuiz.missedQuestions.count)
        } else if curQuiz.levelChoiceEntries.count > 0 {
                curQuiz.numEntriesInLevel = curQuiz.levelChoiceEntries.count
                numWords = String(curQuiz.numEntriesInLevel)
        } else if curLang.bHasLevels && curLang.selectedItems.count > 0 {
            numWords = String(curQuiz.numEntriesInLevel)
        } else {
            numWords = String(curLang.numEntries)
        }
        retries = 2
    //    question = LanguageUtility.publishWord(outString: currentQuizLanguage.sourceLanguageItem[getCurrentEntry()]!)
        question = LanguageUtility.publishSourceAndTranslit(itemKey: getCurrentEntry(), outString: curLang.sourceLanguageItem[getCurrentEntry()]!)
        //   guess.becomeFirstResponder()
        currentIndex = 1
        currentValue = String(currentIndex)
        //  checkForExtraInfo()
        
    }
    
}



//  let localCounter = entryCounter(bRand: true, boundarySize: 10, newMode: .guaramteed)


func resumeQuiz(type: quizType) {


//    let targetLanguagePosition = 2
//     let sourceLanguagePosition = 1
    
     let curLang = currentQuizLanguage
     curLang.curIndex = quizCurrentIndex
     let curQuiz = currentQuiz
//     answer.text = ""
//     guess.text = ""
//     previous.text = ""
    
    curQuiz.guesses = 0
    curQuiz.rights = 0
    curQuiz.wrongs = 0
    curQuiz.percentage = currentQuiz.percentage
 //   curLang.levelInQuiz.removeAll()
 //   curQuiz.numEntriesInLevel = 0
    curQuiz.qType = .written


    currentQuiz.maxMissed = 0
    if type != .missed {
        currentQuiz.missedQuestions.removeAll()
        currentQuiz.correctAnswers.removeAll()
 //       currentQuiz.levelChoiceEntries.removeAll()
        curQuiz.bMissedQuiz = false
    } else {
        curQuiz.bMissedQuiz = true
    }

    
    //curLang.bHasLevels = false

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

        curLang.localCounter.bRandom = curQuiz.bRandomOn
        curLang.localCounter.setBoundarySize(boundarySize: curLang.numEntries)

        curQuiz.numInQuiz = curLang.numEntries

    

//    if type == .missed {
//        numberInQuiz.text = String(curQuiz.missedQuestions.count)
//    } else if curLang.bHasLevels && curLang.selectedItems.count > 0 {
//        numberInQuiz.text = String(curQuiz.numEntriesInLevel)
//    } else {
//        numberInQuiz.text = String(curLang.numEntries)
//    }
//    retries = 2
//    question.text = LanguageUtility.publishWord(outString: currentQuizLanguage.sourceLanguageItem[getCurrentEntry()]!)
//    guess.becomeFirstResponder()
//    currentIndex = 1
//    currentItemNum.text = String(currentIndex)
//    checkForExtraInfo()

}




func mySubstring(_ str: String, _ index: Int) -> String {
    let range = str.index(str.startIndex, offsetBy: index) ..< str.endIndex
    return String(str[range])
    
}

func myCharFromIndex(_ str: String, _ index: Int) ->Character {
    let range = str.index(str.startIndex, offsetBy: index) ..< str.endIndex
    let tempStr:String = String(str[range])
    return tempStr.first!
}

func compareWords(template: String, candidate: String, orgCanidate: String,
                           bCurrentlyMatched: Bool = true) -> Bool {
    
    bInBracket = false
    if candidate == "" {
        return  false
    } else {
        return compareWordsRecursive(template: template, candidate: candidate, orgCanidate: orgCanidate)
        
    }
}
var  bInBracket: Bool  = false

func compareWordsRecursive(template: String, candidate: String, orgCanidate: String,
                           bCurrentlyMatched: Bool = true) -> Bool {
    
    var bMatch:Bool = true
    
    var curTemplate:String = template
    var curCandidate:String = candidate
    
    var index:Int = 0
   // var myIndex:String.Index = template.startIndex
    var candIndex:Int = 0
    
    for tempChar in template {
        switch tempChar {
        case "|":
            if index == 0 {
                bMatch = bCurrentlyMatched
            }
            if bMatch {
                if !bInBracket  {
                    return bMatch
                }
                curTemplate = mySubstring(template, index + 1)
                curCandidate = mySubstring(curCandidate, candIndex)
                bMatch = compareFromSeparator(template: curTemplate, candidate: curCandidate, orgCandidate: orgCanidate, bCurrentlyMatched: bMatch)
                return bMatch
            }
            curTemplate = mySubstring(template, index + 1)
            bMatch = compareFromSeparator(template: curTemplate, candidate: curCandidate, orgCandidate: orgCanidate, bCurrentlyMatched: bMatch)
            return bMatch
        case "]":
            bInBracket = false
            curTemplate = mySubstring(template, index + 1)
            curCandidate = mySubstring(curCandidate, candIndex)
            if curTemplate.count == 0 && curCandidate.count == 0 {
                return bMatch
            }
            bMatch = compareWordsRecursive(template: curTemplate, candidate: curCandidate, orgCanidate: orgCanidate,
                bCurrentlyMatched: bMatch)
            return bMatch
        case "}":
            curTemplate = mySubstring(template, index + 1)
            if bMatch == false {
                curCandidate = orgCanidate // reset candidate to before curly brace
            } else {
                curCandidate = mySubstring(curCandidate, candIndex)
            }
            bMatch = compareWordsRecursive(template: curTemplate, candidate: curCandidate, orgCanidate: orgCanidate,
                bCurrentlyMatched: bMatch)
            return bMatch
        case "[":
        bInBracket = true
            if bMatch == false {
                break
            }
            curTemplate = mySubstring(template, index + 1)
            curCandidate = mySubstring(curCandidate, candIndex)
            bMatch = compareWordsRecursive(template: curTemplate, candidate: curCandidate, orgCanidate: orgCanidate,
                bCurrentlyMatched: bMatch)
            return bMatch
        case "{":
            curTemplate = mySubstring(template, index + 1)
            if bMatch {
                curCandidate = mySubstring(curCandidate, candIndex)
            }
            bMatch = compareFromCurlyBrace(template: curTemplate, candidate: curCandidate, orgCandidate: orgCanidate,
                                           bOrgMatch: bMatch)
            return bMatch
        default:
            if candIndex >= candidate.count {
                bMatch = false  // candidate is too short
            }
            if bMatch == false {
                break   // can't change back to true in string
            }
          
            if compareCharacters(template: tempChar, candidate: myCharFromIndex(candidate, candIndex))  {
                bMatch = true
            } else {
                bMatch = false
            }
            break
        }
        index += 1
        if bMatch {
            candIndex += 1
        }
    }
    if candidate.count > candIndex {   // candidate has extra characters
        bMatch = false
    }
    
    return bMatch
}

func compareFromSeparator(template: String, candidate: String, orgCandidate: String,
                          bCurrentlyMatched: Bool = false) -> Bool {
    var bMatch:Bool = true
    
    var curTemplate:String = template
    var curCandidate:String = candidate
    
    var index:Int = 0
    
    for tempChar in template {
        
        switch tempChar {
        case "|":
            curTemplate = mySubstring(template, index + 1)
            bMatch = compareFromSeparator(template: curTemplate, candidate: curCandidate, orgCandidate: orgCandidate, bCurrentlyMatched: bMatch)
            return bMatch
        case "]":
            bInBracket = false
            curTemplate = mySubstring(template, index + 1)
            bMatch = compareWordsRecursive(template: curTemplate, candidate: curCandidate, orgCanidate: orgCandidate)
            return bMatch
        case "{":
            curTemplate = mySubstring(template, index)
            bMatch = compareFromCurlyBrace(template: curTemplate, candidate: curCandidate, orgCandidate: orgCandidate,
                   bOrgMatch: bMatch)
            return bMatch
        case "}":
            curTemplate = mySubstring(template, index)
            bMatch = compareFromCurlyBrace(template: curTemplate, candidate: curCandidate, orgCandidate: orgCandidate
                , bOrgMatch: bMatch)
            return bMatch
        default:
            if bCurrentlyMatched {
                index += 1
                break;
            }
            bMatch = compareWordsRecursive(template: curTemplate, candidate: curCandidate, orgCanidate: orgCandidate)
            return bMatch
        }
    }
    
    return bMatch
}

func compareFromCurlyBrace(template: String, candidate: String, orgCandidate: String,
                           bOrgMatch: Bool) -> Bool  {
    
    var bEat:Bool = false
    var bMatch:Bool = true
    
    var curTemplate:String = template
    var curCandidate:String = candidate
    
    var index:Int = 0
    var candIndex:Int = 0
    
    for tempChar in template  {
        switch tempChar {
        case "|":
            bMatch = compareWordsRecursive(template: curTemplate, candidate: curCandidate, orgCanidate: orgCandidate)
            return bMatch
        case "]":
            bMatch = compareWordsRecursive(template: curTemplate, candidate: curCandidate, orgCanidate: orgCandidate)
            return bMatch
        case "}":
            curTemplate = mySubstring(template, index + 1)
            if bMatch == false {
                curCandidate = candidate  // reset candidate to before curly brace
                if curCandidate == "" && bOrgMatch == true {
                    bMatch = true   // it was already true and the curly brace didn't change that
                }
            } else {
                curCandidate = mySubstring(curCandidate, candIndex)
            }
            bMatch = compareWordsRecursive(template: curTemplate, candidate: curCandidate, orgCanidate: orgCandidate, bCurrentlyMatched: bMatch)
            return bMatch
        case "[":
            curTemplate = mySubstring(template, index)
            curCandidate = mySubstring(curCandidate, candIndex)
            bMatch = compareWordsRecursive(template: curTemplate, candidate: curCandidate, orgCanidate: orgCandidate)
            return bMatch
        case "{":
            if bEat {
                break
            }
            curTemplate = mySubstring(template, index + 1)
            if candIndex >= candidate.count {
                return true
            }
            curCandidate = mySubstring(curCandidate, candIndex)
            bMatch = compareFromCurlyBrace(template: curTemplate, candidate: curCandidate, orgCandidate: orgCandidate,
                       bOrgMatch: bMatch)
            return bMatch
        default:
            if bEat {
                break
            }
            if candIndex >= candidate.count {
                bMatch = false
                break
            }
            if compareCharacters(template: tempChar, candidate: myCharFromIndex(candidate, candIndex)) {
                candIndex += 1
                bMatch = true
            } else {
                bEat = true
                bMatch = false
            }
            break
        }
        index += 1
    }
    return bMatch
}

func compareCharacters(template: Character, candidate: Character) -> Bool {
    
    var bMatch:Bool = false
    
    if currentQuizLanguage.bNoVowelMarks {
        let vowel:Character = LanguageUtility.deleteVowelMarks(char: template)
        let cand:Character = LanguageUtility.deleteVowelMarks(char: candidate)
        if vowel == "0" {
            bMatch = false
        } else if vowel.lowercased() == cand.lowercased() {
            bMatch = true
        } else {
            bMatch = false
        }
        
    }
    if template.lowercased()  == candidate.lowercased() {
        bMatch = true
    }
    
    return bMatch
}

//func getCurrentEntry() -> Int {
//    var error:Int
//    
//    error = currentQuizLanguage.localCounter.get()
//    if error == -1 {
//        return error
//    }
//    if currentQuiz.bMissedQuiz {
//        let index:Int = currentQuizLanguage.localCounter.get()
//        return currentQuiz.missedQuestions[index]!
//    }
//    if currentQuizLanguage.bHasLevels && currentQuizLanguage.selectedItems.count > 0 {
//        let index:Int = currentQuizLanguage.localCounter.get()
//        return currentQuiz.levelChoiceEntries[index]!
//    } else {
//        return currentQuizLanguage.localCounter.get()
//    }
//    
//}


