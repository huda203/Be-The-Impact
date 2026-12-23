//
//  MyTasksView.swift
//  MyApp
//
//  Created by Raghad AlMutairi on 14/07/1448 AH.
//
import SwiftUI

// مهمة بومودورو (سميتها My عشان ما تتكرر مع أسماء زميلاتك)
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

    // بيانات تجريبية
    let pomodoroTasks = [
        MyPomodoroItem(name: "Math revision", focusMinutes: 25, breakMinutes: 5, roundsDone: 2, roundsTotal: 4),
        MyPomodoroItem(name: "Read chapter 3", focusMinutes: 25, breakMinutes: 5, roundsDone: 0, roundsTotal: 3),
        MyPomodoroItem(name: "Write report", focusMinutes: 50, breakMinutes: 10, roundsDone: 1, roundsTotal: 2)
    ]

    let breakdownTasks = [
        MyBreakdownItem(name: "Clean my room", stepsDone: 2, stepsTotal: 4),
        MyBreakdownItem(name: "Brush my teeth", stepsDone: 3, stepsTotal: 3),
        MyBreakdownItem(name: "Study for exam", stepsDone: 0, stepsTotal: 5)
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {

            // العنوان
            Text("My Tasks")
                .font(.system(size: 34, weight: .bold))
                .foregroundStyle(Color("DeepPlum"))

            // التبديل بين القسمين
            Picker("", selection: $selectedTab) {
                Text("Pomodoro").tag(0)
                Text("Breaking down").tag(1)
            }
            .pickerStyle(.segmented)

            // الكروت
            ScrollView {
                VStack(spacing: 16) {
                    if selectedTab == 0 {
                        ForEach(pomodoroTasks) { task in
                            pomodoroCard(task)
                        }
                    } else {
                        ForEach(breakdownTasks) { task in
                            breakdownCard(task)
                        }
                    }
                }
                .padding(.bottom, 8)
            }

            // الزر تحت
            Button {
                // لاحقًا: يفتح صفحة إضافة مهمة
            } label: {
                Text(selectedTab == 0 ? "+ New Pomodoro task" : "Break down a task")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(Color("DeepPlum"), in: Capsule())
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 16)
        .padding(.bottom, 90)   // مسافة عشان الـ Tab bar
    }

    // كرت بومودورو
    func pomodoroCard(_ task: MyPomodoroItem) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(task.name)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(Color("DeepPlum"))
                Text("\(task.focusMinutes) min focus · \(task.breakMinutes) min break")
                    .font(.system(size: 14))
                    .foregroundStyle(.gray)
            }

            Spacer()

            Text("\(task.roundsDone) / \(task.roundsTotal)")
                .font(.system(size: 13, weight: .bold))
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color.gray.opacity(0.15), in: Capsule())

            Button {
                // لاحقًا: يبدأ الجلسة
            } label: {
                Image(systemName: "play.fill")
                    .foregroundStyle(.white)
                    .frame(width: 40, height: 40)
                    .background(Color("DeepPlum"), in: Circle())
            }
        }
        .padding(20)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 24))
        .shadow(color: .black.opacity(0.1), radius: 6, y: 2)
    }

    // كرت تقسيم المهام
    func breakdownCard(_ task: MyBreakdownItem) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(task.name)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(Color("DeepPlum"))
                Spacer()
                Image(systemName: "sparkles")
                    .foregroundStyle(.blue)
            }

            ProgressView(value: Double(task.stepsDone), total: Double(task.stepsTotal))
                .tint(Color("DeepPlum"))

            Text("\(task.stepsDone) of \(task.stepsTotal) steps")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.gray)
        }
        .padding(20)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 24))
        .shadow(color: .black.opacity(0.1), radius: 6, y: 2)
    }
}

#Preview {
    MyTasksView()
} 
