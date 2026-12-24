//
//  TimerReadout.swift
//  Pomodoro feature
//
//  The big "18:20" under the hourglass, on the focus and break screens.
//  VoiceOver reads it as words ("18 minutes 20 seconds left").
//

import SwiftUI

struct TimerReadout: View {
    let time: TimeInterval
    /// Added after the spoken time, e.g. "left" or "left in your break".
    var spokenSuffix: String = "left"
    /// Flexible focus counts up. Rounded down so it shows whole seconds passed
    /// (0:00, 0:01…); countdowns are left to TimeFormatting, which rounds up.
    var countsUp = false

    /// Grows with Dynamic Type, like a text style would.
    @ScaledMetric(relativeTo: .largeTitle) private var size: CGFloat = 56

    var body: some View {
        let shown = countsUp ? time.rounded(.down) : time
        Text(TimeFormatting.clock(shown))
            .font(.system(size: size, weight: .bold, design: .rounded))
            .monospacedDigit()                 // digits don't jump around as they change
            .foregroundStyle(Color.appInk)
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .accessibilityLabel("\(TimeFormatting.spoken(shown)) \(spokenSuffix)")
            .accessibilityAddTraits(.updatesFrequently)
    }
}

#Preview {
    VStack {
        TimerReadout(time: 1100)
        TimerReadout(time: 0)
    }
    .padding()
    .background(Color.appBackground)
}
