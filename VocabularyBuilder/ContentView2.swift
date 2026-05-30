//
//  LangHomeView3.swift
//  LangbuiderTwo
//
//  Created by John Merrill on 5/6/26.
//

import SwiftUI


struct TestButton: View {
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
                    .font(.title3)
                Spacer()
                Image(systemName: "chevron.right")
            }
        

            .padding()
            .foregroundColor(Color.blue)
            .background(Color.gray.opacity(0.15))
            .cornerRadius(40)
       // }
    }
}

struct UserButton5: View {
    let title: String

    init(_ title: String) {
        self.title = title
    }

    var body: some View {
        Button {
            // mock
        } label: {
            HStack {
                Text(title)
                    .fontWeight(.medium)
                    .font(.subheadline)
               // Spacer()
               // Image(systemName: "chevron.right")
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(Color.gray.opacity(0.15))
            .cornerRadius(40)
        }
    }
}


struct UserButton: View {
    let title: String

    init(_ title: String) {
        self.title = title
    }

    var body: some View {
        HStack {
            Text(title)
                //.font(.headline)
                .fontWeight(.medium)
                .font(.footnote)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .foregroundColor(Color.blue)
        .background(Color.gray.opacity(0.15))
        .cornerRadius(40)
    }
}





struct BottomIcon: View {
    let title: String
    let systemImage: String

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: systemImage)
            Text(title)
        }
        .foregroundColor(.primary)
        .frame(maxWidth: .infinity)
    }
}





struct ContentView2: View {
    let initialFrom: String
    let initialTo: String
    @State private var showLanguageView = false
    @State private var showUserTestsView = false
    @State private var returnedFromUserTests = false
    @State private var returnedString: String = ""
    @State private var showQuizView = false
    @State private var showMultipleChoiceView = false
    @State private var showMatchingView = false
    @State private var showCategoryView = false
//    @State private var showSettings = false
    @State private var showSheet = false
    @State private var fromLanguage = "None"
    @State private var toLanguage = "English"
    @EnvironmentObject var studyVM: StudyViewModel
    @State private var selectedCategories = Set<String>()
    @EnvironmentObject var vm: StudyVM
    @State private var showingFullText = false
    @State private var showWarning = false
    @State private var warningMessage = ""
    @State private var showToast = false
   // @State private var currentQuizLanguage = Language(source: "none")





    
    @StateObject private var viewModel = StudyViewModel()


