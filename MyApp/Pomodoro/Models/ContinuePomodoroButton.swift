//
//  ContinuePomodoroButton.swift
//  Pomodoro feature
//
//  The ▶ / ✓ on a Pomodoro card in My Tasks. ▶ continues a session left earlier:
//  if a round was interrupted, the user chooses to continue it to the second or start
//  that round over. Opens the session full screen. ✓ when the task is done.
//

import SwiftUI
import SwiftData

struct ContinuePomodoroButton: View {
    let task: TaskItem
    @State private var isChoosing = false
    @State private var activeSession: PomodoroSessionViewModel?

    var body: some View {
        if task.isDone {
            icon("checkmark.circle.fill")
                .accessibilityLabel("Done")
        } else {
            Button {
                // Left during a break (or never started): nothing to choose, start the next round.
                if hasInterruptedRound { isChoosing = true } else { start(fromStartOfRound: true) }
            } label: {
                icon("play.circle.fill")
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Continue \(task.title)")
            .confirmationDialog("Continue this session?", isPresented: $isChoosing, titleVisibility: .visible) {
                Button(continueLabel) { start(fromStartOfRound: false) }
                Button(isFlexible ? "Start this round over" : "Start round \(round) over") {
                    start(fromStartOfRound: true)
                }
                Button("Cancel", role: .cancel) { }
            } message: {
                Text(message)
            }
            .fullScreenCover(item: $activeSession) { session in
                PomodoroSessionView(viewModel: session)
            }
        }
    }

    // MARK: Parts

    private var saved: PomodoroProgress? { task.savedProgress }
    private var isFlexible: Bool { task.pomodoroStyle == .flexible }
    private var round: Int { (saved?.completedRounds ?? 0) + 1 }
    private var hasInterruptedRound: Bool { (saved?.secondsIntoRound ?? 0) >= 1 }

    /// Classic: time left in the round. Flexible: time focused in it (it counts up).
    private var roundTime: String {
        let into = saved?.secondsIntoRound ?? 0
        return TimeFormatting.clock(isFlexible ? into : TimeInterval(task.focusMinutes * 60) - into)
    }

    private var continueLabel: String {
        isFlexible ? String(localized: "Continue from \(roundTime)") : String(localized: "Continue with \(roundTime) left")
    }

    private var message: String {
        isFlexible
        ? String(localized: "You stopped after \(roundTime) of focus in this round.")
        : String(localized: "You stopped round \(round) of \(task.rounds) with \(roundTime) left.")
    }

    private func icon(_ name: String) -> some View {
        Image(systemName: name)
            .font(.title)
            .foregroundStyle(Color.appInk)
            .frame(minWidth: 44, minHeight: 44)   // HIG tap size
    }

    private func start(fromStartOfRound: Bool) {
        activeSession = PomodoroSessionViewModel(resuming: task, fromStartOfRound: fromStartOfRound)
    }
}

// MARK: - Previews
// A fresh task each time, so the shared sample tasks aren't changed.

#Preview("Stopped in round 3, 12:30 left") {
    let task = TaskItem(title: "Math revision", technique: .pomodoro, pomodoroStyle: .classic)
    task.savedProgress = PomodoroProgress(completedRounds: 2, secondsIntoRound: 750)
    return ContinuePomodoroButton(task: task)
        .modelContainer(previewContainer)
}

#Preview("Done") {
    let task = TaskItem(title: "Math revision", technique: .pomodoro, pomodoroStyle: .classic)
    task.isDone = true
    return ContinuePomodoroButton(task: task)
        .modelContainer(previewContainer)
}
