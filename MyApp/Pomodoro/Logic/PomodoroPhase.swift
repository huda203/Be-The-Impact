//
//  PomodoroPhase.swift
//  Pomodoro feature
//
//  Where the user is inside a session. Shared by Classic now and Flexible later.
//

import Foundation

enum PomodoroPhase: Equatable {
    /// Focusing. `round` starts at 1.
    case focus(round: Int)
    /// Resting after `afterRound`. Stays here when the break runs out,
    /// until the user taps "Back to focus".
    case onBreak(afterRound: Int)
    /// All rounds done.
    case finished
}