    var body: some View {
        NavigationStack {

            ScrollView {
                VStack(spacing: 28) {
                    
                    //            VStack(spacing: 28) {
                    
                    // MARK: Title Row
                    HStack {
                        VStack {
                            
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
                            
                            Spacer()
                            Text("Language Builder")
                                .font(.largeTitle)
                                .fontWeight(.bold)
                            
                            
                        }
                        .padding(.horizontal)
                        
                    }
                    // MARK: Swap Translation Direction
                    HStack {
                        Text("\(fromLanguage) → \(toLanguage)")
                            .font(.title2)
                            .fontWeight(.semibold)
                        
                        Spacer()
                        
                        Image(systemName: "arrow.left.arrow.right")
                            .font(.title2)
                            .onTapGesture {
                                swapLanguages()
                            }
                    }
                    .padding(.horizontal)
                    
                    // MARK: Vocabulary Tests
                    VStack(alignment: .leading, spacing: 3) {
                        
                        Text("Vocabulary Tests")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        
                        
                        
                        GuardedNavButton(
                            title: "Written Test",
                            icon: "pencil",
                            destination: QuizView(),
                            isLanguageLoaded: currentQuizLanguage.sourceLanguage != "none" && currentQuizLanguage.bInvalidQuiz == false,
                            showWarning: $showWarning,
                            warningMessage: $warningMessage
                        )
                        
                        GuardedNavButton(
                            title: "Multiple Choice",
                            icon: "checkmark.circle",
                            destination: MultipleChoiceView(),
                            isLanguageLoaded: currentQuizLanguage.sourceLanguage != "none" && currentQuizLanguage.bInvalidQuiz == false,
                            showWarning: $showWarning,
                            warningMessage: $warningMessage
                        )
                        
                        GuardedNavButton(
                            title: "Matching",
                            icon: "square.grid.2x2",
                            destination: MatchingView(),
                            isLanguageLoaded: currentQuizLanguage.sourceLanguage != "none" && currentQuizLanguage.bInvalidQuiz == false,
                            showWarning: $showWarning,
                            warningMessage: $warningMessage
                        )
                        
                        
                        
                        
                        //                    TestButton("Matching", "square.grid.2x2")
                    }
                    
                    //  Use to show current select catelgories
                    
                    VStack(spacing: 2)
                    {
                        Text(vm.selectedLevels.isEmpty
                             ? "All Categories"
                             : vm.selectedLevels.joined(separator: ", "))
                        .lineLimit(1)
                        .popover(isPresented: $showingFullText) {
                            VStack {
                                Text(vm.selectedLevels.isEmpty
                                     ? "All Categories"
                                     : vm.selectedLevels.joined(separator: ", "))
                                .padding()
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical:  true)                             }
                            .frame(maxWidth: 300)              // limit width
                            .background(.ultraThinMaterial)    // beautiful blur
                            .cornerRadius(16)
                            .shadow(radius: 10)
                            //.padding()
                            .presentationCompactAdaptation(.popover)
                        }
                        .onTapGesture {
                            showingFullText.toggle()
                        }
                        
                        .padding(.horizontal)
                        Text("\(vm.NumEntries)  Entries")
                            .font(.footnote)
                        
                        NavigationLink (destination:  StudyView(indexes: Array(currentQuiz.levelChoiceEntries.values).sorted())) {
                            UserButton("Show Vocabulary List")}
                        .font(.caption2)
                    }
                    // MARK: User Tests
                    VStack(alignment: .center, spacing: 4) {
                        Text("Create User Tests")
                            .font(.subheadline)
                        ZStack {
                            VStack {
                                
                                UserButton("Random \(currentQuizLanguage.randomTestSize) word User Test")
                                    .onTapGesture {
                                        if  currentQuizLanguage.sourceLanguage != "none" {
                                            newRandomTest()
                                            showFeedbackToast()
                                        }
                                    }
                                    .font(.caption2)
                                
                            }
                            
                            if showToast {
                                Text("Random Test Created")
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 10)
                                    .background(.thinMaterial)
                                    .cornerRadius(12)
                                    .shadow(radius: 4)
                                    .transition(.opacity)
                                    .zIndex(1)
                            }
                        }
                        
                        
                        UserButton("Make Test from User List")
                            .font(.caption2)
                        
                        
                        
                        
                    }
                    .padding(.horizontal)
                    
                    //       Spacer()
                    
                    // MARK: Bottom Navigation
                    HStack {
                        
                        Button {
                            showLanguageView = true
                        } label: {
                            BottomIcon(title: "Languages", systemImage: "globe")
                        }
                        .navigationDestination(isPresented: $showLanguageView) {
                            LanguageView()
                        }
                        
                        Button {
                            showCategoryView = true
                        } label: {
                            BottomIcon(title: "Categories", systemImage: "square.grid.2x2")
                        }
                        
                        Button {
                            showUserTestsView = true
                        } label: {
                            BottomIcon(title: "User Tests", systemImage: "person.text.rectangle")
                        }
                        //                    .navigationDestination(isPresented: $showUserTestsView) {
                        //                        UserTestsView(isPresented: $showUserTestsView)
                        //                    }
                        .navigationDestination(isPresented: $showUserTestsView) {
                            UserTestsView(
                                isPresented: $showUserTestsView,
                                didReturn: $returnedFromUserTests,
                                returnedString: $returnedString                        )
                        }
                        
                        
                        
                        
                        //  BottomIcon(title: "User Tests", systemImage: "person.text.rectangle")
                    }
                    .padding(.bottom, 60)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(.top, 20)   // <-- EXTRA SAFETY FOR PREVIEW DEVICES
            }
        }
        .alert("Warning", isPresented: $showWarning) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(warningMessage)
        }


        .onAppear {




            fromLanguage = currentQuizLanguage.sourceLanguage
            toLanguage = currentQuizLanguage.targetLanguage
            vm.selectedLevels.removeAll()
            if fromLanguage == "None" {
                warningMessage = "No language loaded."
                showWarning = true
            }
            
            

            
            vm.NumEntries = currentQuizLanguage.sourceLanguageItem.count


            
            
        }

        .onChange(of: showLanguageView) {

            if !showLanguageView {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    fromLanguage = currentQuizLanguage.sourceLanguage
                    toLanguage = currentQuizLanguage.targetLanguage
                    vm.selectedLevels.removeAll()
                    vm.NumEntries = currentQuizLanguage.sourceLanguageItem.count

                }
            }
        }

        .sheet(isPresented: $showCategoryView) {
            CategorySelectionView(items: buildCategoryItems(), selected: $vm.selectedLevels) {
               // vm.updateFilteredItems()
            

                // selectedCategories: Set<String> from CategorySelectionView
                LanguageUtility.findEntriesInLevel(selectedLevels: vm.selectedLevels)
                if (currentQuiz.levelChoiceEntries.count == 0){
                    vm.NumEntries = currentQuizLanguage.sourceLanguageItem.count
                } else {
                    vm.NumEntries = currentQuiz.levelChoiceEntries.count
                }
               // buildFilteredStudyItems(selectedLevels: selectedCategories)
                showCategoryView = false
            }
        }
