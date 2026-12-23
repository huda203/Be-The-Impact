//
//  FocusSessionView.swift
//  Pomodoro feature
//
//  The focus round, for both styles.
//  Classic: "Math revision / Focus · round 2 of 4", hourglass, 18:20 (counting down),
//  round dashes, "I got distracted".
//  Flexible: "Math revision", hourglass, 23:14 "focused so far", "Break earned" pill,
//  "I got distracted", "Stop and take my break".
//  It only displays values; PomodoroSessionView feeds it from the view model.
//

import SwiftUI

struct FocusSessionView: View {
    let taskTitle: String
    /// "Focus · round 2 of 4". Empty hides it (Flexible).
    let subtitle: String
    let time: TimeInterval
    /// Flexible: the timer counts up and shows "focused so far".
    var countsUp = false
    let progress: Double
    let currentRound: Int
    /// nil hides the round dashes (Flexible has no planned rounds).
    let totalRounds: Int?
    /// Flexible: the break ready to take, shown in the pill.
    var earnedBreak: TimeInterval? = nil
    var canTakeBreak = false
    /// Flexible: "Stop and take my break". nil hides the button (Classic).
    var onTakeBreak: (() -> Void)? = nil

    private static let takeBreakHint = "Focus for 5 minutes to earn another minute of break."

    var body: some View {
        VStack(spacing: 0) {
            VStack(alignment: .leading, spacing: 4) {
                Text(taskTitle)
                    .font(.title2.bold())
                    .foregroundStyle(Color.appInk)
                    .accessibilityAddTraits(.isHeader)
                if !subtitle.isEmpty {
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(Color.appGray)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Spacer(minLength: 24)

            HourglassSlot(progress: progress)
                .frame(maxHeight: 220)

            TimerReadout(time: time, spokenSuffix: countsUp ? "focused so far" : "left", countsUp: countsUp)
                .padding(.top, 24)

            if countsUp {
                Text("focused so far")
                    .font(.subheadline)
                    .foregroundStyle(Color.appGray)
                    .accessibilityHidden(true)   // already read with the timer
            }

            if let totalRounds {
                RoundIndicator(currentRound: currentRound, totalRounds: totalRounds)
                    .padding(.top, 12)
            }

            if let earnedBreak {
                EarnedBreakPill(time: earnedBreak)
                    .padding(.top, 8)
            }

            Spacer(minLength: 24)

            // Distractions come in step 4. The button is here so the layout matches the design.
            SecondaryButton(title: "I got distracted") { }
                .disabled(true)
                .opacity(0.4)

            if let onTakeBreak {
                PrimaryButton(title: "Stop and take my break", action: onTakeBreak)
                    .disabled(!canTakeBreak)
                    .opacity(canTakeBreak ? 1 : 0.4)
                    .accessibilityHint(canTakeBreak ? "" : Self.takeBreakHint)
                    .padding(.top, 12)

                // Kept in the layout when hidden, so nothing moves when the button turns on.
                Text(Self.takeBreakHint)
                    .font(.footnote)
                    .foregroundStyle(Color.appGray)
                    .multilineTextAlignment(.center)
                    .padding(.top, 8)
                    .opacity(canTakeBreak ? 0 : 1)
                    .accessibilityHidden(true)   // read as the button's hint instead
            }
        }
    }
}

#Preview("Classic") {
    FocusSessionView(
        taskTitle: "Math revision",
        subtitle: "Focus · round 2 of 4",
        time: 1100,
        progress: 0.27,
        currentRound: 2,
        totalRounds: 4
    )
    .padding()
    .background(Color.appBackground)
}

#Preview("Flexible") {
    FocusSessionView(
        taskTitle: "Math revision",
        subtitle: "",
        time: 23 * 60 + 14,
        countsUp: true,
        progress: 0.46,
        currentRound: 1,
        totalRounds: nil,
        earnedBreak: 4 * 60,
        canTakeBreak: true,
        onTakeBreak: {}
    )
    .padding()
    .background(Color.appBackground)
}

#Preview("Flexible – before the first break") {
    FocusSessionView(
        taskTitle: "Math revision",
        subtitle: "",
        time: 3 * 60,
        countsUp: true,
        progress: 0.06,
        currentRound: 1,
        totalRounds: nil,
        earnedBreak: 0,
        canTakeBreak: false,
        onTakeBreak: {}
    )
    .padding()
    .background(Color.appBackground)
}
