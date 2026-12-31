//
//  HomeView.swift
//  Dotti
//
//  Created by Raghad AlMutairi on 21/07/1448 AH.
//
import SwiftUI
import SwiftData

struct HomeView: View {

    @Query(sort: \TaskItem.createdAt, order: .reverse) private var tasks: [TaskItem]

    // 🏀 المهام الغير منجزة فقط
    var unfinishedTasks: [TaskItem] {
        tasks.filter { task in !task.isDone }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {

            Text("Home")
                .font(.largeTitle.bold())
                .foregroundStyle(Color.appInk)

            if unfinishedTasks.isEmpty {
                emptyView
                Spacer()
            } else {
                ScrollView {
                    VStack(spacing: 16) {
                        ForEach(unfinishedTasks) { task in
                            taskCard(task)
                        }
                    }
                }
            }

            // زر مهمة جديدة: يفتح شاشة زميلاتك
            NavigationLink {
                NewTaskFlow()
            } label: {
                Text("+ New task")
                    .font(.headline)
                    .foregroundStyle(Color.appInk)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(Color.appAccent,
                                in: RoundedRectangle(cornerRadius: 14, style: .circular))
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 16)
        .background(Color.appBackground.ignoresSafeArea())
    }

    // 🏀 نسبة الإنجاز من 0 إلى 1
    // البومودورو المرن ما له عدد جولات ثابت، فنرجع nil (يعني بدون نسبة)
    func progress(of task: TaskItem) -> Double? {
        if task.technique == .breakdown {
            let done = task.steps.filter { step in step.isDone }.count
            return Double(done) / Double(max(task.steps.count, 1))
        }

        if task.pomodoroStyle == .flexible {
            return nil
        }

        let doneRounds = task.savedProgress?.completedRounds ?? 0
        return min(Double(doneRounds) / Double(max(task.rounds, 1)), 1)
    }

    // كرت المهمة الغير منجزة
    func taskCard(_ task: TaskItem) -> some View {
        LightCard {
            VStack(alignment: .leading, spacing: 12) {

                HStack {
                    Text(task.title)
                        .font(.headline)
                    Spacer()
                    Text(task.technique == .pomodoro ? "Pomodoro" : "Breaking down")
                        .font(.footnote.bold())
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.appGray, in: Capsule())
                }

                if let value = progress(of: task) {
                    ProgressView(value: value)
                        .tint(Color.appInk)
                } else {
                    Text("Flexible Pomodoro")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                HStack {
                    if let value = progress(of: task) {
                        Text("\(Int(value * 100))% done")
                            .font(.footnote.bold())
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    resumeButton(task)
                }
            }
        }
    }

    // 🏀 زر Resume: بومودورو يستخدم زر زميلتك، وتقسيم المهام يفتح خطواته
    func resumeButton(_ task: TaskItem) -> some View {
        Group {
            if task.technique == .pomodoro {
                HStack(spacing: 4) {
                    Text("Resume")
                        .font(.subheadline.bold())
                    ContinuePomodoroButton(task: task)
                }
            } else {
                NavigationLink {
                    DailyTaskView(viewModel: TaskBreakdownViewModel(task: task))
                } label: {
                    HStack(spacing: 4) {
                        Text("Resume")
                            .font(.subheadline.bold())
                        Image(systemName: "play.circle.fill")
                            .font(.title)
                    }
                    .foregroundStyle(Color.appInk)
                }
            }
        }
    }

    // الحالة الفاضية
    var emptyView: some View {
        VStack(spacing: 12) {
            Image(systemName: "checkmark.circle")
                .font(.system(size: 40))
                .foregroundStyle(Color.appInk)
                .frame(width: 128, height: 128)
                .background(Color.appGray, in: Circle())

            Text("All caught up")
                .font(.title2.bold())
                .foregroundStyle(Color.appInk)

            Text("You have no unfinished tasks. Start a new one below.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 60)
    }
}

#Preview {
    NavigationStack {
        HomeView()
    }
    .modelContainer(previewContainer)
}
