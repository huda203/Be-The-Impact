//
//  QuickTasksView.swift
//  Dotti
//
//  Created by Huda Abdelkader on 21/07/1448 AH.
//

import SwiftUI
import SwiftData

struct QuickTask: Identifiable {
    let id = UUID()
    let title: LocalizedStringResource
    let icon: String
    let steps: [LocalizedStringResource]}

extension QuickTask {
    static let all: [QuickTask] = [
        QuickTask(title: "Clean my room", icon: "bed.double", steps: [
            "Put clothes in the basket",
            "Make the bed",
            "Put things back in their place",
            "Collect the trash",
            "Wipe the surfaces",
            "Sweep the floor",
            "Mop the floor",
            "Take out the trash"
        ]),
        
        QuickTask(title: "Study for a test", icon: "book", steps: [
            "Put your phone away",
            "Open your notes",
            "Read one section",
            "Write down key points",
            "Solve a few practice questions",
            "Check your answers"
        ]),
        QuickTask(title: "Go to the gym", icon: "dumbbell", steps: [
            "Put on your gym clothes",
            "Fill your water bottle",
            "Pack your bag",
            "Go to the gym",
            "Start with a warm-up"
        ]),
        
        QuickTask(title: "Do the laundry", icon: "washer", steps: [
            "Collect the dirty clothes",
            "Sort light and dark clothes",
            "Put one load in the washer",
            "Add soap and start it",
            "Hang the clothes to dry",
            "Fold and put them away"
        ]),
        QuickTask(title: "Clean the kitchen", icon: "fork.knife", steps: [
            "Put food back in the fridge",
            "Put dishes in the sink",
            "Wash the dishes",
            "Wipe the counters",
            "Take out the trash",
            "Sweep the floor"
        ]),
        QuickTask(title: "Morning routine", icon: "sun.max", steps: [
            "Get out of bed",
            "Wash your face",
            "Brush your teeth",
            "Get dressed",
            "Eat breakfast",
            "Pack your bag"
        ])
        
        
    ]
}

extension QuickTask {
    func makeTaskItem() -> TaskItem {
        var taskSteps: [TaskStep] = []
        for (index, step) in steps.enumerated() {
            taskSteps.append(TaskStep(title: String(localized: step), order: index))
        }
        return TaskItem(title: String(localized: title), technique: .breakdown, steps: taskSteps)    }
}

struct QuickTasksView: View {
    let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 3)
    @State private var selectedTask: QuickTask?
    @State private var createdTask: TaskItem?
    @Environment(\.modelContext) private var context
    @Environment(\.backToHome) private var backToHome
    var body: some View {
        VStack(alignment: .leading, spacing: 28) {
            Text("What do you want to do?")
                .font(.title.bold())
                .foregroundStyle(Color.appInk)
            
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(QuickTask.all) { task in
                    let isSelected = selectedTask?.id == task.id
                    Button {
                        selectedTask = task
                    } label: {
                        VStack(spacing: 10) {
                            Image(systemName: isSelected ? "checkmark" : task.icon)
                                .font(.title3)
                                .foregroundStyle(Color.appInk)
                                .frame(width: 44, height: 44)
                                .background(isSelected ? Color.appAccent : Color.appAccent.opacity(0.3), in: Circle())
                            
                            Text(task.title)
                                .font(.footnote.bold())
                                .foregroundStyle(isSelected ? Color.white : Color.appInk)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity, minHeight: 112)
                        .background(isSelected ? Color.appInk : Color.white, in: RoundedRectangle(cornerRadius: 20))
                    }
                }
                
                NavigationLink {
                    AddTaskView()
                        .environment(\.backToHome, backToHome)
                } label: {                    Image(systemName: "plus")
                        .font(.title3)
                        .foregroundStyle(Color.appInk)
                        .frame(width: 44, height: 44)
                        .background(Color.appAccent.opacity(0.3), in: Circle())
                        .frame(maxWidth: .infinity, minHeight: 112)
                        .background(Color.white, in: RoundedRectangle(cornerRadius: 20))
                }
            }
            
            Spacer()
            
            PrimaryButton(title: String(localized: "Break it down")) {
                if let task = selectedTask {
                    let item = task.makeTaskItem()
                    context.insert(item)
                    try? context.save()
                    createdTask = item
                }
            }
            .disabled(selectedTask == nil)
            .opacity(selectedTask == nil ? 0.5 : 1)
            
        }
        .padding()
        .background(Color.appBackground)
        .navigationDestination(item: $createdTask) { task in
            DailyTaskView(viewModel: TaskBreakdownViewModel(task: task))
                .environment(\.backToHome, backToHome)
        }
       
    }
}

#Preview {
    NavigationStack {
        QuickTasksView()
    }
    .modelContainer(previewContainer)
}
