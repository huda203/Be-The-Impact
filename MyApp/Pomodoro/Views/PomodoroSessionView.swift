//
//  PomodoroSessionView.swift
//  Pomodoro feature
//
//  The full-screen session, for both Classic and Flexible. Shows the focus, break
//  or completion screen for the current phase, and owns everything they share:
//  the ✕ button and alerts, the clock, haptics and tick sound, the shared hourglass,
//  the break activity, the distraction sheet and Flexible's nudge.
//  The three screens only display values; this view connects them to the view model.
//

import SwiftUI
import SwiftData
import AVFoundation   // the tick sound

struct PomodoroSessionView: View {
    @Bindable var viewModel: PomodoroSessionViewModel

    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    /// Back to New task after ✕ or Done. Does nothing when opened from My Tasks,
    /// so the user lands back where they came from.
    @Environment(\.backToHome) private var backToHome

    /// The break's activity, as an index into BreakActivity.all. Kept here, not in BreakView,
    /// because BreakView is rebuilt for every break and couldn't remember the last one.
    @State private var breakActivity = BreakActivity.randomIndex(otherThan: nil)

    /// Flexible's "Done" asks before ending the session.
    @State private var isConfirmingDone = false
    /// Shows the "I got distracted" sheet.
    @State private var isWritingDistraction = false
    /// Plays tick.wav for the last 5 seconds. Loaded once so every tick starts instantly.
    @State private var tickPlayer: AVAudioPlayer?