//        .sheet(isPresented: $showSettings) {
//            SettingsView(
//                   deleteScores: LanguageUtility.deleteScores,
//                showMarkedEntries: LanguageUtility.showMarkedEntries,
//                deleteMarkedEntries: LanguageUtility.deleteMarkedEntries
//            )
//        }
        
        .onChange(of: showUserTestsView) { oldValue, newValue in
            if oldValue == true && newValue == false {
               // print("Returned string:", returnedString)
                if (returnedString != "") {
                    handleReturnFromUserTests(userTestName: returnedString)
                }
            }
        }




        .onChange(of: showQuizView) {
 //       .onChange(of: showQuizView) { active in
//            if !active {
//                let all =  buildStudyItems(filter: .all)
//                studyVM.items = all
//            }
            if currentQuizLanguage.bHasLevels && currentQuizLanguage.selectedItems.count > 0 {
                //  if currentQuiz.numEntriesInLevel == 0 {
                //LanguageUtility.findEntriesInLevel()
            }
        }



    }
    


    private func showFeedbackToast() {
        withAnimation {
            showToast = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            withAnimation {
                showToast = false
            }
        }
    }
    func handleReturnFromUserTests(userTestName :String) {
        vm.selectedLevels.removeAll()
        vm.selectedLevels.insert(userTestName)
        vm.NumEntries = currentQuizLanguage.sourceLanguageItem.count
        fromLanguage = currentQuizLanguage.sourceLanguage
        toLanguage = currentQuizLanguage.targetLanguage
    }
    
    func swapLanguages() {
        var tempString:String = ""
        var tempInt:Int = 0
        var tempEntry = [Int:String]()
        
        tempString  = currentQuizLanguage.targetLanguage
        currentQuizLanguage.targetLanguage = currentQuizLanguage.sourceLanguage
        currentQuizLanguage.sourceLanguage = tempString
        tempInt = currentQuizLanguage.targetLanguagePosition
        currentQuizLanguage.targetLanguagePosition = currentQuizLanguage.sourceLanguagePosition
        currentQuizLanguage.sourceLanguagePosition = tempInt
        for item in currentQuizLanguage.sourceLanguageItem {
            tempEntry[item.key] = item.value
        }
        for item in currentQuizLanguage.targetLanguageItem {
            currentQuizLanguage.sourceLanguageItem[item.key] = item.value
        }
        for item in tempEntry {
            currentQuizLanguage.targetLanguageItem[item.key] = item.value
        }
        fromLanguage = currentQuizLanguage.sourceLanguage
        toLanguage = currentQuizLanguage.targetLanguage
        

    }
    
    
    func newRandomTest() {
      
        
        let englishIndex: Int = LanguageUtility.findEnglishIndex(in: currentQuizLanguage.rawLanguageItem[0]!)
        // need to force English,  it is the only valid user test target for now
        var testString:String = currentQuizLanguage.sourceLanguage + ":\(currentQuizLanguage.sourceLanguagePosition):" + currentQuizLanguage.targetLanguage + ":\(englishIndex)" + ":usertest\n"
//        var testString:String = currentQuizLanguage.sourceLanguage + ":\(currentQuizLanguage.sourceLanguagePosition):" + currentQuizLanguage.targetLanguage + ":\(currentQuizLanguage.targetLanguagePosition):usertest\n"
        //  var index:Int = 0
          var numItems:Int = 0
        let listSize = currentQuizLanguage.randomTestSize
        let localCounter = entryCounter(bRand: currentQuiz.bRandomOn, boundarySize: 10, newMode: .guaranteed)
        localCounter.bRandom = true
        localCounter.setBoundarySize(boundarySize: currentQuizLanguage.numEntries)

        var currentCount:Int = localCounter.get()
          
        if listSize > currentQuizLanguage.numEntries {
            

            let alert = UIAlertController(title: "Quiz List Empty", message: nil, preferredStyle: .alert)
            let cancel = UIAlertAction(title: "Ok", style: .cancel, handler: nil)
            alert.addAction(cancel)
          
         //   present(alert, animated: true, completion: nil)


          

            return
         }

        for _ in 0 ..< currentQuizLanguage.randomTestSize {
           numItems += 1
            
            if currentQuizLanguage.selectedItems.count == 0 {
                testString += currentQuizLanguage.rawLanguageItem[currentCount]!
                testString += ":\(currentCount)"
                testString += "\n"
                
                localCounter.Next()
                currentCount = localCounter.get()
            } else {
            
                var bItemFound: Bool = false
            
                while !bItemFound {
                   let testItem = currentQuizLanguage.rawLanguageItem[currentCount]

                   for item in currentQuizLanguage.selectedItems {

                        var level:String
                        var levelsInItem:String = ""
                        if let index = item.firstIndex(of: " ") {
                            level = String(item.prefix(upTo: index))
                            if let index = testItem?.firstIndex(of: ":") {
                                levelsInItem = String((testItem?.prefix(upTo: index))!)
                            }
//                            if levelsInItem.containsCaseInsensitive(string: level) {
// 
//                                testString += currentQuizLanguage.rawLanguageItem[currentCount]!
//                                testString += "\n"
//                                bItemFound = true
//                            }
                        } else {
                             bItemFound = true  // shouldn't get here but don't want infinite loop if we do
                        }

                   }
                    localCounter.Next()
                    currentCount = localCounter.get()
                    if currentCount == -1 {
                        bItemFound = true
                        break
                    }
              }
          }
       }
            
            
          // testString += currentQuizLanguage.rawLanguageItem[currentCount]!

          //   testString += "\n"


          LanguageUtility.saveFile(fileName: "random test")
          LanguageUtility.performWrite(text: testString)
    }
    
    
    
}


    
#Preview {
    ContentView2(

        initialFrom: "Greek",
        initialTo: "English"
        )
}



struct GuardedNavButton<Destination: View>: View {
    let title: String
    let icon: String
    let destination: Destination
    let isLanguageLoaded: Bool

    @Binding var showWarning: Bool
    @Binding var warningMessage: String

    @State private var isActive = false

    var body: some View {
        VStack {
            Button {
                if isLanguageLoaded {
                    isActive = true
                } else {
                    warningMessage = "No language loaded."
                    showWarning = true
                }
                if currentQuizLanguage.bInvalidQuiz {
                    warningMessage = "Invalid Language Combination"
                    showWarning = true
                }
            } label: {
                TestButton(title, icon)
            }

            NavigationLink("", destination: destination, isActive: $isActive)
                .hidden()
        }
    }
}


