//
//  BreakView.swift
//  Pomodoro feature
//
//  "Great job!" break screen, for both styles. It only takes plain values;
//  Flexible passes its earned break, shown in a pill instead of the subtitle. The "Saved for later"
//  distraction list will be added below the timer in step 4.
//
//  The next focus round never starts by itself: when the break reaches 0:00,
//  the screen waits for "Back to focus". The same button skips the break early.
//

import SwiftUI

struct BreakView: View {
    let remaining: TimeInterval
    let progress: Double
    let isOver: Bool
    /// Flexible: the length of this break, shown in a pill instead of the subtitle.
    var earnedBreak: TimeInterval? = nil
    let onBackToFocus: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Great job!")
                    .font(.title2.bold())
                    .foregroundStyle(Color.appInk)
                    .accessibilityAddTraits(.isHeader)
                if let earnedBreak {
                    EarnedBreakPill(time: earnedBreak)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 12)
                } else {
                    Text(isOver ? "Break's over. Start when you're ready." : "Take a break. You earned it.")
                        .font(.subheadline)
                        .foregroundStyle(Color.appGray)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Spacer(minLength: 24)

            // Inside PomodoroSessionView the session's shared hourglass is drawn here instead.
            HourglassSlot(progress: progress, isBreak: true, isRunning: !isOver)
                .frame(maxHeight: 220)

            TimerReadout(time: remaining, spokenSuffix: "left in your break")
                .padding(.top, 24)
            
            // Same height as the focus screen's round dashes, so the hourglass
            // stays in exactly the same place when it flips.
            Color.clear
                .frame(height: 4)
                .padding(.top, 12)
                .accessibilityHidden(true)

            Spacer(minLength: 24)

            // Outlined like the design while resting; switches to the main
            // button when the break is over, so the next step is obvious.
            if isOver {
                PrimaryButton(title: "Back to focus", action: onBackToFocus)
            } else {
                SecondaryButton(title: "Back to focus", action: onBackToFocus)
                    .accessibilityHint("Ends your break early")
            }
        }
    }
}

#Preview("Break running") {
    BreakView(remaining: 192, progress: 0.36, isOver: false, onBackToFocus: {})
        .padding()
        .background(Color.appBackground)
}

#Preview("Break over") {
    BreakView(remaining: 0, progress: 1, isOver: true, onBackToFocus: {})
        .padding()
        .background(Color.appBackground)
}

#Preview("Flexible break") {
    BreakView(remaining: 150, progress: 0.5, isOver: false, earnedBreak: 5 * 60, onBackToFocus: {})
        .padding()
        .background(Color.appBackground)
}
