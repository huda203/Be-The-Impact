//
//  PomodoroSetupViewModel.swift
//  Pomodoro feature
//
//  Backs "How long can you focus?": picks a preset and a number of rounds,
//  saves them on the TaskItem, and creates the session.
//

import Foundation
import Observation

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

    /// Editable on the setup screen. Writes straight to the task, so the new title is kept.
    var taskTitle: String {
        get { task.title }
        set { task.title = newValue }
    }

    /// "Start focusing" needs a title.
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

    var totalText: String { "about \(TimeFormatting.shortDuration(totalDuration)) in total" }

    // MARK: Start

    /// Saves the choices on the task and returns a session that starts now.
    func startSession() -> PomodoroSessionViewModel {
        task.focusMinutes = selectedPreset.focusMinutes
        task.breakMinutes = selectedPreset.breakMinutes
        task.rounds = rounds
        return PomodoroSessionViewModel(task: task)
    }
}
