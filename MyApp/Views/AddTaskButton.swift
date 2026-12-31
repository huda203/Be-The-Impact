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

// يضيف زر + تحت على اليمين لأي صفحة، ويفتح صفحة New task
struct AddTaskButtonModifier: ViewModifier {
    @State private var showNewTask = false

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .bottomTrailing) {
                AddTaskButton {
                    showNewTask = true
                }
                .padding(22)
            }
            .navigationDestination(isPresented: $showNewTask) {
                NewTaskFlow()
            }
    }
}

extension View {
    func addTaskButton() -> some View {
        modifier(AddTaskButtonModifier())
    }
}

#Preview {
    AddTaskButton {
        print("Plus tapped")
    }
}
