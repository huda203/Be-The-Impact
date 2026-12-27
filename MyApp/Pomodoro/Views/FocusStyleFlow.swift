//
//  FocusStyleFlow.swift
//  Pomodoro feature
//
//  Connects Reema's "How do you want to focus?" screen (FocusStyleView) to the
//  Pomodoro setup screens. Her screen reports the task name and style through `onNext`;
//  this view turns that into a TaskItem and opens PomodoroSetupView (Classic) or
//  FlexibleSetupView (Flexible). The task is saved only when "Start focusing" is tapped,
//  so backing out doesn't leave unstarted tasks on My Tasks.
//
//  Must be inside a NavigationStack, and the app needs a SwiftData model container.
//

import SwiftUI
import SwiftData

struct FocusStyleFlow: View {
    /// The name typed on the New task screen.
    var taskName = ""

    /// Passed on to the setup screens, so ✕ in the session can go back to New task.
    @Environment(\.backToHome) private var backToHome
    /// Set when the user taps Next; opens the matching setup screen.
    @State private var newTask: TaskItem?

    var body: some View {
        FocusStyleView(initialTaskName: taskName) { name, style in
            // Her screen has its own FocusStyle (.pomodoro / .flexible);
            // the shared model uses PomodoroStyle (.classic / .flexible).
            newTask = TaskItem(
                title: name.trimmingCharacters(in: .whitespacesAndNewlines),
                technique: .pomodoro,
                pomodoroStyle: style == .flexible ? .flexible : .classic
            )
        }
        // Uses the system back button (Apple's HIG): same glass button on every screen,
        // and swipe-from-the-edge to go back keeps working.
        .navigationDestination(item: $newTask) { task in
            Group {
                if task.pomodoroStyle == .flexible {
                    FlexibleSetupView(task: task)
                } else {
                    PomodoroSetupView(task: task)
                }
            }
            .environment(\.backToHome, backToHome)
        }
    }
}

#Preview {
    NavigationStack {
        FocusStyleFlow()
    }
    .modelContainer(previewContainer)
}
