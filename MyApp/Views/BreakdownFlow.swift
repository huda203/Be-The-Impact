//
//  BreakdownFlow.swift
//  Break-down feature
//
//  Connects the New task screen to Huda's break-down screens, without changing her files.
//  New task gives only the task's name, but DailyTaskView needs a task that already has
//  its steps. So this view asks TaskBreakdownAI for the steps (showing "Breaking it down…"),
//  saves the task with them, then shows DailyTaskView.
//
//  TaskBreakdownAI runs on the iPhone with Apple Intelligence (Foundation Models).
//  If it isn't available or fails, the user sees why, with "Try again" or "Back".
//
//  Must be inside a NavigationStack, and the app needs a SwiftData model container.
//

import SwiftUI
import SwiftData

struct BreakdownFlow: View {
    /// The name typed on the New task screen.
    let taskName: String

    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    /// Set once the steps are ready; shows DailyTaskView.
    @State private var viewModel: TaskBreakdownViewModel?
    /// Why the steps couldn't be made. nil while loading or once they're ready.
    @State private var failure: Failure?
    /// Goes up on "Try again", which runs the AI again.
    @State private var attempt = 0

    private let ai = TaskBreakdownAI()

    var body: some View {
        Group {
            if let viewModel {
                DailyTaskView(viewModel: viewModel)
            } else if let failure {
                failureView(failure)
            } else {
                loadingView
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.appBackground)
        .navigationBarTitleDisplayMode(.inline)
        .task(id: attempt) { await makeSteps() }
    }

    // MARK: Making the steps

    private enum Failure {
        /// Apple Intelligence is off, still downloading, or this iPhone doesn't support it.
        case unavailable
        /// The AI ran but gave no steps or threw an error. Worth trying again.
        case failed
    }

    private func makeSteps() async {
        // Runs again when the screen reappears; the steps are only made once.
        guard viewModel == nil else { return }
        failure = nil

        guard ai.isAvailable else {
            failure = .unavailable
            return
        }

        do {
            let titles = try await ai.breakDown(taskName)
            guard !titles.isEmpty else {
                failure = .failed
                return
            }
            let task = TaskItem(
                title: taskName,
                technique: .breakdown,
                steps: titles.enumerated().map { TaskStep(title: $1, order: $0) }
            )
            // Saved only once the steps exist, so My Tasks never shows a break-down with no steps.
            modelContext.insert(task)
            withAnimation { viewModel = TaskBreakdownViewModel(task: task) }
        } catch {
            failure = .failed
        }
    }

    // MARK: Parts

    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .controlSize(.large)
            Text("Breaking “\(taskName)” into small steps…")
                .font(.headline)
                .foregroundStyle(Color.appInk)
                .multilineTextAlignment(.center)
        }
        .padding()
        .accessibilityElement(children: .combine)
    }

    private func failureView(_ failure: Failure) -> some View {
        VStack(spacing: 16) {
            Image(systemName: failure == .unavailable ? "apple.intelligence" : "exclamationmark.triangle")
                .font(.largeTitle)
                .foregroundStyle(Color.appInk)
                .accessibilityHidden(true)

            Text(failure == .unavailable
                 ? "Breaking tasks into steps needs Apple Intelligence. Turn it on in Settings, or try on an iPhone that supports it."
                 : "Couldn't break this task into steps. Try again, or give it a clearer name.")
                .font(.body)
                .foregroundStyle(Color.appInk)
                .multilineTextAlignment(.center)

            if failure == .failed {
                PrimaryButton(title: "Try again") { attempt += 1 }
            }
            SecondaryButton(title: "Back") { dismiss() }
        }
        .padding()
    }
}

#Preview {
    NavigationStack {
        BreakdownFlow(taskName: "Clean my room")
    }
    .modelContainer(previewContainer)
}
