//
//  MatchingView.swift
//  LangbuiderTwo
//
//  Created by John Merrill on 5/15/26.
//

import SwiftUI
import Combine

struct UserButtonMatching: View {
    let title: String

    init(_ title: String) {
        self.title = title
    }

    var body: some View {
        HStack {
            Text(title)
                .font(.caption2)
                .fontWeight(.light)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 2)
        .foregroundColor(Color.blue)
        .background(Color.gray.opacity(0.15))
        .cornerRadius(40)
    }
}


struct MatchingView: View {
    @StateObject private var vm = MatchingViewModel()
    @State private var showSheet = false
    @Environment(\.dismiss) private var dismiss
    @State private var showExitConfirm = false
    @EnvironmentObject var studyVM: StudyViewModel
    enum StudyRoute: Hashable {
        case missed
        case correct
        case all
    }
    @State private var route: StudyRoute?
    @State private var hasLoaded = false
    
    var body: some View {
        VStack {
            HStack {
                UserButton("Save")
                    .font(.caption2)
                    .onTapGesture {
                        dismiss()
                    }
                    .padding(.leading, 20)
                Spacer()
//
//                Spacer()
//                Spacer()
                Text("Matching")
                    .font(.title)
                    .fontWeight(.bold)
                //       .padding(.bottom, 10)
                Spacer()
                   // .padding(.horizontal)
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

            HStack {
                
                Text(vm.currentValue)
                    .font(.footnote)
                    .padding(.horizontal)
              //  Spacer()
                Text(vm.score)
                    .font(.caption2)
           //     Spacer()
                Text(vm.numWords)
                    .font(.footnote)
                    .padding(.horizontal)
            }
            HStack {
                Spacer()
                UserButtonMatching("Clear")
                    .font(.caption2)
                    .onTapGesture{
                        vm.clearMatches()
                    }
                //    .padding(.horizontal)
                Spacer()
                UserButtonMatching("Check")
                    .font(.caption2)
                    .onTapGesture {
                        vm.gradeMatches()
                    }
                  //  .padding(.horizontal)
                Spacer()
                UserButtonMatching("Next")
                    .onTapGesture {
                        vm.nextGroup()
                    }
                    .font(.caption2)
                  //  .padding(.horizontal)
                Spacer()
                UserButtonMatching("Solve")
                    .onTapGesture {
                        vm.solveGroup()
                    }
                    .font(.caption2)
                    //.padding(.horizontal)
                Spacer()
            }
  //          Spacer()           // your top bar here

            MatchingArea(vm: vm)

            // your bottom bar here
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
                vm.startQuiz(type: .normal)
                vm.loadMatching()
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
        
//        .onAppear {
//         //   vm.loadNewRound(from: globalWordList)
//        }
}




struct MatchingArea: View {
    @ObservedObject var vm: MatchingViewModel

    var body: some View {
        ZStack {
            // Lines behind the items
            
            MatchingLinesView(vm: vm)
//            MatchingLinesView(matches: vm.confirmedMatches,
//                              leftFrames: vm.leftFrames,
//                              rightFrames: vm.rightFrames)

            HStack(alignment: .top, spacing: 32) {

                // LEFT COLUMN
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(vm.leftItems.indices, id: \.self) { index in
                        MatchingItemView(
                            text: vm.leftItems[index],
                            isSelected: vm.selectedLeft == index
                        )
                        .background(
                            GeometryReader { geo in
                                Color.clear
                                    .onAppear {
                                        vm.leftFrames[index] = geo.frame(in: .named("matchingArea"))
                                    }
                                    .onChange(of: geo.frame(in: .named("matchingArea"))) { newValue in
                                        vm.leftFrames[index] = newValue
                                    }
                            }
                        )
                        .onTapGesture {
                            vm.selectLeft(index)
                        }
                    }
                }

                // RIGHT COLUMN
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(vm.rightItems.indices, id: \.self) { index in
                        MatchingItemView(
                            text: vm.rightItems[index],
                            isSelected: vm.selectedRight == index
                        )
                        .background(
                            GeometryReader { geo in
                                Color.clear
                                    .onAppear {
                                        vm.rightFrames[index] = geo.frame(in: .named("matchingArea"))
                                    }
                                    .onChange(of: geo.frame(in: .named("matchingArea"))) { newValue in
                                        vm.rightFrames[index] = newValue
                                    }
                            }
                        )
                        .onTapGesture {
                            vm.selectRight(index)
                        }
                    }
                }
            }
            .padding(.horizontal)
        }
        .coordinateSpace(name: "matchingArea")
        
    }
    
}


struct MatchingArea_Previews: PreviewProvider {
    static var previews: some View {
        let vm = MatchingViewModel()

        // Sample data for preview
        vm.leftItems = ["反感", "十分", "率いる", "軍", "高速", "高速"]
        vm.rightItems = ["antipathy", "10 minutes left to go", "to lead", "war", "high speed",  "low speed"]

        vm.leftFrames = Array(repeating: .zero, count: vm.leftItems.count)
        vm.rightFrames = Array(repeating: .zero, count: vm.rightItems.count)

        return MatchingArea(vm: vm)
            .padding()
            .previewLayout(.sizeThatFits)
    }
}

//
//#Preview {
//    MatchingArea()
//}


class MatchingViewModel: ObservableObject {
    