    var body: some View {
        VStack(spacing: 0) {
            closeButtonRow
            content
        }
        // Focus/break fades out when the session ends; the completion screen animates itself in.
        .animation(.easeOut(duration: 0.3), value: viewModel.isActive)
        // One hourglass for the whole session, drawn over the focus/break screen's
        // hourglass spot, so it flips between focus and break instead of being replaced.
        .sharedHourglass(
            progress: viewModel.progress,
            isBreak: viewModel.isOnBreak,
            isRunning: !viewModel.isBreakOver,
            isFinished: !viewModel.isActive
        )
        // Flexible's nudge: a small message that never blocks or pauses anything.
        .overlay(alignment: .top) {
            if viewModel.isShowingNudge {
                nudgeMessage
            }
        }
        .animation(.easeOut(duration: 0.3), value: viewModel.isShowingNudge)
        // Same bottom padding as PomodoroSetupView's "Start focusing",
        // so the bottom buttons line up across the screens.
        .padding(.horizontal)
        .padding(.bottom, 60)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.appBackground)
        // Redraws the time while the screen is visible.
        .task { await viewModel.runClock() }
        .onAppear {
            // Keeps the screen on while a session is open, so the timer stays visible.
            UIApplication.shared.isIdleTimerDisabled = true
            // Load the tick once, so every tick starts instantly.
            if tickPlayer == nil, let url = Bundle.main.url(forResource: "tick", withExtension: "wav") {
                tickPlayer = try? AVAudioPlayer(contentsOf: url)
                tickPlayer?.prepareToPlay()
            }
        }
        // Lets the phone lock normally again once the session ends or closes.
        .onDisappear { UIApplication.shared.isIdleTimerDisabled = false }
        .onChange(of: viewModel.isActive) { _, isActive in
            if !isActive { UIApplication.shared.isIdleTimerDisabled = false }
        }
        // A new random activity each break, never the same as the last one.
        .onChange(of: viewModel.isOnBreak) { _, isOnBreak in
            if isOnBreak { breakActivity = BreakActivity.randomIndex(otherThan: breakActivity) }
        }
        // Catches up at once after the app was in the background. Saves when leaving,
        // in case iOS closes the app while it's away; ▶ on My Tasks can still continue it.
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active { viewModel.refresh() }
            if newPhase == .background { viewModel.saveProgressForLater() }
        }
        // A gentle tap when a round or the whole session ends, not on the user's own taps.
        // (Flexible's phases only change when the user taps, so it skips this,
        // except for the end of the session, which is a celebration in both styles.)
        .sensoryFeedback(trigger: viewModel.phase) { _, newPhase in
            guard !viewModel.isOpenEnded || newPhase == .finished else { return nil }
            switch newPhase {
            case .onBreak, .finished: return .success
            case .focus: return nil
            }
        }
        // A soft tick on each of the last 5 seconds before a break or the end of the session.
        // Only when the number goes down by exactly one while the app is open, so coming
        // back from the background never plays a burst of ticks. Follows the silent switch.
        .onChange(of: countdownSecond) { old, new in
            guard let old, let new, old - new == 1, (1...5).contains(new), scenePhase == .active else { return }
            tickPlayer?.currentTime = 0   // restart from the beginning on each tick
            tickPlayer?.play()
        }
        // Flexible's nudge: a light tap, only when it happens on time.
        .sensoryFeedback(.impact(weight: .light), trigger: viewModel.nudgeHapticCount)
        .onChange(of: viewModel.isShowingNudge) { _, isShowing in
            if isShowing { AccessibilityNotification.Announcement(viewModel.nudgeText).post() }
        }
        .alert("Stop session", isPresented: $viewModel.isConfirmingEnd) {
            Button("Keep going", role: .cancel) { }
            // ✕ leaves without a summary in both styles. Flexible's summary is behind "Done".
            // Saves where the user stopped, so ▶ on My Tasks can continue it.
            Button("Stop session", role: .destructive) {
                viewModel.saveProgressForLater()
                dismiss()
                backToHome()
            }
        } message: {
            Text("Are you sure you want to stop this session?")
        }
        // The timer keeps running behind it.
        .sheet(isPresented: $isWritingDistraction) {
            DistractionSheet(alreadySaved: viewModel.sessionDistractions) { viewModel.saveDistraction($0) }
        }
        .alert("Stop session", isPresented: $isConfirmingDone) {
            Button("Keep going", role: .cancel) { }
            Button("Stop") { viewModel.finish() }
        } message: {
            Text("You'll see how long you focused. Your task stays on your list.")
        }
    }

    // MARK: Parts

    /// The whole seconds left in a focus round that ends by itself (into a break, or the
    /// completion screen after the last round). nil otherwise: breaks don't tick, and
    /// Flexible focus counts up with no end.
    private var countdownSecond: Int? {
        guard !viewModel.isOnBreak, viewModel.isActive, !viewModel.isCountingUp else { return nil }
        return Int(viewModel.displayTime.rounded(.up))
    }

    /// Shown during focus and breaks. The completion screen has its own "Done".
    private var closeButtonRow: some View {
        HStack {
            if viewModel.isActive {
                Button { viewModel.requestEnd() } label: {
                    Image(systemName: "xmark")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Color.appInk)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Stop session")
            }
            Spacer()
        }
        .frame(height: 44)
        .padding(.leading, -12)   // line the icon up with the text below
    }

    /// Tap to dismiss. Sits next to the ✕, over the top of the screen.
    private var nudgeMessage: some View {
        Button { viewModel.dismissNudge() } label: {
            Label(viewModel.nudgeText, systemImage: "bell")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Color.appInk)
                .multilineTextAlignment(.leading)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(Color(.systemBackground), in: Capsule())
                .overlay(Capsule().strokeBorder(Color.appGray.opacity(0.2), lineWidth: 1))
        }
        .buttonStyle(.plain)
        .padding(.horizontal, 44)   // stays clear of the ✕
        .transition(.opacity)
        .accessibilityHint("Dismisses this message")
    }

    @ViewBuilder
    private var content: some View {
        switch viewModel.phase {
        case .focus:
            FocusSessionView(
                taskTitle: viewModel.taskTitle,
                subtitle: viewModel.focusSubtitle,
                time: viewModel.displayTime,
                countsUp: viewModel.isCountingUp,
                progress: viewModel.progress,
                currentRound: viewModel.currentRound,
                totalRounds: viewModel.totalRounds,
                earnedBreak: viewModel.earnedBreak,
                canTakeBreak: viewModel.canTakeBreak,
                onTakeBreak: viewModel.isOpenEnded ? { viewModel.takeBreak() } : nil,
                onDone: viewModel.isOpenEnded ? { isConfirmingDone = true } : nil,
                onGotDistracted: { isWritingDistraction = true }
            )
            .transition(.opacity)
        case .onBreak:
            BreakView(
                remaining: viewModel.displayTime,
                progress: viewModel.progress,
                isOver: viewModel.isBreakOver,
                earnedBreak: viewModel.earnedBreak,
                activity: BreakActivity.all[breakActivity],
                onBackToFocus: { viewModel.backToFocus() },
                onShowAnotherActivity: {
                    withAnimation { breakActivity = BreakActivity.randomIndex(otherThan: breakActivity) }
                }
            )
            .transition(.opacity)
        case .finished:
            SessionCompleteView(
                taskTitle: viewModel.taskTitle,
                rounds: viewModel.completedRounds,
                focusDuration: viewModel.focusedTime,
                distractions: viewModel.sessionDistractions,
                onDone: {
                    dismiss()
                    backToHome()
                }
            )
            .transition(.opacity)
        }
    }
}

