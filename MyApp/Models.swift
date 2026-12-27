//
//  Models.swift
//  Draft: names we all agree on before coding.
//  Use these exact names in your Views and ViewModels.
//  SwiftData version. Requires iOS 17 or later.
//

import Foundation
import SwiftData

// MARK: - Technique

/// The technique the user picks on the New task screen.
enum Technique: String, Codable, CaseIterable {
    case pomodoro
    case breakdown
}

/// The style the user picks on the Choose style screen (Pomodoro only).
enum PomodoroStyle: String, Codable, CaseIterable {
    case classic
    case flexible
}
// MARK: - Task

@Model
final class TaskItem {
    var id: UUID = UUID()
    var title: String                     // "Math revision"
    var technique: Technique              // .pomodoro or .breakdown
    var pomodoroStyle: PomodoroStyle?     // nil when technique is .breakdown
    var focusMinutes: Int = 25            // Classic: length of one round
    var breakMinutes: Int = 5             // Classic: length of one break
    var rounds: Int = 4                   // Classic: number of rounds
    @Relationship(deleteRule: .cascade, inverse: \TaskStep.task)
    var steps: [TaskStep] = []            // Break-down only. Not kept in order: use sortedSteps
    @Relationship(deleteRule: .cascade, inverse: \DistractionNote.task)
    var distractions: [DistractionNote] = []
    var isDone: Bool = false
    var savedProgress: PomodoroProgress? = nil   // Pomodoro: where an unfinished session was left
    var createdAt: Date = Date()

    init(
        title: String,
        technique: Technique,
        pomodoroStyle: PomodoroStyle? = nil,
        focusMinutes: Int = 25,
        breakMinutes: Int = 5,
        rounds: Int = 4,
        steps: [TaskStep] = [],
        distractions: [DistractionNote] = []
    ) {
        self.title = title
        self.technique = technique
        self.pomodoroStyle = pomodoroStyle
        self.focusMinutes = focusMinutes
        self.breakMinutes = breakMinutes
        self.rounds = rounds
        self.steps = steps
        self.distractions = distractions
    }

    var sortedSteps: [TaskStep] {
        steps.sorted { $0.order < $1.order }
    }
}

// MARK: - Break-down step

@Model
final class TaskStep {
    var id: UUID = UUID()
    var title: String                     // "Go to the bathroom"
    var order: Int                        // 0, 1, 2... position in the list
    var isDone: Bool = false
    var task: TaskItem?


    init(title: String, order: Int) {
        self.title = title
        self.order = order
    }
}

// MARK: - Distraction

@Model
final class DistractionNote {
    var id: UUID = UUID()
    var task: TaskItem?
    var text: String                      // "Text Sara back"
    var isHandled: Bool = false           // checked off during the break

    init(text: String) {
        self.text = text
    }
}

// MARK: - Badge

@Model
final class Badge {
    var id: UUID = UUID()
    var title: String                     // "First step"
    var iconName: String                  // SF Symbol name, e.g. "star.fill"
    var isUnlocked: Bool = false

    init(title: String, iconName: String, isUnlocked: Bool = false) {
        self.title = title
        self.iconName = iconName
        self.isUnlocked = isUnlocked
    }
}

// MARK: - Mock data for every #Preview

@MainActor
extension TaskItem {
    static let samplePomodoro = TaskItem(
        title: "Math revision",
        technique: .pomodoro,
        pomodoroStyle: .classic,
        distractions: [
            DistractionNote(text: "Check my phone"),
            DistractionNote(text: "Text Sara back")
        ]
    )

    static let sampleFlexible = TaskItem(
        title: "Math revision",
        technique: .pomodoro,
        pomodoroStyle: .flexible
    )

    static let sampleBreakdown = TaskItem(
        title: "Brush my teeth",
        technique: .breakdown,
        steps: [
            TaskStep(title: "Go to the bathroom", order: 0),
            TaskStep(title: "Put toothpaste on the brush", order: 1),
            TaskStep(title: "Brush for 2 minutes", order: 2)
        ]
    )
}
@MainActor
extension Badge {
    static let samples: [Badge] = [
        Badge(title: "First step", iconName: "star.fill", isUnlocked: true),
        Badge(title: "3-Day streak", iconName: "flame.fill", isUnlocked: true),
        Badge(title: "Focus for 3h", iconName: "hourglass"),
        Badge(title: "Early bird", iconName: "sunrise.fill"),
        Badge(title: "Task master", iconName: "checkmark.seal.fill"),
        Badge(title: "Week star", iconName: "calendar")
    ]
}


@MainActor
let previewContainer: ModelContainer = {
    do {
        let container = try ModelContainer(
            for: TaskItem.self, Badge.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        container.mainContext.insert(TaskItem.samplePomodoro)
        container.mainContext.insert(TaskItem.sampleFlexible)
        container.mainContext.insert(TaskItem.sampleBreakdown)
        Badge.samples.forEach { container.mainContext.insert($0) }
        return container
    } catch {
        fatalError("Could not create preview container: \(error)")
    }
}()

