//
//  SessionCompleteView.swift
//  Pomodoro feature
//
//  The Pomodoro completion screen, for both styles. Same look as Huda's
//  "You did it!" screen for break-down tasks (it reuses her ConfettiView, with
//  its sound), plus the focus summary and this session's distractions under
//  "Saved for later".
//
//  Entrance: the session's hourglass shrinks and fades into the middle of the
//  check circle (through the invisible HourglassSlot below), the check pops in,
//  the text and list rise in, then the confetti bursts.
//
//  It does NOT mark the task as done: finishing a Pomodoro session
//  is not the same as finishing the task.
//

import SwiftUI

struct SessionCompleteView: View {
    let taskTitle: String
    let rounds: Int
    let focusDuration: TimeInterval
    /// This session's distractions, oldest first. Empty hides the list.
    var distractions: [String] = []
    let onDone: () -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var showsCheck = false
    @State private var showsText = false
    @State private var showsConfetti = false

    var body: some View {
        VStack(spacing: 16) {
            Spacer()

            // Same check mark as Huda's screen.
            ZStack {
                // Where the session's hourglass shrinks into. Invisible: the shared
                // hourglass is drawn over it inside PomodoroSessionView, and fades out there.
                HourglassSlot(progress: 1)
                    .frame(width: 128, height: 128)
                    .opacity(0)

                ZStack {
                    Circle()
                        .fill(Color.appAccent)
                        .frame(width: 180, height: 180)
                    Circle()
                        .fill(Color.appInk)
                        .frame(width: 128, height: 128)
                    Image(systemName: "checkmark")
                        .font(.system(size: 56, weight: .bold))
                        .foregroundStyle(Color.white)
                }
                .scaleEffect(showsCheck || reduceMotion ? 1 : 0.4)
                .opacity(showsCheck ? 1 : 0)
            }
            .accessibilityHidden(true)

            Group {   // the words come in together, just after the check
                Text("You did it!")
                    .font(.largeTitle.bold())
                    .foregroundStyle(Color.appInk)
                    .accessibilityAddTraits(.isHeader)

                Text("You focused on \(taskTitle) for \(rounds) \(rounds == 1 ? "round" : "rounds") (\(TimeFormatting.shortDuration(focusDuration))).")
                    .font(.subheadline)
                    .foregroundStyle(Color.appGray)
                    .multilineTextAlignment(.center)

                if !distractions.isEmpty {
                    // Only the list scrolls when there are too many notes; the check mark and title stay put.
                    ViewThatFits(in: .vertical) {
                        savedForLater
                        ScrollView { savedForLater }
                    }
                    .padding(.top, 16)
                }
            }
            .opacity(showsText ? 1 : 0)
            .offset(y: showsText || reduceMotion ? 0 : 16)

            Spacer()

            PrimaryButton(title: "Done", action: onDone)
                .opacity(showsText ? 1 : 0)
        }
        .onAppear(perform: playEntrance)
        // Huda's confetti burst and sound. Over everything, but taps go through to "Done".
        // Skipped with Reduce Motion, since it fills the screen with moving pieces.
        // TODO: turn on when Huda's ConfettiView, "DeepPlum" color and success.mp3 are in the project:
        // delete the two lines marked "until confetti", and remove the // from the three lines below them.
        .overlay {
            if showsConfetti && !reduceMotion {
                Color.clear   // until confetti
                    .accessibilityHidden(true)   // until confetti
//                ConfettiView()
//                    .allowsHitTesting(false)
//                    .accessibilityHidden(true)
            }
        }
    }

    /// Check pops in as the hourglass fades into it, then the words, then the confetti.
    private func playEntrance() {
        if reduceMotion {
            withAnimation(.easeOut(duration: 0.3)) {
                showsCheck = true
                showsText = true
            }
            return
        }
        withAnimation(.spring(duration: 0.55, bounce: 0.45).delay(0.25)) { showsCheck = true }
        withAnimation(.easeOut(duration: 0.4).delay(0.55)) { showsText = true }
        Task {
            try? await Task.sleep(for: .seconds(0.5))
            showsConfetti = true
        }
    }

    private var savedForLater: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("SAVED FOR LATER")
                .font(.caption.weight(.semibold))
                .tracking(1.5)
                .foregroundStyle(Color.appGray)
                .accessibilityAddTraits(.isHeader)

            VStack(alignment: .leading, spacing: 0) {
                ForEach(Array(distractions.enumerated()), id: \.offset) { index, note in
                    HStack(spacing: 12) {
                        Image(systemName: "bookmark")
                            .foregroundStyle(Color.appAccent)
                            .accessibilityHidden(true)
                        Text(note)
                            .font(.body)
                            .foregroundStyle(Color.appInk)
                        Spacer(minLength: 0)
                    }
                    .padding(.vertical, 12)
                    if index < distractions.count - 1 {
                        Divider()
                    }
                }
            }
            .padding(.horizontal, 16)
            .background(Color(.systemBackground), in: RoundedRectangle(cornerRadius: 16))
        }
    }
}

#Preview("With distractions") {
    SessionCompleteView(taskTitle: "Math revision", rounds: 4, focusDuration: 6000,
                                   distractions: ["Check my phone", "Text Sara back"], onDone: {})
        .padding()
        .background(Color.appBackground)
}

#Preview("No distractions") {
    SessionCompleteView(taskTitle: "Math revision", rounds: 4, focusDuration: 6000, onDone: {})
        .padding()
        .background(Color.appBackground)
}
