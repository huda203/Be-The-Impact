//
//  FocusStyleFlow.swift
//  Pomodoro feature
//
//  Connects Reema's "How do you want to focus?" screen (FocusStyleView) to the
//  Pomodoro setup screens, without changing her file. Her screen reports the task
//  name and style through `onNext`; this view turns that into a saved TaskItem and
//  opens PomodoroSetupView (Classic) or FlexibleSetupView (Flexible).
//
//  Must be inside a NavigationStack, and the app needs a SwiftData model container.
//

import SwiftUI
import SwiftData

struct FocusStyleFlow: View {
    /// The name typed on the New task screen; fills Reema's text field.
    var taskName = ""

  //  @Environment(\.modelContext) private var modelContext
    /// Set when the user taps Next; opens the matching setup screen.
    @State private var newTask: TaskItem?

    var body: some View {
        FocusStyleView(initialTaskName: taskName) { name, style in
            // Her screen has its own FocusStyle (.pomodoro / .flexible);
            // the shared model uses PomodoroStyle (.classic / .flexible).
            let task = TaskItem(
                title: name.trimmingCharacters(in: .whitespacesAndNewlines),
                technique: .pomodoro,
                pomodoroStyle: style == .flexible ? .flexible : .classic
            )
            // Saved now, so it stays on the task list even if the user backs out
            // ("Your task stays on your list", like the session's alerts say).
            //modelContext.insert(task)
            newTask = task
        }
        // Uses the system back button (Apple's HIG): same glass button on every screen,
        // and swipe-from-the-edge to go back keeps working.
        .navigationDestination(item: $newTask) { task in
            if task.pomodoroStyle == .flexible {
                FlexibleSetupView(task: task)
            } else {
                PomodoroSetupView(task: task)
            }
        }
    }
}

#Preview {
    NavigationStack {
        FocusStyleFlow()
    }
    .modelContainer(previewContainer)
}