    @Published var currentValue = "1-10"
    @Published var numWords = "99"
    @Published var score = "100 right 100 wrong 50%"
    
    @Published var leftItems: [String] = []
    @Published var rightItems: [String] = []
    
    @Published var leftItemKeys: [Int] = []
    @Published var rightItemKeys: [Int] = []
    
    @Published var selectedLeft: Int? = nil
    @Published var selectedRight: Int? = nil
    
    @Published var confirmedMatches: [(Int, Int)] = []
    
    @Published var leftFrames: [CGRect] = []
    @Published var rightFrames: [CGRect] = []
    @Published var gradedMatches: [(left: Int, right: Int, correct: Bool)] = []
    @Published var hasChecked = false
    @Published var hasSolved = false
    
    init() {
        // You can set up your items here
        leftItems = ["反感", "十分", "率いる", "軍", "高速", "反感", "十分", "率いる", "軍", "高速"]
        rightItems = ["antipathy", "10 minutes", "to lead", "war", "high speed", "antipathy", "10 minutes left to go still", "to lead", "war", "high speed"]
        
        // Initialize frames to match item count
        leftFrames = Array(repeating: .zero, count: leftItems.count)
        rightFrames = Array(repeating: .zero, count: rightItems.count)
    }
    
    func selectLeft(_ index: Int) {
        selectedLeft = index
        tryMatch()
    }
    
    func selectRight(_ index: Int) {
        selectedRight = index
        tryMatch()
    }
    
    private func tryMatch() {
        guard let l = selectedLeft, let r = selectedRight else { return }
        
        // 1. Remove any match that already uses this left index
        confirmedMatches.removeAll { $0.0 == l }
        
        // 2. Remove any match that already uses this right index
        confirmedMatches.removeAll { $0.1 == r }
        
        // 3. Add the new match
        confirmedMatches.append((l, r))
        
        // 4. Clear selection
        selectedLeft = nil
        selectedRight = nil
    }
    
    
    func clearMatches()
    {
        confirmedMatches = []
        selectedLeft = nil
        selectedRight = nil
        
        
    }
    
    var currentIndex:Int =  0
    //   var matchLine = [Int: Line]()
    var matchToLine = [Int:Int]()
    
    func isMatchCorrect(left: Int, right: Int) -> Bool {
        answerKey[left] == right
    }
    
    func gradeMatches() {
        
        if hasChecked == true {
            return
        }
        gradedMatches = confirmedMatches.map { (l, r) in
            let correct = answerKey[l] == r
            return (left: l, right: r, correct: correct)
        }
        var attempted = [Bool]()
        attempted = Array(repeating: false, count: 10)
        
        for (l, r, isCorrect) in gradedMatches {
            let leftWord = leftItems[l]
            let rightWord = rightItems[r]
      
            if hasSolved == false {
                if isCorrect {
                    currentQuiz.correctAnswers[currentQuiz.rights] = rightItemKeys[r]
                    currentQuiz.rights += 1
                    attempted[r] = true
                    //    currentIndex += 1
                    
                } else {
                    currentQuiz.missedQuestions[currentQuiz.wrongs] = rightItemKeys[r]
                    currentQuiz.wrongs += 1
                    attempted[r] = true
                    //    currentIndex += 1
                }
            }
        }
        // find the non matches. They are misses
        if hasSolved == false {
            for i in 0..<answerKey.count {
                if attempted[i] == false {
                    currentQuiz.missedQuestions[currentQuiz.wrongs] = leftItemKeys[i]
                    currentQuiz.wrongs += 1
                    
                }
            }
        }
        
        currentIndex += 10

        currentQuiz.percentage = Int((Double(currentQuiz.rights) / Double(currentIndex))  * 100)

        score = "\(currentQuiz.rights) right,  \(currentQuiz.wrongs) wrong, score = \(currentQuiz.percentage)% "
        hasChecked = true
    }
    
    
    func nextGroup() {

        loadNewRound()
    }

    func  solveGroup() {

        
//        gradeMatches()
        clearMatches()
        doOver()
        for i in 0..<answerKey.count {
            selectLeft(i)
            //    tryMatch()
            selectRight(answerKey[i])
            tryMatch()
        }
        hasSolved = true
    }
        
    

