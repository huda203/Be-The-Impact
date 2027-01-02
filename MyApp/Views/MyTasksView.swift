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

    @Query(sort: \TaskItem.createdAt, order: .reverse) private var tasks: [TaskItem]
    @Environment(\.modelContext) private var modelContext

    // 🏀 المهمة اللي ضغطنا عليها عشان نفتح تفاصيلها
    @State private var selectedTask: TaskItem?

    // 🏀 المهمة اللي بنحذفها، وهل نعرض رسالة التأكيد
    @State private var taskToDelete: TaskItem?
    @State private var showDeleteAlert = false

    // المهام المنجزة فقط
    var doneTasks: [TaskItem] {
        tasks.filter { task in task.isDone }
    }

    var pomodoroTasks: [TaskItem] {
        doneTasks.filter { task in task.technique == .pomodoro }
    }

    var breakdownTasks: [TaskItem] {
        doneTasks.filter { task in task.technique == .breakdown }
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

            List {
                if selectedTab == 0 {
                    if pomodoroTasks.isEmpty {
                        emptyView(icon: "timer",
                                  title: "No finished Pomodoro tasks",
                                  message: "Tasks you finish will show up here.")
                            .cardRow()
                    } else {
                        ForEach(pomodoroTasks) { task in
                            pomodoroCard(task)
                                .cardRow()
                                .onTapGesture { selectedTask = task }
                                .swipeToDelete { askToDelete(task) }
                        }
                    }
                } else {
                    if breakdownTasks.isEmpty {
                        emptyView(icon: "sparkles",
                                  title: "No finished tasks yet",
                                  message: "Tasks you finish will show up here.")
                            .cardRow()
                    } else {
                        ForEach(breakdownTasks) { task in
                            breakdownCard(task)
                                .cardRow()
                                .onTapGesture { selectedTask = task }
                                .swipeToDelete { askToDelete(task) }
                        }
                    }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
        }
        .padding(.horizontal, 24)
        .padding(.top, 16)
        .background(Color.appBackground.ignoresSafeArea())
        // 🏀 يفتح صفحة التفاصيل لما selectedTask يتغير
        .navigationDestination(item: $selectedTask) { task in
            TaskDetailView(task: task)
        }
        // 🏀 رسالة التأكيد قبل الحذف
        .alert("Delete task?", isPresented: $showDeleteAlert) {
            Button("Delete", role: .destructive) {
                if let task = taskToDelete {
                    delete(task)
                }
                taskToDelete = nil
            }
            Button("Cancel", role: .cancel) {
                taskToDelete = nil
            }
        } message: {
            Text("Its steps and notes will be deleted too.")
        }
    }

    // نحفظ المهمة ونعرض الـ Alert
    private func askToDelete(_ task: TaskItem) {
        taskToDelete = task
        showDeleteAlert = true
    }

    // الحذف الفعلي (الخطوات والملاحظات تنحذف معها)
    private func delete(_ task: TaskItem) {
        withAnimation {
            modelContext.delete(task)
            try? modelContext.save()
        }
    }

    // الحالة الفاضية
    func emptyView(icon: String, title: LocalizedStringKey, message: LocalizedStringKey) -> some View {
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

    // كرت بومودورو منجز
    func pomodoroCard(_ task: TaskItem) -> some View {
        LightCard {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(task.title)
                        .font(.headline)
                    if task.pomodoroStyle == .flexible {
                        Text("Flexible Pomodoro")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    } else {
                        Text("\(task.rounds) rounds · \(task.focusMinutes) min focus · \(task.breakMinutes) min break")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }

                Spacer()

                Image(systemName: "checkmark.circle.fill")
                    .font(.title)
                    .foregroundStyle(Color.appInk)
            }
        }
    }

    // كرت تقسيم منجز
    func breakdownCard(_ task: TaskItem) -> some View {
        LightCard {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(task.title)
                        .font(.headline)
                    Text("\(task.steps.count) steps")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Image(systemName: "sparkles")
                    .foregroundStyle(Color.appAccent)
                Image(systemName: "checkmark.circle.fill")
                    .font(.title)
                    .foregroundStyle(Color.appInk)
            }
        }
    }
}

// MARK: - Row styling

private extension View {
    // الكرت داخل الـ List: بدون خطوط وبدون خلفية رمادية
    func cardRow() -> some View {
        self
            .listRowInsets(EdgeInsets(top: 8, leading: 0, bottom: 8, trailing: 0))
            .listRowSeparator(.hidden)
            .listRowBackground(Color.clear)
    }

    // سحب لليسار يطلع زر Delete (بدون حذف بالسحب الكامل، عشان يطلع الـ Alert أول)
    func swipeToDelete(_ action: @escaping () -> Void) -> some View {
        swipeActions(edge: .trailing, allowsFullSwipe: false) {
            Button("Delete", systemImage: "trash", role: .destructive, action: action)
        }
    }
}

#Preview {
    NavigationStack {
        MyTasksView()
    }
    .modelContainer(previewContainer)
}
