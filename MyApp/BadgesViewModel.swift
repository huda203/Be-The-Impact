//
//  BadgesViewModel.swift
//  MyApp
//
//  Created by Raghad AlMutairi on 14/07/1448 AH.
//
import SwiftUI
import Combine

// أنواع البادجز: كل نوع له رقم يعدّ عليه
enum BadgeKind {
    case tasks, streak, focus, early, weekGoals
}

// شكل البادج الواحد
struct BadgeItem: Identifiable {
    let id = UUID()
    let name: String
    let required: Int      // الرقم المطلوب عشان ينفتح
    let kind: BadgeKind
}

class BadgesViewModel: ObservableObject {

    // الأرقام اللي تتغير
    @Published var tasksDone = 0
    @Published var streakDays = 0
    @Published var focusMinutes = 0
    @Published var earlyTasks = 0
    @Published var weeksCompleted = 0

    // قائمة البادجز
    let badges = [
        BadgeItem(name: "First step", required: 1, kind: .tasks),
        BadgeItem(name: "3-Day streak", required: 3, kind: .streak),
        BadgeItem(name: "Focus for 3h", required: 180, kind: .focus),
        BadgeItem(name: "Early bird", required: 1, kind: .early),
        BadgeItem(name: "Task master", required: 10, kind: .tasks),
        BadgeItem(name: "Week star", required: 1, kind: .weekGoals)
    ]

    // الرقم الحالي لهذا البادج
    func current(for badge: BadgeItem) -> Int {
        switch badge.kind {
        case .tasks: return tasksDone
        case .streak: return streakDays
        case .focus: return focusMinutes
        case .early: return earlyTasks
        case .weekGoals: return weeksCompleted
        }
    }

    // هل انفتح؟
    func isUnlocked(_ badge: BadgeItem) -> Bool {
        return current(for: badge) >= badge.required
    }

    // دالة تناديها زميلاتك لما تنتهي مهمة
    func taskCompleted() {
        tasksDone += 1
    }
}
