//
//  CommonTest.swift
//  LangbuiderTwo
//
//  Created by John Merrill on 5/17/26.
//

import SwiftUI


 
func getCurrentEntry() -> Int {
    var error:Int
    
    error = currentQuizLanguage.localCounter.get()
    if error == -1 {
        return error
    }
    if currentQuiz.bMissedQuiz {
        let index:Int = currentQuizLanguage.localCounter.get()
        return currentQuiz.missedQuestions[index]!
    }
    if currentQuizLanguage.bHasLevels &&
        currentQuiz.levelChoiceEntries.count > 0 {
        let index:Int = currentQuizLanguage.localCounter.get()
        return currentQuiz.levelChoiceEntries[index]!
    } else {
        return currentQuizLanguage.localCounter.get()
    }
    
}
    


