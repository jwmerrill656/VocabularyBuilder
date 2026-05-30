//
//  StudyView.swift
//  LangbuiderTwo
//
//  Created by John Merrill on 5/7/26.
//
import SwiftUI



struct StudyView: View {
    let indexes: [Int]
    let treatEmptyAsAll: Bool
    
    init(indexes: [Int], treatEmptyAsAll: Bool = true) {
        self.indexes = indexes
        self.treatEmptyAsAll = treatEmptyAsAll
    }
    @State private var showTarget = false
    @State private var selectedIndex: Int? = nil
    
    private var effectiveIndexes: [Int] {
        if treatEmptyAsAll && indexes.isEmpty {
            return Array(0..<currentQuizLanguage.sourceLanguageItem.count)
        } else {
            return indexes
        }
    }
    
     
    var body: some View {
        Group {
            if effectiveIndexes.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "tray")
                        .font(.largeTitle)
                        .foregroundColor(.secondary)
                    
                    Text("No items to study")
                        .font(.headline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: 500.0)
            } else {
             //   List(effectiveIndexes, id: \.self) { index in

                List(Array(effectiveIndexes.enumerated()), id: \.1) { row, index in
                    let source = currentQuizLanguage.sourceLanguageItem[index] ?? ""
                    let target = currentQuizLanguage.targetLanguageItem[index] ?? ""
                    
                    Button {
                        selectedIndex = index
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
//                            Text("\(row + 1).  " + LanguageUtility.publishWordVerbose(outString: source))
                            Text("\(row + 1).  " + LanguageUtility.publishSourceAndTranslit(itemKey: index, outString: source))
                            
                            
                            if showTarget {
                                Text("\(row + 1).  " + LanguageUtility.publishTargetAndTranslit(itemKey: index, outString: target))
                               // Text(LanguageUtility.publishWordVerbose(outString: target))
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
        }
        .navigationTitle("Study")
        .toolbar {
            Button(showTarget ? "Hide Target" : "Show Target") {
                showTarget.toggle()
            }
        }
        .sheet(item: Binding(
            get: { selectedIndex.map { IndexItem(id: $0, index: $0) } },
            set: { selectedIndex = $0?.index }
        )) { item in
            DetailView(index: item.index)
        }
    }
    
    struct IndexItem: Identifiable {
        let id: Int
        let index: Int
    }
    
    struct StudyView_Previews: PreviewProvider {
        static var previews: some View {
            // A tiny sample index list just for preview
            StudyView(indexes: [0, 1, 2])
        }
    }
}
