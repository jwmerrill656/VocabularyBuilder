//
//  CategoryView.swift
//  LangbuiderTwo
//
//  Created by John Merrill on 5/11/26.
//

import SwiftUI



struct CategorySelectionView: View {
    @EnvironmentObject var vm: StudyVM

    let items: [CategoryItem]
    @Binding var selected: Set<String>
    let onDone: () -> Void
    
    var body: some View {
        NavigationStack {
            
            List(items.sorted { $0.value < $1.value }) { item in
                Button {
                    toggle(item.value)
                } label: {
                    HStack {
                        Text(item.value)
                        Spacer()
                        Text(item.numValues)
                            .foregroundColor(.secondary)
                        if selected.contains(item.value) {
                            Image(systemName: "checkmark")
                                .foregroundColor(.blue)
                        }
                    }
                }
            }
            .navigationTitle("Choose Categories")
            //            .toolbar {
            //                ToolbarItem(placement: .confirmationAction) {
            //                    Button("Done") { onDone() }
            //                }
            //            }
            .toolbar {
                ToolbarItemGroup(placement: .navigationBarLeading) {
                    Button("Select All") {
                        selectAll()
                    }
                    Button("Clear") {
                        clearAll()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { onDone() }
                }
            }
            
        }
    }
    
//    private func toggle(_ value: String) {
//        if selected.contains(value) {
//            selected.remove(value)
//        } else {
//            selected.insert(value)
//        }
//    }
    private func toggle(_ name: String) {
        if selected.contains(name) {
            selected.remove(name)
        } else {
            selected.insert(name)
        }
    }

    private func selectAll() {
        selected = Set(items.map { $0.value })
    }

    private func clearAll() {
        selected.removeAll()
    }
}


struct StatefulPreviewWrapper<Value, Content: View>: View {
    @State var value: Value
    var content: (Binding<Value>) -> Content

    init(_ value: Value, content: @escaping (Binding<Value>) -> Content) {
        _value = State(initialValue: value)
        self.content = content
    }

    var body: some View {
        content($value)
    }
}


#Preview {
    StatefulPreviewWrapper(Set<String>()) { binding in
        CategorySelectionView(
            items: [
                CategoryItem(value: "Animals", numValues: "42"),
                CategoryItem(value: "Food", numValues: "30"),
                CategoryItem(value: "Verbs", numValues: "55")
            ],
            selected: binding,
            onDone: { }
        )
    }
}

