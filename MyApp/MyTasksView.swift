//
//  MyTasksView.swift
//  MyApp
//
//  Created by Raghad AlMutairi on 14/07/1448 AH.
//
import SwiftUI

// مهمة بومودورو
struct MyPomodoroItem: Identifiable {
    let id = UUID()
    let name: String
    let focusMinutes: Int
    let breakMinutes: Int
    let roundsDone: Int
    let roundsTotal: Int
}

// مهمة تقسيم
struct MyBreakdownItem: Identifiable {
    let id = UUID()
    let name: String
    let stepsDone: Int
    let stepsTotal: Int
}

struct MyTasksView: View {

    // 0 = Pomodoro ، 1 = Breaking down
    @State private var selectedTab = 0

    // هل نفتح شاشة زميلاتك؟
    @State private var showTechnique = false

    // بيانات تجريبية (حطي [] عشان تشوفين الحالة الفاضية)
    @State private var pomodoroTasks = [
        MyPomodoroItem(name: "Math revision", focusMinutes: 25, breakMinutes: 5, roundsDone: 2, roundsTotal: 4),
        MyPomodoroItem(name: "Read chapter 3", focusMinutes: 25, breakMinutes: 5, roundsDone: 0, roundsTotal: 3)
    ]

    @State private var breakdownTasks = [
        MyBreakdownItem(name: "Clean my room", stepsDone: 2, stepsTotal: 4),
        MyBreakdownItem(name: "Brush my teeth", stepsDone: 3, stepsTotal: 3)
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {

            // العنوان
            Text("My Tasks")
                .font(.largeTitle.bold())
                .foregroundStyle(Color.appInk)

            // التبديل بين القسمين
            Picker("", selection: $selectedTab) {
                Text("Pomodoro").tag(0)
                Text("Breaking down").tag(1)
            }
            .pickerStyle(.segmented)

            // الكروت أو الحالة الفاضية
            ScrollView {
                VStack(spacing: 16) {
                    if selectedTab == 0 {
                        if pomodoroTasks.isEmpty {
                            emptyView(icon: "timer",
                                      title: "No Pomodoro tasks yet",
                                      message: "Add a task and focus in short rounds with breaks.")
                        } else {
                            ForEach(pomodoroTasks) { task in
                                pomodoroCard(task)
                            }
                        }
                    } else {
                        if breakdownTasks.isEmpty {
                            emptyView(icon: "sparkles",
                                      title: "Nothing to break down",
                                      message: "Tell us a big task and we will split it into small steps.")
                        } else {
                            ForEach(breakdownTasks) { task in
                                breakdownCard(task)
                            }
                        }
                    }
                }
            }

            // الزر الرئيسي من الـ DesignSystem
            PrimaryButton(title: selectedTab == 0 ? "+ New Pomodoro task" : "Break down a task") {
                showTechnique = true
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 16)
        .background(Color.appBackground.ignoresSafeArea())
        // مؤقت: نبدله بشاشة زميلتك لما تجهز
        .sheet(isPresented: $showTechnique) {
            Text("Coming soon")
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
    func pomodoroCard(_ task: MyPomodoroItem) -> some View {
        LightCard {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(task.name)
                        .font(.headline)
                    Text("\(task.focusMinutes) min focus · \(task.breakMinutes) min break")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                Text("\(task.roundsDone) / \(task.roundsTotal)")
                    .font(.footnote.bold())
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.appGray, in: Capsule())

                Button {
                    // لاحقًا: يبدأ الجلسة
                } label: {
                    Image(systemName: "play.fill")
                        .foregroundStyle(Color.appBackground)
                        .frame(width: 40, height: 40)
                        .background(Color.appInk, in: Circle())
                }
            }
        }
    }

    // كرت تقسيم المهام
    func breakdownCard(_ task: MyBreakdownItem) -> some View {
        LightCard {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text(task.name)
                        .font(.headline)
                    Spacer()
                    Image(systemName: "sparkles")
                        .foregroundStyle(Color.appAccent)
                }

                ProgressView(value: Double(task.stepsDone), total: Double(task.stepsTotal))
                    .tint(Color.appInk)

                Text("\(task.stepsDone) of \(task.stepsTotal) steps")
                    .font(.footnote.bold())
                    .foregroundStyle(.secondary)
            }
        }
    }
}

#Preview {
    MyTasksView()
}