    enum ItemType {
        case source
        case target
    }
    
    enum Score {
        case unanswered
        case right
        case wrong
        case scored
    }
    
    let matchCounter = entryCounter(bRand: true, boundarySize: 10, newMode: .guaranteed)
    let scrambleCounter = entryCounter(bRand: true, boundarySize: 10, newMode: .guaranteed)
    
    var currentSource:Int = -1
    var currentTarget:Int = -1
    
    var answerKey =  [Int]()
    var scoreKey = [Score]()
    
    var itemCount:Int = 0
    var currentEnd:Int = 10
    
    func loadNewRound() {
        hasChecked = false
        hasSolved = false
        confirmedMatches.removeAll()
        gradedMatches.removeAll()
        if currentQuiz.matchCurrentStart == 0 {
            currentQuiz.matchCurrentStart = 1
        }
        else {
            currentQuiz.matchCurrentStart += 10
            currentEnd += 10
        }
        if currentEnd > itemCount{
            currentEnd = itemCount
        }
           
        currentValue = "\(currentQuiz.matchCurrentStart) - \(currentEnd)"
        loadMatch();

    }
    
    func doOver() {
        hasChecked = false
        hasSolved = false
        confirmedMatches.removeAll()
        gradedMatches.removeAll()
    }
    
    
    func loadMatching() {
        

        
        if currentQuizLanguage.bHasLevels && currentQuiz.levelChoiceEntries.count > 0 {
            itemCount = currentQuiz.levelChoiceEntries.count
        } else {
            itemCount = currentQuizLanguage.sourceLanguageItem.count
        }
        numWords = "\(itemCount)"
        
        matchCounter.setBoundarySize(boundarySize: itemCount)
        
        if (!currentQuiz.bMatchCounterInitialized)
        {
            matchCounter.setBoundarySize(boundarySize: itemCount)
            currentQuiz.bMatchCounterInitialized = true;
        }
        
        matchCounter.setBoundarySize(boundarySize: itemCount)
        
        if (!currentQuiz.bMatchCounterInitialized)
        {
            matchCounter.setBoundarySize(boundarySize: itemCount)
            currentQuiz.bMatchCounterInitialized = true;
        }
        loadNewRound()
        


    }
    
    
    var answerItem = [Int]()
    

    
    func loadMatch() {

        // Reset state
        leftItems = Array(repeating: "", count: 10)
        rightItems = Array(repeating: "", count: 10)
        leftItemKeys = Array(repeating: 0,  count: 10)
        rightItemKeys = Array(repeating: 0, count: 10)
        
        answerKey = []
        scoreKey = []

        // This matches UIKit: index by i (0–9), not iCount
        var targetItems = Array(repeating: "", count: 10)

        var iCount = 0

        // Build LEFT side and UNSCRAMBLED RIGHT side
        for i in 0..<10 {

            let index = matchCounter.get()
            if index == -1 { break }
            matchCounter.Next()

            let itemKey: Int = {
                if currentQuizLanguage.bHasLevels && !currentQuizLanguage.selectedItems.isEmpty {
                    return currentQuiz.levelChoiceEntries[index]!
                } else {
                    return index
                }
            }()

            // Build LEFT string (source)
            var source = LanguageUtility.publishWord(outString: currentQuizLanguage.sourceLanguageItem[itemKey]!)

            if currentQuizLanguage.bVerbose {
                source = LanguageUtility.publishWordVerbose(outString: currentQuizLanguage.sourceLanguageItem[itemKey]!)
            }

            if currentQuizLanguage.bPhonetic && !currentQuizLanguage.transLitItem.isEmpty {
                if currentQuizLanguage.bKana && !currentQuizLanguage.transLit2Item.isEmpty {
                    source += "  " + LanguageUtility.publishWord(outString: currentQuizLanguage.transLit2Item[itemKey]!)
                } else {
                    source += "  " + LanguageUtility.publishWord(outString: currentQuizLanguage.transLitItem[itemKey]!)
                }
            } else if currentQuizLanguage.bPhonetic &&
                        (currentQuizLanguage.sourceLanguage == "Sanskrit" ||
                         currentQuizLanguage.sourceLanguage == "Hindi") {
                source += "  " + LanguageUtility.phoneticSanskrit(
                    nativeString: LanguageUtility.publishWord(outString: currentQuizLanguage.sourceLanguageItem[itemKey]!)
                )
            } else if currentQuizLanguage.bKana && !currentQuizLanguage.transLit2Item.isEmpty {
                source += "  " + LanguageUtility.publishWord(outString: currentQuizLanguage.transLit2Item[itemKey]!)
            }

            // UIKit used: LeftX.setTitle(sourceString)
            leftItems[i] = source
            leftItemKeys[i] = itemKey

            // Build RIGHT string (target)
            let target: String = {
                if currentQuizLanguage.bVerbose {
                    return LanguageUtility.publishWordVerbose(outString: currentQuizLanguage.targetLanguageItem[itemKey]!)
                } else {
                    return LanguageUtility.publishWord(outString: currentQuizLanguage.targetLanguageItem[itemKey]!)
                }
            }()

            // UIKit used: targetScrambleItem[i] = ...
            targetItems[i] = target

            iCount += 1
        }




        if iCount == 0 { return }

        // Scramble only the valid range
        scrambleCounter.setBoundarySize(boundarySize: iCount)

        // Build RIGHT side (scrambled) + answerKey
//        for i in 0..<iCount {
//
//            let index = scrambleCounter.get()
//            if index == -1 { break }
//            scrambleCounter.Next()
//
//            // UIKit used: RightX.setTitle(targetScrambleItem[index])
//            rightItems[i] = targetItems[index]
//
//            // UIKit used: answerKey.append(index)
//            answerKey.append(index)
        answerKey = Array(repeating: -1, count: iCount)
        rightItems = Array(repeating: "", count: 10)

        for leftIndex in 0..<iCount {
            let rightIndex = scrambleCounter.get()   // random unused 0–9
            scrambleCounter.Next()

            // Place the item from leftIndex into the scrambled rightIndex
            rightItems[rightIndex] = targetItems[leftIndex]
            rightItemKeys[rightIndex] = leftItemKeys[leftIndex]

            // Store the mapping: left row -> right row
            answerKey[leftIndex] = rightIndex
        }

            scoreKey.append(.unanswered)
   }
    


    
    
    
    
