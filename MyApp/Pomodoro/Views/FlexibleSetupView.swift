//
//  FlexibleSetupView.swift
//  Pomodoro feature
//
//  "Flexible Pomodoro: Focus as long as it flows." The Flexible start screen.
//  The style picker opens it (instead of PomodoroSetupView) when the task's
//  pomodoroStyle is .flexible. Like the Classic setup, the session opens full screen.
//  Only the title is saved on the task. The nudge choice is kept in @State on purpose,
//  so Flexible never adds fields to TaskItem or overwrites Classic's saved settings.
//

import SwiftUI
import SwiftData

struct FlexibleSetupView: View {
    @Bindable var task: TaskItem

    /// Minutes before the gentle nudge. nil = Off.
    @State private var nudgeMinutes: Int? = 50
    @State private var activeSession: PomodoroSessionViewModel?

    private static let nudgeOptions = [25, 50, 75, 90]
    /// The "How it works" card: (bold line, gray line).
    private static let steps = [
        ("Start the timer.", "It counts up from 0:00."),
        ("Stop when your focus fades.", "No fixed end time."),
        ("Take the break you earned.", "1 min for every 5 min of focus.")
    ]

    /// Vertical gaps between the parts of the screen, measured from the Sketch.
    private enum Gap {
        static let subtitleToTask: CGFloat = 40
        static let taskToHowItWorks: CGFloat = 52
        static let labelToCard: CGFloat = 12
        static let cardToNudge: CGFloat = 24
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header
                taskTitle
                    .padding(.top, Gap.subtitleToTask)
                Text("HOW IT WORKS")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Color.appGray)
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, Gap.taskToHowItWorks)
                howItWorks
                    .padding(.top, Gap.labelToCard)
                nudgeRow
                    .padding(.top, Gap.cardToNudge)
            }
            .padding(.horizontal)
            .padding(.top, 20)
            .padding(.bottom)
        }
        // Same placement as the Classic setup, so the button lines up with the session screens.
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(title: "Start focusing") {
                activeSession = PomodoroSessionViewModel(flexibleTask: task, nudgeMinutes: nudgeMinutes)
            }
            .disabled(!canStart)
            .opacity(canStart ? 1 : 0.4)
            .padding(.horizontal)
            .padding(.top, 8)
            .padding(.bottom, 60)
            .background(Color.appBackground)
        }
        .background(Color.appBackground)
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(item: $activeSession) { session in
            PomodoroSessionView(viewModel: session)
        }
    }

    // MARK: Parts

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Flexible Pomodoro")
                .font(.title2.bold())
                .foregroundStyle(Color.appInk)
                .accessibilityAddTraits(.isHeader)
            Text("Focus as long as it flows.")
                .font(.subheadline)
                .foregroundStyle(Color.appGray)
        }
    }

    /// The task's title, editable. "Math revision" is only the placeholder.
    private var taskTitle: some View {
        PomodoroRowCard {
            TextField("Math revision", text: $task.title)
                .font(.body)
                .submitLabel(.done)
                .padding(.vertical, 3)   // about 54 pt tall, like the Sketch field
                .accessibilityLabel("Task")
        }
    }

    /// "Start focusing" needs a title.
    private var canStart: Bool { !task.title.trimmingCharacters(in: .whitespaces).isEmpty }

    private var howItWorks: some View {
        PomodoroRowCard {
            VStack(alignment: .leading, spacing: 12) {
                ForEach(Self.steps.indices, id: \.self) { index in
                    if index > 0 { Divider().padding(.leading, 44) }
                    HStack(spacing: 12) {
                        Text("\(index + 1)")
                            .font(.subheadline.bold())
                            .foregroundStyle(Color.appBackground)
                            .frame(width: 32, height: 32)
                            .background(Color.appInk, in: Circle())
                        VStack(alignment: .leading, spacing: 2) {
                            Text(Self.steps[index].0)
                                .font(.subheadline.bold())
                            Text(Self.steps[index].1)
                                .font(.footnote)
                                .foregroundStyle(Color.appGray)
                        }
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }

    private var nudgeRow: some View {
        Menu {
            Picker("Nudge me after", selection: $nudgeMinutes) {
                ForEach(Self.nudgeOptions, id: \.self) { minutes in
                    Text("\(minutes) min").tag(Int?.some(minutes))
                }
                Text("Off").tag(Int?.none)
            }
        } label: {
            PomodoroRowCard {
                HStack(spacing: 12) {
                    Image(systemName: "bell")
                        .accessibilityHidden(true)
                    Text("Nudge me after")
                        .font(.headline)
                    Spacer(minLength: 8)
                    Text(nudgeText)
                        .font(.headline)
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Color.appGray)
                        .accessibilityHidden(true)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Nudge me after")
        .accessibilityValue(nudgeText)
    }

    private var nudgeText: String {
        nudgeMinutes.map { "\($0) min" } ?? "Off"
    }
}

#Preview("Flexible setup") {
    // Empty title, so the box shows its gray "Math revision" placeholder.
    NavigationStack {
        FlexibleSetupView(task: TaskItem(title: "", technique: .pomodoro, pomodoroStyle: .flexible))
    }
    .modelContainer(previewContainer)
}

#Preview("Flexible setup – large text") {
    NavigationStack {
        FlexibleSetupView(task: TaskItem(title: "", technique: .pomodoro, pomodoroStyle: .flexible))
    }
    .modelContainer(previewContainer)
    .environment(\.dynamicTypeSize, .accessibility2)
}
