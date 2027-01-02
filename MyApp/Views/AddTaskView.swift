//
//  AddTaskView.swift
//  Dotti
//
//  Created by Huda Abdelkader on 21/07/1448 AH.
//

import SwiftUI
import Translation
import SwiftData

struct AddTaskView: View {
    @State private var taskTitle = ""
    @State private var isLoading = false
    @State private var createdTask: TaskItem?
    @State private var toEnglish: TranslationSession.Configuration?
    @State private var toArabic: TranslationSession.Configuration?
    @State private var englishSteps: [String] = []
    @Environment(\.modelContext) private var context
    @Environment(\.backToHome) private var backToHome
    private let ai = TaskBreakdownAI()
    var isArabic: Bool {
        Locale.current.language.languageCode == "ar"
    }
    var body: some View {
        VStack(alignment: .leading, spacing: 28) {
            Text("Add a task")
                .font(.title.bold())
                .foregroundStyle(Color.appInk)

            TextField("Write your task", text: $taskTitle)
                .padding(16)
                .background(Color.white, in: RoundedRectangle(cornerRadius: 20))

            Spacer()
            
            PrimaryButton(title: isLoading ? String(localized: "Thinking...") : String(localized: "Break it down")) {
                if isArabic {
                    isLoading = true
                    if toEnglish == nil {
                        toEnglish = TranslationSession.Configuration(
                            source: Locale.Language(identifier: "ar"),
                            target: Locale.Language(identifier: "en")
                        )
                    } else {
                        toEnglish?.invalidate()
                    }
                } else {
                    Task { await breakDown() }
                }
            }
            .disabled(taskTitle.isEmpty || isLoading)
            .opacity(taskTitle.isEmpty || isLoading ? 0.5 : 1)
            
        }
        .padding()
        .background(Color.appBackground)
        .navigationDestination(item: $createdTask) { task in
            DailyTaskView(viewModel: TaskBreakdownViewModel(task: task))
                .environment(\.backToHome, backToHome)
        }
        
        .translationTask(toEnglish) { session in
            let english = (try? await session.translate(taskTitle).targetText) ?? taskTitle
            englishSteps = (try? await ai.breakDown(english)) ?? []
            guard !englishSteps.isEmpty else {
                isLoading = false
                return
            }
            if toArabic == nil {
                toArabic = TranslationSession.Configuration(
                    source: Locale.Language(identifier: "en"),
                    target: Locale.Language(identifier: "ar")
                )
            } else {
                toArabic?.invalidate()
            }
        }
        
        .translationTask(toArabic) { session in
            var arabicSteps: [String] = []
            for step in englishSteps {
                let arabic = (try? await session.translate(step).targetText) ?? step
                arabicSteps.append(arabic)
            }
            save(arabicSteps)
        }
        
    }
    
    func breakDown() async {
        isLoading = true
        let steps = (try? await ai.breakDown(taskTitle)) ?? []
        save(steps)
    }

    func save(_ steps: [String]) {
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
