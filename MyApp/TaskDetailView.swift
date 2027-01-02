//
//  TaskDetailView.swift
//  Dotti
//
//  Created by Raghad AlMutairi on 21/07/1448 AH.
//
import SwiftUI
import SwiftData

struct TaskDetailView: View {

    let task: TaskItem

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {

                Text(task.title)
                    .font(.largeTitle.bold())
                    .foregroundStyle(Color.appInk)

                // معلومات عامة
                LightCard {
                    VStack(spacing: 12) {
                        infoRow(label: "Technique",
                                value: task.technique == .pomodoro ? String(localized: "Pomodoro") : String(localized: "Breaking down"))
                        infoRow(label: "Created",
                                value: task.createdAt.formatted(date: .abbreviated, time: .shortened))
                    }
                }

                // 🏀 بومودورو: الراوندز والبريك والمشتتات
                if task.technique == .pomodoro {
                    LightCard {
                        VStack(spacing: 12) {
                            if task.pomodoroStyle == .flexible {
                                infoRow(label: "Style", value: String(localized: "Flexible"))
                            } else {
                                infoRow(label: "Rounds", value: "\(task.rounds)")
                                infoRow(label: "Focus", value: String(localized: "\(task.focusMinutes) min"))
                                infoRow(label: "Break", value: String(localized: "\(task.breakMinutes) min"))
                            }
                        }
                    }

                    sectionTitle("Distractions")
                    LightCard {
                        VStack(alignment: .leading, spacing: 12) {
                            if task.distractions.isEmpty {
                                Text("No distractions noted")
                                    .foregroundStyle(.secondary)
                            } else {
                                ForEach(task.distractions) { note in
                                    Label(note.text, systemImage: "bookmark")
                                }
                            }
                        }
                    }
                }

                // 🏀 تقسيم المهام: الخطوات
                if task.technique == .breakdown {
                    sectionTitle("Steps")
                    LightCard {
                        VStack(alignment: .leading, spacing: 12) {
                            ForEach(task.sortedSteps) { step in
                                Label(step.title,
                                      systemImage: step.isDone ? "checkmark.circle.fill" : "circle")
                            }
                        }
                    }
                }
            }
            .padding(24)
        }
        .background(Color.appBackground.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
    }

    // سطر: الاسم يسار والقيمة يمين
    func infoRow(label: LocalizedStringKey, value: String) -> some View {
        HStack {
            Text(label)
                .foregroundStyle(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.semibold)
        }
    }

    func sectionTitle(_ text: LocalizedStringKey) -> some View {
        Text(text)
            .font(.title3.bold())
            .foregroundStyle(Color.appInk)
            .padding(.top, 8)
    }
}

#Preview {
    NavigationStack {
        TaskDetailView(task: .samplePomodoro)
    }
    .modelContainer(previewContainer)
}
