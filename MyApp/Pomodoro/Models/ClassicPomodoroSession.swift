//
//  ClassicPomodoroSession.swift
//  Pomodoro feature
//
//  The Classic Pomodoro rules as a plain value type: no SwiftUI, no timers.
//  Give it a date and it tells you the phase and the time left,
//  so previews can show any moment of a session.
//
//  Rules (agreed with the team):
//  - Focus round -> break -> focus round ... no break after the last round.
//  - No long break.
//  - When a focus round ends, the break starts on its own,
//    from the moment the round ended (even if the app was in the background).
//  - The next focus round NEVER starts on its own. Only startNextRound() starts it.
//

import Foundation

struct ClassicPomodoroSession: Equatable, PomodoroSession {
    let focusDuration: TimeInterval
    let breakDuration: TimeInterval
    let totalRounds: Int

    private(set) var phase: PomodoroPhase
    private(set) var clock: SessionClock

    /// the app always uses the default.
    init(
        focusMinutes: Int,
        breakMinutes: Int,
        rounds: Int,
        phase: PomodoroPhase = .focus(round: 1),
        phaseStartedAt: Date
    ) {
        // Guard against bad saved values: at least 1 minute of focus and 1 round.
        self.focusDuration = TimeInterval(max(focusMinutes, 1) * 60)
        self.breakDuration = TimeInterval(max(breakMinutes, 0) * 60)
        self.totalRounds = max(rounds, 1)
        self.phase = phase

        let duration: TimeInterval
        switch phase {
        case .focus:   duration = focusDuration
        case .onBreak: duration = breakDuration
        case .finished: duration = 0
        }
        self.clock = SessionClock(startedAt: phaseStartedAt, duration: duration)
    }
    /// Continues a session left earlier. `fromStartOfRound` restarts the interrupted
    /// round; otherwise it continues to the second.
    init(resuming saved: PomodoroProgress, focusMinutes: Int, breakMinutes: Int, rounds: Int,
         fromStartOfRound: Bool, at now: Date) {
        self.init(
            focusMinutes: focusMinutes,
            breakMinutes: breakMinutes,
            rounds: rounds,
            phase: .focus(round: min(saved.completedRounds + 1, max(rounds, 1))),
            phaseStartedAt: now.addingTimeInterval(fromStartOfRound ? 0 : -saved.secondsIntoRound)
        )
    }

    // MARK: Reading the time

    var plannedRounds: Int? { totalRounds }
    var countsUp: Bool { false }

    /// Worked out from the phase, so it can never get out of step with it.
    var completedRounds: Int {
        switch phase {
        case .focus(let round):   round - 1
        case .onBreak(let round): round
        case .finished:           totalRounds
        }
    }

    /// Classic always counts down: the time left in the focus round or break.
    func displayTime(at now: Date) -> TimeInterval { clock.remaining(at: now) }
    func progress(at now: Date) -> Double { clock.progress(at: now) }

    func isBreakOver(at now: Date) -> Bool {
        guard case .onBreak = phase else { return false }
        return clock.isOver(at: now)
    }

    /// Focus time for the completion screen. Classic rounds never end early, and ending
    /// with ✕ skips the completion screen, so the planned total is the real one.
    func focusedTime(at now: Date) -> TimeInterval { focusDuration * Double(totalRounds) }
    
    func savedProgress(at now: Date) -> PomodoroProgress? {
        switch phase {
        case .focus(let round):   PomodoroProgress(completedRounds: round - 1, secondsIntoRound: clock.elapsed(at: now))
        case .onBreak(let round): PomodoroProgress(completedRounds: round, secondsIntoRound: 0)
        case .finished:           nil
        }
    }
    
    
    // Not part of Classic: breaks are fixed, and the session ends by itself after the last round.
    func earnedBreak(at now: Date) -> TimeInterval? { nil }
    func canTakeBreak(at now: Date) -> Bool { false }
    mutating func takeBreak(at now: Date) { }
    mutating func finish(at now: Date) { }

    // MARK: Moving between phases

    /// Only a finished focus round moves the session forward; breaks wait for the user.
    mutating func update(at now: Date) {
        guard case .focus(let round) = phase, clock.isOver(at: now) else { return }

        // Start the next phase from the moment the round ended, not from "now",
        // so time spent in the background is counted correctly.
        let roundEnd = clock.endDate
        if round >= totalRounds {
            phase = .finished
            clock = SessionClock(startedAt: roundEnd, duration: 0)
        } else {
            phase = .onBreak(afterRound: round)
            clock = SessionClock(startedAt: roundEnd, duration: breakDuration)
        }
    }

    /// "Back to focus": skips the rest of the break, or leaves a finished break.
    mutating func startNextRound(at now: Date) {
        guard case .onBreak(let round) = phase else { return }
        phase = .focus(round: round + 1)
        clock = SessionClock(startedAt: now, duration: focusDuration)
    }
}
