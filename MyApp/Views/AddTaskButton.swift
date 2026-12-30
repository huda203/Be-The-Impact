//
//  AddTaskButton.swift
//  Dotti
//
//  Created by Norah Bindokhi on 21/07/1448 AH.
//

import SwiftUI

struct AddTaskButton: View {
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "plus")
                .font(.system(size: 26, weight: .medium))
                .foregroundStyle(Color("BlackC"))
                .frame(width: 60, height: 60)
                .background(Color("PurpleC"))
                .clipShape(Circle())
                .shadow(color: .black.opacity(0.25), radius: 10, y: 6)
        }
        .accessibilityLabel("New task")
    }
}

#Preview {
    AddTaskButton {
        print("Plus tapped")
    }
}