// MARK: - Previews
// Each preview starts at a different moment of the session and keeps running live.

#Preview("Focus – round 2, 18:20 left") {
    PomodoroSessionView(viewModel: .preview(phase: .focus(round: 2), secondsIn: 400))
        .modelContainer(previewContainer)
}

#Preview("Focus – 5 s before the break") {
    PomodoroSessionView(viewModel: .preview(phase: .focus(round: 1), secondsIn: 25 * 60 - 5))
        .modelContainer(previewContainer)
}

#Preview("Break running") {
    PomodoroSessionView(viewModel: .preview(phase: .onBreak(afterRound: 1), secondsIn: 108))
        .modelContainer(previewContainer)
}

#Preview("Break over – waiting") {
    PomodoroSessionView(viewModel: .preview(phase: .onBreak(afterRound: 2), secondsIn: 10 * 60))
        .modelContainer(previewContainer)
}

#Preview("Last round – 5 s left") {
    PomodoroSessionView(viewModel: .preview(phase: .focus(round: 4), secondsIn: 25 * 60 - 5))
        .modelContainer(previewContainer)
}

// Flexible

#Preview("Flexible – 23:14 focused") {
    PomodoroSessionView(viewModel: .flexiblePreview(focusedFor: 23 * 60 + 14, task: .sampleFlexible))
        .modelContainer(previewContainer)
}

#Preview("Flexible – 5 s before the first break minute") {
    PomodoroSessionView(viewModel: .flexiblePreview(focusedFor: 5 * 60 - 5, task: .sampleFlexible))
        .modelContainer(previewContainer)
}

#Preview("Flexible – 5 s before the nudge") {
    PomodoroSessionView(viewModel: .flexiblePreview(focusedFor: 50 * 60 - 5, task: .sampleFlexible))
        .modelContainer(previewContainer)
}

#Preview("Flexible – on a 5 min break") {
    PomodoroSessionView(viewModel: .flexiblePreview(focusedFor: 25 * 60, breakFor: 60, task: .sampleFlexible))
        .modelContainer(previewContainer)
}

#Preview("Flexible – back early, 2 min carried over") {
    // Focused 25 min (5 min break), took 3 min of it, refocused 1 min ago.
    PomodoroSessionView(viewModel: .flexiblePreview(focusedFor: 25 * 60, breakFor: 3 * 60,
                                                    refocusedFor: 60, task: .sampleFlexible))
        .modelContainer(previewContainer)
}
