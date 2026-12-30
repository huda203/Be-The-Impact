//
//  AddTaskView.swift
//  Dotti
//
//  Created by Huda Abdelkader on 21/07/1448 AH.
//

import SwiftUI
import SwiftData

struct AddTaskView: View {
    @State private var taskTitle = ""
    @State private var isLoading = false
    @State private var createdTask: TaskItem?
    @Environment(\.modelContext) private var context
    private let ai = TaskBreakdownAI()
    var body: some View {
        VStack(alignment: .leading, spacing: 28) {
            Text("Add a task")
                .font(.title.bold())
                .foregroundStyle(Color.appInk)

            TextField("Write your task", text: $taskTitle)
                .padding(16)
                .background(Color.white, in: RoundedRectangle(cornerRadius: 20))

            Spacer()
            
            PrimaryButton(title: isLoading ? "Thinking..." : "Break it down") {
                Task { await breakDown() }
            }
            .disabled(taskTitle.isEmpty || isLoading)
            .opacity(taskTitle.isEmpty || isLoading ? 0.5 : 1)
            
        }
        .padding()
        .background(Color.appBackground)
        .navigationDestination(item: $createdTask) { task in
            DailyTaskView(viewModel: TaskBreakdownViewModel(task: task))
        }
    }
    
    func breakDown() async {
        isLoading = true
        let steps = (try? await ai.breakDown(taskTitle)) ?? []

        guard !steps.isEmpty else {
            isLoading = false
            return
        }

        var taskSteps: [TaskStep] = []
        for (index, step) in steps.enumerated() {
            taskSteps.append(TaskStep(title: step, order: index))
        }
        let item = TaskItem(title: taskTitle, technique: .breakdown, steps: taskSteps)
        context.insert(item)
        try? context.save()

        isLoading = false
        createdTask = item
    }
}

#Preview {
    NavigationStack {
        AddTaskView()
    }
    .modelContainer(previewContainer)
}
