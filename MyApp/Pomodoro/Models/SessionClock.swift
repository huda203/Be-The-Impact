//
//  SessionClock.swift
//  Pomodoro feature
//
//  Times one phase (a focus round or a break) using dates, not ticks.
//  iOS suspends timers in the background, so counting ticks would drift.
//  Asking "how much time is left at this date?" is always correct,
//  however long the app was away.
//

import Foundation

struct SessionClock: Equatable {
    // Elapsed time is clamped to 0…duration, so a clock read before it starts
    // or long after it ends still gives sensible numbers.
    let startedAt: Date
    let duration: TimeInterval

    var endDate: Date { startedAt.addingTimeInterval(duration) }

    func elapsed(at now: Date) -> TimeInterval {
        min(max(now.timeIntervalSince(startedAt), 0), duration)
    }

    func remaining(at now: Date) -> TimeInterval {
        duration - elapsed(at: now)
    }

    /// 0 at the start of the phase, 1 when it is over. Drives the hourglass.
    func progress(at now: Date) -> Double {
        guard duration > 0 else { return 1 }
        return elapsed(at: now) / duration
    }

    func isOver(at now: Date) -> Bool {
        now >= endDate
    }
}
