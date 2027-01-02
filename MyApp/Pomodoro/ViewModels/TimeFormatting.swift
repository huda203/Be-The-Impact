//
//  TimeFormatting.swift
//  Pomodoro feature
//
//  Turns seconds into the text the designs show, plus spoken versions for VoiceOver.
//

import Foundation

/// An enum with no cases: just a namespace for these functions.
enum TimeFormatting {
    /// Whole seconds shown on screen. Rounds up, so the timer shows 25:00 at the start
    /// and only reaches 0:00 when the time is really over.
    static func displaySeconds(_ interval: TimeInterval) -> Int {
        Int(max(interval, 0).rounded(.up))
    }

    /// "18:20", "0:00", or "1:05:00" past an hour.
    /// Uses the user's locale, so Arabic shows "١٨:٢٠" (or Western digits if they chose those).
    static func clock(_ interval: TimeInterval) -> String {
        let total = displaySeconds(interval)
        let pattern: Duration.TimeFormatStyle.Pattern = total >= 3600 ? .hourMinuteSecond : .minuteSecond
        return Duration.seconds(total).formatted(.time(pattern: pattern))
    }

    /// "1h 55 min", "45 min" — the style on the setup screen.
    static func shortDuration(_ interval: TimeInterval) -> String {
        let totalMinutes = Int((interval / 60).rounded())
        let hours = totalMinutes / 60
        let minutes = totalMinutes % 60
        switch (hours, minutes) {
        case (0, _): return String(localized: "\(minutes) min")
        case (_, 0): return String(localized: "\(hours)h")
        default:     return String(localized: "\(hours)h \(minutes) min")
        }
    }

    /// "4 min" or "4 min 30 s" — an earned break, exact to the second (Flexible's pill).
    static func minutesAndSeconds(_ interval: TimeInterval) -> String {
        let total = displaySeconds(interval)
        let minutes = total / 60
        let seconds = total % 60
        return seconds == 0
            ? String(localized: "\(minutes) min")
            : String(localized: "\(minutes) min \(seconds) s")
    }

    /// "18 minutes, 20 seconds" — what VoiceOver reads instead of "18:20".
    static func spoken(_ interval: TimeInterval) -> String {
        Duration.seconds(displaySeconds(interval))
            .formatted(.units(allowed: [.hours, .minutes, .seconds], width: .wide))
    }
}
