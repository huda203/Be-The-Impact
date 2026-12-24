//
//  PomodoroSession.swift
//  Pomodoro feature
//
//  What the session screens need from a Pomodoro style's rules, and the phases
//  a session moves through.
//
//  ClassicPomodoroSession and FlexiblePomodoroSession both conform, so the view model
//  and screens work with either style without checking which one it is. Adding a style
//  means writing one more conforming type; nothing else needs a new `switch`.
//
//  Every question takes a date ("what is the state at `now`?") instead of counting
//  ticks, so the answer is right even after the app was in the background.
//

import Foundation

/// Where the user is inside a session.
enum PomodoroPhase: Equatable {
    /// Focusing. `round` starts at 1.
    case focus(round: Int)
    /// Resting after `afterRound`. Stays here when the break runs out,
    /// until the user taps "Back to focus".
    case onBreak(afterRound: Int)
    /// The session is over: Classic's last round ended, or Flexible's "Done".
    case finished
}

protocol PomodoroSession {
    var phase: PomodoroPhase { get }

    /// The planned number of rounds, or nil when there is no plan (Flexible).
    var plannedRounds: Int? { get }
    /// Focus rounds that have ended so far.
    var completedRounds: Int { get }
    /// True while the big timer counts up (Flexible focus) instead of down.
    var countsUp: Bool { get }

    /// The big timer: time left when counting down, time focused when counting up.
    func displayTime(at now: Date) -> TimeInterval
    /// 0…1, drives the hourglass.
    func progress(at now: Date) -> Double
    /// True when the break has run out and is waiting for "Back to focus".
    func isBreakOver(at now: Date) -> Bool
    /// Real focus time so far, for the completion screen.
    func focusedTime(at now: Date) -> TimeInterval

    /// The break shown in the "Break earned" pill: ready to take during focus,
    /// being taken during a break. nil when the style has no pill (Classic).
    func earnedBreak(at now: Date) -> TimeInterval?
    /// Whether "Take my break" can be used right now.
    func canTakeBreak(at now: Date) -> Bool

    /// Call whenever the time may have moved on (every tick, and when the app comes back).
    mutating func update(at now: Date)
    /// "Take my break" (Flexible).
    mutating func takeBreak(at now: Date)
    /// "Back to focus".
    mutating func startNextRound(at now: Date)
    /// Ends the session and moves to `.finished` (Flexible's "Done").
    mutating func finish(at now: Date)
}
