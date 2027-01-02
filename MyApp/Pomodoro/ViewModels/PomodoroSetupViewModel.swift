//
//  PomodoroSetupViewModel.swift
//  Pomodoro feature
//
//  Backs Classic's setup screen: the duration cards (presets), the number of rounds,
//  the task's name, starting the session, and saving it for later.
//  The choices are saved on the TaskItem, so the screen opens with them next time.
//

import Foundation
import Observation
import SwiftData

@MainActor
@Observable
final class PomodoroSetupViewModel {
    let presets = PomodoroPreset.all
    let roundsRange = 1...8

    /// Optional because the carousel's scroll position binding needs it.
    var selectedPresetID: PomodoroPreset.ID?
    private(set) var rounds: Int

    @ObservationIgnored private let task: TaskItem

    init(task: TaskItem) {
        self.task = task

        // Start from the task's saved settings when they match a preset.
        let saved = PomodoroPreset.all.first {
            $0.focusMinutes == task.focusMinutes && $0.breakMinutes == task.breakMinutes
        }
        self.selectedPresetID = (saved ?? .standard).id
        self.rounds = min(max(task.rounds, roundsRange.lowerBound), roundsRange.upperBound)
    }

    /// Shown read-only: the name is typed on the Home screen.
    var taskTitle: String { task.title }

    /// "Start focusing" and "Save for later" need a title.
    var canStart: Bool { !task.title.trimmingCharacters(in: .whitespaces).isEmpty }

    var selectedPreset: PomodoroPreset {
        presets.first { $0.id == selectedPresetID } ?? .standard
    }

    // MARK: Rounds

    var canRemoveRound: Bool { rounds > roundsRange.lowerBound }
    var canAddRound: Bool { rounds < roundsRange.upperBound }

    func addRound() { if canAddRound { rounds += 1 } }
    func removeRound() { if canRemoveRound { rounds -= 1 } }

    // MARK: Total time

    /// Focus rounds plus the breaks between them (no break after the last round).
    var totalDuration: TimeInterval {
        let focus = selectedPreset.focusMinutes * rounds
        let breaks = selectedPreset.breakMinutes * (rounds - 1)
        return TimeInterval((focus + breaks) * 60)
    }

    var totalText: String { String(localized: "about \(TimeFormatting.shortDuration(totalDuration)) in total") }

    // MARK: Start or save

    /// Saves the task (first time only) with the chosen settings, and returns a session that starts now.
    /// The task is saved here, not on the Home screen, so backing out doesn't leave unstarted tasks.
    /// (Flexible doesn't come through here, so it never overwrites these Classic settings.)
    func startSession(saveIn modelContext: ModelContext) -> PomodoroSessionViewModel {
        applyChoices()
        modelContext.insert(task)   // does nothing if it's already saved
        return PomodoroSessionViewModel(task: task)
    }

    /// "Save for later": saves the task with the chosen settings, without starting.
    /// ▶ on My Tasks then starts round 1 with these settings.
    func saveForLater(in modelContext: ModelContext) {
        applyChoices()
        modelContext.insert(task)
        try? modelContext.save()
    }

    /// Copies the chosen card and rounds onto the task.
    private func applyChoices() {
        task.focusMinutes = selectedPreset.focusMinutes
        task.breakMinutes = selectedPreset.breakMinutes
        task.rounds = rounds
    }
}

// MARK: - Duration cards

/// One duration card: focus length and the break after it.
/// To change the cards, edit `all` only.
struct PomodoroPreset: Identifiable, Hashable {
    let focusMinutes: Int
    let breakMinutes: Int

    var id: Int { focusMinutes }   // each card has a different focus length

    static let all: [PomodoroPreset] = {
        let presets = [
            PomodoroPreset(focusMinutes: 5, breakMinutes: 1),
            PomodoroPreset(focusMinutes: 15, breakMinutes: 3),
            PomodoroPreset(focusMinutes: 25, breakMinutes: 5),
            PomodoroPreset(focusMinutes: 50, breakMinutes: 10)
        ]
        // TESTING ONLY: delete before pushing
        // A 1-minute card to try a whole session quickly. #if DEBUG keeps it out of App Store builds.
        // #if DEBUG
        // presets.insert(PomodoroPreset(focusMinutes: 1, breakMinutes: 1), at: 0)
        // #endif
        return presets
    }()

    /// Selected when the task's saved settings don't match a card.
    static let standard = PomodoroPreset(focusMinutes: 25, breakMinutes: 5)
}