    func clearScreenEntries() {
        
        for i in 0 ..< 10 {
            leftItems[i] = ""
            rightItems[i] = ""
            
        }
    }
    
    
    
    func targetItemTaapped(lineNum: Int) {
        currentTarget = lineNum
        //       drawMatchLine()
    }
    
    func sourceItemTapped(lineNum: Int) {
        currentSource = lineNum
        //       drawMatchLine()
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
        curQuiz.bMatchCounterInitialized = false
        curQuiz.matchCurrentStart = 0
        curQuiz.qType = .matching
        
        
        currentQuiz.maxMissed = 0
        if type != .missed {
            currentQuiz.missedQuestions.removeAll()
            //        currentQuiz.levelChoiceEntries.removeAll()
            curQuiz.bMissedQuiz = false
        } else {
            curQuiz.bMissedQuiz = true
        }
        score = "\(currentQuiz.rights) right,  \(currentQuiz.wrongs) wrong, score = 0 %"
        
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
        
        //      question = LanguageUtility.publishWord(outString: currentQuizLanguage.sourceLanguageItem[getCurrentEntry()]!)
        
        
    }
    
    
    
}
    
    
    
    
    struct MatchingItemView: View {
        let text: String
        let isSelected: Bool
        
        var body: some View {
            Text(text)
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(isSelected ? Color.blue.opacity(0.25)
                            : Color(.systemGray6))
                .cornerRadius(8)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(isSelected ? Color.blue.opacity(0.6)
                                : Color.clear, lineWidth: 1)
                )
        }
    }
    
struct MatchingLinesView: View {
    @ObservedObject var vm: MatchingViewModel

    var body: some View {
        Canvas { context, size in

            // Convert frames → points
//            let leftPoints = vm.leftFrames.map { CGPoint(x: $0.midX, y: $0.midY) }
//            let rightPoints = vm.rightFrames.map { CGPoint(x: $0.midX, y: $0.midY) }
            
            let leftPoints = vm.leftFrames.map { frame in
                CGPoint(x: frame.maxX, y: frame.midY)
            }

            let rightPoints = vm.rightFrames.map { frame in
                CGPoint(x: frame.minX, y: frame.midY)
            }


            if vm.hasChecked {
                // Draw graded lines
                for match in vm.gradedMatches {
                    let color = match.correct ? Color.green : Color.red

                    context.stroke(
                        Path { path in
                            path.move(to: leftPoints[match.left])
                            path.addLine(to: rightPoints[match.right])
                        },
                        with: .color(color),
                        lineWidth: 3
                    )
                }
            } else {
                // Draw normal lines
                for (l, r) in vm.confirmedMatches {
                    context.stroke(
                        Path { path in
                            path.move(to: leftPoints[l])
                            path.addLine(to: rightPoints[r])
                        },
                        with: .color(.blue),
                        lineWidth: 3
                    )
                }
            }
        }
    }
}


