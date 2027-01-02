//
//  FocusSessionView.swift
//  Pomodoro feature
//
//  The focus round, for both styles.
//  Classic: title, "Focus · round 2 of 4", hourglass, countdown, round dashes, "I got distracted".
//  Flexible: title, "Break earned" pill, hourglass, count-up "focused so far",
//  the hint, "I got distracted" + "Take my break", then "Done".
//  Both: an eye button next to the timer hides the numbers (the hourglass keeps going).
//  It only displays values and reports taps; PomodoroSessionView connects it to the view model.
//  Optional actions (nil = button hidden) are how one screen serves both styles.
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
    /// Flexible: "Take my break". nil hides the button (Classic).
    var onTakeBreak: (() -> Void)? = nil
    /// Flexible: "Done", ends the session and shows the summary. nil hides the button (Classic).
    var onDone: (() -> Void)? = nil
    /// "I got distracted": opens the sheet to write the distraction down.
    let onGotDistracted: () -> Void

    private static let takeBreakHint = ""

    /// The eye button's choice. Remembered between sessions, so it stays how the user left it.
    @AppStorage("hidesFocusTimer") private var hidesTimer = false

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
                        .foregroundStyle(.secondary)   // passes the contrast check
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Spacer(minLength: 24)

            // Flexible: above the hourglass, like the design.
            if let earnedBreak {
                EarnedBreakPill(time: earnedBreak)
                    .padding(.bottom, 16)
            }

            HourglassSlot(progress: progress)
                .frame(maxHeight: 220)

            HStack(spacing: 8) {
                // An invisible copy of the eye button, so the numbers stay centered.
                eyeButton.hidden().accessibilityHidden(true)
                TimerReadout(time: time, spokenSuffix: countsUp ? "focused so far" : "left",
                             countsUp: countsUp, isHidden: hidesTimer)
                eyeButton
            }
            .padding(.top, 24)

            if countsUp {
                Text("focused so far")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .accessibilityHidden(true)   // already read with the timer
            }

            if let totalRounds {
                RoundIndicator(currentRound: currentRound, totalRounds: totalRounds)
                    .padding(.top, 12)
            }

            Spacer(minLength: 24)

            if let onTakeBreak {
                // Kept in the layout when hidden, so nothing moves when the button turns on.
                Text(Self.takeBreakHint)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.bottom, 8)
                    .opacity(canTakeBreak ? 0 : 1)
                    .accessibilityHidden(true)   // read as the button's hint instead

                // Side by side like the design; stacked if the text is too big to fit (large Dynamic Type).
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 12) {
                        distractedButton
                        takeBreakButton(onTakeBreak)
                    }
                    VStack(spacing: 12) {
                        distractedButton
                        takeBreakButton(onTakeBreak)
                    }
                }
            } else {
                distractedButton
            }

            if let onDone {
                PrimaryButton(title: String(localized: "Done"), action: onDone)
                    .accessibilityHint("Ends the session and shows how long you focused")
                    .padding(.top, 12)
            }
        }
    }

    /// Shows or hides the timer's numbers. Just the icon, no background: the system's
    /// borderless style still dims it while pressed (the HIG's press state). A fixed
    /// 44 × 44 pt frame keeps the tap size (HIG minimum) and stops it moving when the icon
    /// swaps. The SF Symbol eye / eye.slash is the familiar show/hide icon (like password
    /// fields), and the label is what VoiceOver reads.
    private var eyeButton: some View {
        Button { hidesTimer.toggle() } label: {
            Label(hidesTimer ? "Show timer" : "Hide timer",
                  systemImage: hidesTimer ? "eye.slash" : "eye")
                .labelStyle(.iconOnly)
                .font(.title2)
                .foregroundStyle(Color(.secondaryLabel))
                .contentTransition(.symbolEffect(.replace))   // the system's icon swap (off with Reduce Motion)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.borderless)
        .sensoryFeedback(.selection, trigger: hidesTimer)
    }

    private var distractedButton: some View {
        SecondaryButton(title: String(localized: "I got distracted"), action: onGotDistracted)
            .accessibilityHint("Write it down for later. Your timer keeps running.")
    }

    private func takeBreakButton(_ action: @escaping () -> Void) -> some View {
        PrimaryButton(title: String(localized: "Take my break"), action: action)
            .disabled(!canTakeBreak)
            .opacity(canTakeBreak ? 1 : 0.4)
            .accessibilityHint(canTakeBreak ? "" : Self.takeBreakHint)
    }
}

// MARK: - Round dashes

/// Classic's dashes under the timer, one per round: done rounds dark,
/// the current one in the accent color, later ones faint.
private struct RoundIndicator: View {
    let currentRound: Int   // starts at 1
    let totalRounds: Int

    var body: some View {
        HStack(spacing: 6) {
            ForEach(1...max(totalRounds, 1), id: \.self) { round in
                Capsule()
                    .fill(color(for: round))
                    .frame(width: 22, height: 4)
            }
        }
        // The subtitle already says "round 2 of 4", so VoiceOver skips the dashes.
        .accessibilityHidden(true)
    }

    private func color(for round: Int) -> Color {
        if round < currentRound { return Color.appInk }
        if round == currentRound { return Color.appAccent }
        return Color.appGray.opacity(0.3)
    }
}

#Preview("Classic") {
    FocusSessionView(
        taskTitle: "Math revision",
        subtitle: "Focus · round 2 of 4",
        time: 1100,
        progress: 0.27,
        currentRound: 2,
        totalRounds: 4,
        onGotDistracted: {}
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
        onTakeBreak: {},
        onDone: {},
        onGotDistracted: {}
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
        onTakeBreak: {},
        onDone: {},
        onGotDistracted: {}
    )
    .padding()
    .background(Color.appBackground)
}
