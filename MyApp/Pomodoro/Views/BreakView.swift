//
//  BreakView.swift
//  Pomodoro feature
//
//  "Great job!" break screen, for both styles. It only takes plain values;
//  Flexible passes its earned break, shown in a pill instead of the subtitle.
//
//  The hourglass sits small in the top left, and a stick figure in the middle shows
//  a short activity (BreakActivity.swift). Moving instead of scrolling the phone is
//  the point of the break, so there's nothing to read or tap here but the activity.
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
    /// The activity for this break. PomodoroSessionView picks it, so it survives this screen being rebuilt.
    let activity: BreakActivity
    let onBackToFocus: () -> Void
    let onShowAnotherActivity: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 16) {
                // Inside PomodoroSessionView the session's shared hourglass is drawn here instead.
                // It shrinks and glides into this corner while it flips.
                HourglassSlot(progress: progress, isBreak: true, isRunning: !isOver)
                    .frame(width: 80, height: 112)

                VStack(alignment: .leading, spacing: 4) {
                    Text("Great job!")
                        .font(.title2.bold())
                        .foregroundStyle(Color.appInk)
                        .accessibilityAddTraits(.isHeader)
                    if let earnedBreak {
                        EarnedBreakPill(time: earnedBreak)
                            .padding(.top, 4)
                    } else {
                        Text(isOver ? "Break's over. Start when you're ready." : "Take a break. You earned it.")
                            .font(.subheadline)
                            .foregroundStyle(Color.appGray)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            Spacer(minLength: 16)

            VStack(spacing: 4) {
                Text("TRY THIS")
                    .font(.caption.weight(.semibold))
                    .tracking(1.5)
                    .foregroundStyle(Color.appGray)
                Text(activity.name)
                    .font(.title3.bold())
                    .foregroundStyle(Color.appInk)
            }
            .accessibilityElement(children: .combine)

            // A new activity starts from its first pose and fades in.
            StickFigureView(activity: activity)
                .frame(maxHeight: 220)
                .padding(.top, 12)
                .id(activity.name)
                .transition(.opacity)

            TimerReadout(time: remaining, spokenSuffix: String(localized: "left in your break"))
                .padding(.top, 16)

            Text(activity.tip)
                .font(.subheadline)
                .foregroundStyle(Color.appGray)
                .multilineTextAlignment(.center)
                .padding(.top, 4)

            Spacer(minLength: 24)

            // Outlined like the design while resting; switches to the main
            // button when the break is over, so the next step is obvious.
            if isOver {
                PrimaryButton(title: String(localized: "Back to focus"), action: onBackToFocus)
            } else {
                SecondaryButton(title: String(localized: "Back to focus"), action: onBackToFocus)
                    .accessibilityHint("Ends your break early")

                Button("Show another activity", action: onShowAnotherActivity)
                    .font(.subheadline)
                    .foregroundStyle(Color.appInk)
                    .frame(minHeight: 44)
                    .padding(.top, 4)
                    .accessibilityHint("Picks a different activity for this break")
            }
        }
    }
}

#Preview("Break running") {
    BreakView(remaining: 192, progress: 0.36, isOver: false, activity: .jumpingJacks,
              onBackToFocus: {}, onShowAnotherActivity: {})
        .padding()
        .background(Color.appBackground)
}

#Preview("Break over") {
    BreakView(remaining: 0, progress: 1, isOver: true, activity: .squats,
              onBackToFocus: {}, onShowAnotherActivity: {})
        .padding()
        .background(Color.appBackground)
}

#Preview("Flexible break") {
    BreakView(remaining: 150, progress: 0.5, isOver: false, earnedBreak: 5 * 60, activity: .reachUpTall,
              onBackToFocus: {}, onShowAnotherActivity: {})
        .padding()
        .background(Color.appBackground)
}

#Preview("Show another activity") {
    struct Demo: View {
        @State private var index = 0
        var body: some View {
            BreakView(remaining: 192, progress: 0.36, isOver: false, activity: BreakActivity.all[index],
                      onBackToFocus: {},
                      onShowAnotherActivity: {
                          withAnimation { index = BreakActivity.randomIndex(otherThan: index) }
                      })
                .padding()
                .background(Color.appBackground)
        }
    }
    return Demo()
}
