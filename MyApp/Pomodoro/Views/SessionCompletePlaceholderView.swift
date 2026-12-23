//
//  SessionCompletePlaceholderView.swift
//  Pomodoro feature
//
//  TEMPORARY. Huda is building the real celebration screen.
//  When it's ready, replace this view in PomodoroSessionView's `.finished` case.
//
//  It does NOT mark the task as done: finishing a Pomodoro session
//  is not the same as finishing the task.
//

import SwiftUI

struct SessionCompletePlaceholderView: View {
    let taskTitle: String
    let rounds: Int
    let focusDuration: TimeInterval
    let onDone: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            Spacer()

            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 72))
                .foregroundStyle(Color.appAccent)
                .accessibilityHidden(true)

            Text("Session complete")
                .font(.title2.bold())
                .foregroundStyle(Color.appInk)
                .accessibilityAddTraits(.isHeader)

            Text("You focused on \(taskTitle) for \(rounds) \(rounds == 1 ? "round" : "rounds") (\(TimeFormatting.shortDuration(focusDuration))).")
                .font(.body)
                .foregroundStyle(Color.appGray)
                .multilineTextAlignment(.center)

            Spacer()

            PrimaryButton(title: "Done", action: onDone)
        }
    }
}

#Preview {
    SessionCompletePlaceholderView(taskTitle: "Math revision", rounds: 4, focusDuration: 6000, onDone: {})
        .padding()
        .background(Color.appBackground)
}
