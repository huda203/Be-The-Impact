import SwiftUI
import SwiftData

struct HomeView: View {
    // Query = اللي يقرا ويعرض، ويتحدث لحاله إذا تغير شي 👀
    @Query(filter: #Predicate<TaskItem> { !$0.isDone },
           sort: \TaskItem.createdAt, order: .reverse)
    private var tasks: [TaskItem]

    // Context = الوسيط اللي تكلمينه عشان تغيرين (تضيفين، تحذفين، تعدلين) ✍️
    @Environment(\.modelContext) private var context

    // 🆕 التنقل
    @State private var newTask: NewTaskChoice?
    
    // لما يضغط +
    @State private var showNewTask = false
    @State private var activeSession: PomodoroSessionViewModel?
    @State private var breakdownTask: TaskItem?

    var body: some View {
        Group {                                                     // 🆕 بداية Group
            if tasks.isEmpty {
                // أول مرة: ما فيه مهام، تطلع صفحتك
                NewTaskView { title, technique in
                    newTask = NewTaskChoice(title: title, technique: technique)   // 🆕
                }
            } else {
                // فيه مهام ما خلصت
                ZStack(alignment: .bottomTrailing) {
                    List {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Let's finish this")
                                .font(.title2.bold())
                            Text("Pick up where you left off.")
                                .foregroundStyle(.secondary)
                        }
                        .padding(.top, 24)
                        .padding(.bottom, 8)
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)

                        ForEach(tasks) { task in
                            Button {
                                openTask(task)
                            } label: {
                                TaskRowCard(title: task.title,
                                            icon: icon(for: task),
                                            progressText: progressText(for: task),
                                            progress: progress(for: task))
                            }
                            .buttonStyle(.plain)
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                            .listRowInsets(EdgeInsets(top: 6, leading: 22,
                                                      bottom: 6, trailing: 22))
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    withAnimation {
                                        context.delete(task)
                                    }
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                                .tint(.red)
                            }
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                    .contentMargins(.bottom, 100, for: .scrollContent)

                    AddTaskButton {
                        showNewTask = true                          // 🆕
                    }
                    .padding(22)
                }
                .background(Color.appBackground.ignoresSafeArea())
            }
        }                                                           // 🆕 نهاية Group
        // 🆕 Next في صفحتك ← يفتح البومودورو أو الـ Break-down
        .navigationDestination(item: $newTask) { choice in
            switch choice.technique {
            case .pomodoro:
                FocusStyleFlow(taskName: choice.title)
                    .environment(\.backToHome, BackToHomeAction { newTask = nil })
            case .breakdown:
                QuickTasksView()                    .environment(\.backToHome, BackToHomeAction { newTask = nil })
            }
        }
        // 🆕 زر + ← يفتح NewTaskFlow كامل
        .navigationDestination(isPresented: $showNewTask) {
            NewTaskFlow()
        }
        
        // البومودورو ← يفتح السيشن ملء الشاشة
        .fullScreenCover(item: $activeSession) { session in
            PomodoroSessionView(viewModel: session)
        }
        // Break-down ← يفتح الخطوات
        .navigationDestination(item: $breakdownTask) { task in
            DailyTaskView(viewModel: TaskBreakdownViewModel(task: task))
                .environment(\.backToHome, BackToHomeAction { breakdownTask = nil })
        }
    }

    // الأيقونة حسب نوع المهمة
    private func icon(for task: TaskItem) -> String {
        task.technique == .pomodoro ? "hourglass" : "list.clipboard"
    }
    // يرجعه للسيشن على طول
    private func openTask(_ task: TaskItem) {
        if task.technique == .pomodoro {
            let wasInRound = (task.savedProgress?.secondsIntoRound ?? 0) >= 1
            activeSession = PomodoroSessionViewModel(resuming: task,
                                                     fromStartOfRound: !wasInRound)
        } else {
            breakdownTask = task
        }
    }
    

    // كم وصل (من 0 إلى 1)
    private func progress(for task: TaskItem) -> Double? {
        if task.technique == .breakdown {
            guard !task.steps.isEmpty else { return 0 }
            let done = task.steps.filter { $0.isDone }.count
            return Double(done) / Double(task.steps.count)
        }

        if task.pomodoroStyle == .flexible { return nil }
        
        // Pomodoro
        guard let saved = task.savedProgress else { return 0 }   // ما بدأ
        guard task.rounds > 0 else { return 0 }
        return Double(saved.completedRounds) / Double(task.rounds)
    }

    // النص اللي تحت الاسم
    private func progressText(for task: TaskItem) -> String {
        if task.technique == .breakdown {
            let done = task.steps.filter { $0.isDone }.count
            return String(localized: "Step \(done + 1) of \(task.steps.count)")
        }

        // Pomodoro
        guard let saved = task.savedProgress else { return String(localized: "Not started") }
        let current = saved.completedRounds + 1
        if task.pomodoroStyle == .flexible {
            return String(localized: "Flexible· Round \(current)")
        }
        return String(localized: "Session \(current) of \(task.rounds)")    }
}

#Preview {
    NavigationStack {                                               // 🆕
        HomeView()
    }
    .modelContainer(previewContainer)
}
