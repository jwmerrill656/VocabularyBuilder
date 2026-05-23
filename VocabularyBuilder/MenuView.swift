//
//  MenuView.swift
//  LangbuiderTwo
//
//  Created by John Merrill on 5/9/26.
//

import SwiftUI



struct MenuView: View {
    var body: some View {
        VStack(spacing: 24) {

            HStack(spacing: 32) {
                Button {
                    // action 1
                } label: {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 28))
                }

                Button {
                    // action 2
                } label: {
                    Image(systemName: "pencil")
                        .font(.system(size: 28))
                }

                Button {
                    // action 3
                } label: {
                    Image(systemName: "trash")
                        .font(.system(size: 28))
                }
            }
            .padding(.top, 20)

            Spacer()
        }
        .padding()
    }

}


#Preview {
    MenuView()
}
