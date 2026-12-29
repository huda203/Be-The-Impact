//
//  MyTasksView.swift
//  MyApp
//
//  Created by Raghad AlMutairi on 14/07/1448 AH.
//
import SwiftUI
import SwiftData

struct MyTasksView: View {

    // 0 = Pomodoro ، 1 = Breaking down
    @State private var selectedTab = 0

    // كل المهام المحفوظة، الأحدث أول
    @Query(sort: \TaskItem.createdAt, order: .reverse) private var tasks: [TaskItem]
    // للحذف بالسحب (swipe to delete)
    @Environment(\.modelContext) private var modelContext

    var pomodoroTasks: [TaskItem] {
        tasks.filter { $0.technique == .pomodoro }
    }

    var breakdownTasks: [TaskItem] {
        tasks.filter { $0.technique == .breakdown }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {

            Text("My Tasks")
                .font(.largeTitle.bold())
                .foregroundStyle(Color.appInk)

            Picker("", selection: $selectedTab) {
                Text("Pomodoro").tag(0)
                Text("Breaking down").tag(1)
            }
            .pickerStyle(.segmented)

            // A List (not a ScrollView) so each card can be swiped left to delete.
            // The row modifiers below keep the cards looking the same as before.
            List {
                if selectedTab == 0 {
                    if pomodoroTasks.isEmpty {
                        emptyView(icon: "timer",
                                  title: "No Pomodoro tasks yet",
                                  message: "Add a task and focus in short rounds with breaks.")
                            .cardRow()
                    } else {
                        ForEach(pomodoroTasks) { task in
                            pomodoroCard(task)
                                .cardRow()
                                .swipeToDelete { delete(task) }
                        }
                    }
                } else {
                    if breakdownTasks.isEmpty {
                        emptyView(icon: "sparkles",
                                  title: "Nothing to break down",
                                  message: "Tell us a big task and we will split it into small steps.")
                            .cardRow()
                    } else {
                        ForEach(breakdownTasks) { task in
                            breakdownCard(task)
                                .cardRow()
                                .swipeToDelete { delete(task) }
                        }
                    }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)   // the app's background shows through
        }
        .padding(.horizontal, 24)
        .padding(.top, 16)
        .background(Color.appBackground.ignoresSafeArea())
    }

    // يحذف المهمة (وخطواتها وملاحظاتها معها)
    /// Deletes the task. Its steps and distraction notes go with it (cascade in Models).
    private func delete(_ task: TaskItem) {
        withAnimation {
            modelContext.delete(task)
            try? modelContext.save()
        }
    }

    // الحالة الفاضية
    func emptyView(icon: String, title: String, message: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 40))
                .foregroundStyle(Color.appInk)
                .frame(width: 128, height: 128)
                .background(Color.appGray, in: Circle())

            Text(title)
                .font(.title2.bold())
                .foregroundStyle(Color.appInk)

            Text(message)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 60)
    }

    // كرت بومودورو
    func pomodoroCard(_ task: TaskItem) -> some View {
        LightCard {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(task.title)
                        .font(.headline)
                    Text("\(task.focusMinutes) min focus · \(task.breakMinutes) min break")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Text("\(task.rounds) rounds")
                    .font(.footnote.bold())
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.appGray, in: Capsule())

                // ▶ continues an unfinished session, ✓ when done (Pomodoro feature).
                ContinuePomodoroButton(task: task)
            }
        }
    }

    // كرت تقسيم المهام
    func breakdownCard(_ task: TaskItem) -> some View {
        let stepsDone = task.steps.filter { $0.isDone }.count
        let stepsTotal = task.steps.count

        return LightCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(task.title)
                        .font(.headline)
                    Spacer()
                    Image(systemName: "sparkles")
                        .foregroundStyle(Color.appAccent)
                }

                ProgressView(value: Double(stepsDone), total: Double(max(stepsTotal, 1)))
                    .tint(Color.appInk)

                Text("\(stepsDone) of \(stepsTotal) steps")
                    .font(.footnote.bold())
                    .foregroundStyle(.secondary)
            }
        }
    }
}

// MARK: - Row styling

private extension View {
    /// A card inside the List: no separator, no gray row background, 8 pt between cards.
    func cardRow() -> some View {
        self
            .listRowInsets(EdgeInsets(top: 8, leading: 0, bottom: 8, trailing: 0))
            .listRowSeparator(.hidden)
            .listRowBackground(Color.clear)
    }

    /// Swipe left for a red Delete button; a full swipe deletes right away (like Mail).
    /// VoiceOver users get the same action in the Actions rotor.
    func swipeToDelete(_ action: @escaping () -> Void) -> some View {
        swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button("Delete", systemImage: "trash", role: .destructive, action: action)
        }
    }
}

#Preview {
    MyTasksView()
        .modelContainer(previewContainer)
}
