//
//  PomodoroSessionView.swift
//  Pomodoro feature
//
//  The full-screen session, for both Classic and Flexible. Shows the focus, break
//  or completion screen for the current phase, and owns everything they share:
//  the ✕ button, the "End this session?" alert, the clock, the haptics,
//  the shared hourglass and Flexible's nudge.
//

import SwiftUI
import SwiftData

struct PomodoroSessionView: View {
    @Bindable var viewModel: PomodoroSessionViewModel

    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        VStack(spacing: 0) {
            closeButtonRow
            content
        }
        // One hourglass for the whole session, drawn over the focus/break screen's
        // hourglass spot, so it flips between focus and break instead of being replaced.
        .sharedHourglass(
            progress: viewModel.progress,
            isBreak: viewModel.isOnBreak,
            isRunning: !viewModel.isBreakOver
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
        // Catches up at once after the app was in the background.
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active { viewModel.refresh() }
        }
        // A gentle tap when a round or the whole session ends, not on the user's own taps.
        // (Flexible's phases only change when the user taps, so it skips this.)
        .sensoryFeedback(trigger: viewModel.phase) { _, newPhase in
            guard !viewModel.isOpenEnded else { return nil }
            switch newPhase {
            case .onBreak, .finished: return .success
            case .focus: return nil
            }
        }
        // Flexible's nudge: a light tap, only when it happens on time.
        .sensoryFeedback(.impact(weight: .light), trigger: viewModel.nudgeHapticCount)
        .onChange(of: viewModel.isShowingNudge) { _, isShowing in
            if isShowing { AccessibilityNotification.Announcement(viewModel.nudgeText).post() }
        }
        .alert("End this session?", isPresented: $viewModel.isConfirmingEnd) {
            Button("Keep going", role: .cancel) { }
            Button("End session", role: .destructive) {
                // Flexible has no last round, so ending it shows the completion screen.
                if viewModel.isOpenEnded { viewModel.finish() } else { dismiss() }
            }
        } message: {
            if viewModel.isOpenEnded {
                Text("You'll see how long you focused. Your task stays on your list.")
            } else {
                Text("You'll stop this Pomodoro. Your task stays on your list.")
            }
        }
    }

    // MARK: Parts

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
                .accessibilityLabel("End session")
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
                onTakeBreak: viewModel.isOpenEnded ? { viewModel.takeBreak() } : nil
            )
        case .onBreak:
            BreakView(
                remaining: viewModel.displayTime,
                progress: viewModel.progress,
                isOver: viewModel.isBreakOver,
                earnedBreak: viewModel.earnedBreak,
                onBackToFocus: { viewModel.backToFocus() }
            )
        case .finished:
            SessionCompletePlaceholderView(
                taskTitle: viewModel.taskTitle,
                rounds: viewModel.completedRounds,
                focusDuration: viewModel.focusedTime,
                onDone: { dismiss() }
            )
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
