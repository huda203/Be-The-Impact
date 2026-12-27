//
//  FlexiblePomodoroSession.swift
//  Pomodoro feature
//
//  The Flexible Pomodoro rules as a plain value type: no SwiftUI, no timers.
//  Same idea as ClassicPomodoroSession: give it a date and it tells you the state.
//
//  Rules (agreed with the team):
//  - Focus has no end time: the timer counts up from 0:00.
//  - Every full 5 minutes of focus earns 1 minute of break. Unfinished
//    5-minute stretches earn nothing, but still count as focus time.
//  - "Take my break" works once at least 1 minute of break is available.
//  - Break time not used (by going back to focus early) carries over to the next
//    break, to the second, until the session ends.
//  - When the break reaches 0:00 it waits for "Back to focus", like Classic.
//  - The session ends only when the user taps "Done" (✕ leaves without a summary,
//    and the session can be continued later from My Tasks).


import Foundation

struct FlexiblePomodoroSession: PomodoroSession {
    static let focusPerBreakMinute: TimeInterval = 5 * 60
    static let minimumBreak: TimeInterval = 60

    /// Focus time that fills the hourglass: the nudge time, or 50 minutes when the nudge is off.
    let fullHourglassFocus: TimeInterval

    private(set) var phase: PomodoroPhase = .focus(round: 1)
    private(set) var completedRounds = 0

    /// When the current focus round started (used during focus).
    private var focusStartedAt: Date
    /// The break being taken (used during a break). A break has a fixed length once taken,
    /// so it reuses Classic's SessionClock. Focus doesn't: it has no end.
    private var breakClock = SessionClock(startedAt: .distantPast, duration: 0)
    /// Unused break from earlier rounds, waiting to be added to the next break.
    private var carriedOverBreak: TimeInterval = 0
    /// Focus time of the rounds that have ended (for the completion screen).
    private var focusedBeforeThisRound: TimeInterval = 0

    var plannedRounds: Int? { nil }
    var countsUp: Bool { if case .focus = phase { true } else { false } }

    /// Starts a new session at round 1.
    init(nudgeMinutes: Int?, startedAt: Date) {
        self.fullHourglassFocus = TimeInterval((nudgeMinutes ?? 50) * 60)
        self.focusStartedAt = startedAt
    }

    /// Continues a session left earlier, with its rounds, focus time and carried-over break.
    init(resuming saved: PomodoroProgress, fromStartOfRound: Bool, at now: Date) {
        self.init(nudgeMinutes: saved.nudgeMinutes,
                  startedAt: now.addingTimeInterval(fromStartOfRound ? 0 : -saved.secondsIntoRound))
        completedRounds = saved.completedRounds
        focusedBeforeThisRound = saved.focusedBefore
        carriedOverBreak = saved.carriedOverBreak
        phase = .focus(round: saved.completedRounds + 1)
    }

    // MARK: Reading the time

    /// Focus time in the current round (0 outside focus).
    private func focusThisRound(at now: Date) -> TimeInterval {
        guard case .focus = phase else { return 0 }
        return max(now.timeIntervalSince(focusStartedAt), 0)
    }

    /// 1 minute of break for every full 5 minutes of focus.
    private func breakEarned(byFocusing focus: TimeInterval) -> TimeInterval {
        (focus / Self.focusPerBreakMinute).rounded(.down) * 60
    }

    func displayTime(at now: Date) -> TimeInterval {
        switch phase {
        case .focus:    focusThisRound(at: now)
        case .onBreak:  breakClock.remaining(at: now)
        case .finished: 0
        }
    }

    func progress(at now: Date) -> Double {
        switch phase {
        case .focus:    min(focusThisRound(at: now) / fullHourglassFocus, 1)   // stays full after that
        case .onBreak:  breakClock.progress(at: now)
        case .finished: 1
        }
    }

    func isBreakOver(at now: Date) -> Bool {
        guard case .onBreak = phase else { return false }
        return breakClock.isOver(at: now)
    }

    func focusedTime(at now: Date) -> TimeInterval {
        focusedBeforeThisRound + focusThisRound(at: now)
    }

    func savedProgress(at now: Date) -> PomodoroProgress? {
        switch phase {
        case .focus:
            PomodoroProgress(completedRounds: completedRounds, secondsIntoRound: focusThisRound(at: now),
                             focusedBefore: focusedBeforeThisRound, carriedOverBreak: carriedOverBreak)
        case .onBreak:
            // Left during a break: what's left of it carries over, like going back to focus early.
            PomodoroProgress(completedRounds: completedRounds, secondsIntoRound: 0,
                             focusedBefore: focusedBeforeThisRound, carriedOverBreak: breakClock.remaining(at: now))
        case .finished:
            nil
        }
    }

    func earnedBreak(at now: Date) -> TimeInterval? {
        switch phase {
        case .focus:    carriedOverBreak + breakEarned(byFocusing: focusThisRound(at: now))
        case .onBreak:  breakClock.duration
        case .finished: nil
        }
    }

    func canTakeBreak(at now: Date) -> Bool {
        guard case .focus = phase, let available = earnedBreak(at: now) else { return false }
        return available >= Self.minimumBreak
    }

    // MARK: Moving between phases

    /// Empty on purpose: in Flexible only the user's taps change the phase.
    /// Focus has no end, and a finished break waits for "Back to focus".
    mutating func update(at now: Date) { }

    mutating func takeBreak(at now: Date) {
        guard case .focus(let round) = phase, canTakeBreak(at: now),
              let breakLength = earnedBreak(at: now) else { return }
        endFocusRound(at: now)
        carriedOverBreak = 0                    // now part of this break, so it can't count twice
        breakClock = SessionClock(startedAt: now, duration: breakLength)
        phase = .onBreak(afterRound: round)
    }

    mutating func startNextRound(at now: Date) {
        guard case .onBreak(let round) = phase else { return }
        carriedOverBreak = breakClock.remaining(at: now)   // 0 when the break was used up
        focusStartedAt = now
        phase = .focus(round: round + 1)
    }

    mutating func finish(at now: Date) {
        if case .focus = phase { endFocusRound(at: now) }  // during a break the round was already counted
        carriedOverBreak = 0
        phase = .finished
    }

    /// Adds the current focus round to the totals. A round under 1 second (tapping
    /// "Back to focus" then "Done" right away) isn't counted as a round.
    private mutating func endFocusRound(at now: Date) {
        let focus = focusThisRound(at: now)
        guard focus >= 1 else { return }
        focusedBeforeThisRound += focus
        completedRounds += 1
    }
}
