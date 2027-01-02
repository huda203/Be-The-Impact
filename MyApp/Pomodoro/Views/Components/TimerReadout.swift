//
//  TimerReadout.swift
//  Pomodoro feature
//
//  The big "18:20" under the hourglass, on the focus and break screens.
//  VoiceOver reads it as words ("18 minutes 20 seconds left").
//  With `isHidden` (the eye button on the focus screen), it shows "––:––" instead.
//  Its width stays the same when the numbers change (25:00 → 9:59) or hide, so
//  nothing next to it (the eye button) moves.
//

import SwiftUI

struct TimerReadout: View {
    let time: TimeInterval
    /// Added after the spoken time, e.g. "left" or "left in your break".
    var spokenSuffix: String = String(localized: "left")
    /// Flexible focus counts up. Rounded down so it shows whole seconds passed
    /// (0:00, 0:01…); countdowns are left to TimeFormatting, which rounds up.
    var countsUp = false
    /// Shows dashes instead of the numbers. Same font and size, so nothing moves.
    var isHidden = false

    /// Grows with Dynamic Type, like a text style would.
    @ScaledMetric(relativeTo: .largeTitle) private var size: CGFloat = 56

    var body: some View {
        let shown = countsUp ? time.rounded(.down) : time
        ZStack {
            // The widest text this timer can show, invisible: it sets a fixed width,
            // so "4:58", "25:00" and "––:––" all take the same space.
            // Formatted like the timer, so it's as wide in every language's digits.
            Text(verbatim: TimeFormatting.clock(shown >= 3600 ? 3600 : 600))
                .hidden()
            Text(verbatim: isHidden ? "––:––" : TimeFormatting.clock(shown))
                .foregroundStyle(isHidden ? Color.secondary : Color.appInk)
        }
        .font(.system(size: size, weight: .bold, design: .rounded))
        .monospacedDigit()                 // every digit is the same width
        .lineLimit(1)
        .minimumScaleFactor(0.5)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(isHidden ? "Timer hidden" : "\(TimeFormatting.spoken(shown)) \(spokenSuffix)")
        .accessibilityAddTraits(isHidden ? [] : .updatesFrequently)
    }
}

#Preview {
    VStack {
        TimerReadout(time: 1100)
        TimerReadout(time: 1100, isHidden: true)
        TimerReadout(time: 0)
    }
    .padding()
    .background(Color.appBackground)
}
