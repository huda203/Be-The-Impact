//
//  BadgesViewModel.swift
//  MyApp
//
//  Created by Raghad AlMutairi on 14/07/1448 AH.
//
import Foundation
import SwiftData

struct BadgesViewModel {

    // البادجز الستة بترتيب التصميم (الاسم، الأيقونة)
    let defaultBadges = [
        ("First step", "star.fill"),
        ("3-Day streak", "flame.fill"),
        ("Focus for 3h", "hourglass"),
        ("Early bird", "sunrise.fill"),
        ("Task master", "checkmark.seal.fill"),
        ("Week star", "calendar")
    ]

    // أول مرة: لو ما فيه بادجز محفوظة، نضيف الستة
    func addDefaultsIfNeeded(badges: [Badge], context: ModelContext) {
        if !badges.isEmpty { return }
        for item in defaultBadges {
            context.insert(Badge(title: item.0, iconName: item.1))
        }
    }

    // نرتب البادجز زي التصميم
    func sorted(_ badges: [Badge]) -> [Badge] {
        badges.sorted { first, second in
            position(of: first) < position(of: second)
        }
    }

    private func position(of badge: Badge) -> Int {
        defaultBadges.firstIndex { $0.0 == badge.title } ?? 99
    }

    // نفتح البادج حسب المهام المنتهية
    func update(badges: [Badge], tasks: [TaskItem]) {
        let doneTasks = tasks.filter { $0.isDone }

        // دقايق التركيز = (دقايق الجولة × عدد الجولات) لكل مهمة بومودورو منتهية
        let focusMinutes = doneTasks
            .filter { $0.technique == .pomodoro }
            .reduce(0) { $0 + $1.focusMinutes * $1.rounds }

        for badge in badges {
            switch badge.title {
            case "First step":   badge.isUnlocked = doneTasks.count >= 1
            case "Task master":  badge.isUnlocked = doneTasks.count >= 10
            case "Focus for 3h": badge.isUnlocked = focusMinutes >= 180
            default: break
            }
        }
    }
}
