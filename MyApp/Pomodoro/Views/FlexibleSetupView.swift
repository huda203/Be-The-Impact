//
//  FlexibleSetupView.swift
//  Pomodoro feature
//
//  "Flexible Pomodoro: Focus as long as it flows." The Flexible start screen.
//  The style picker opens it (instead of PomodoroSetupView) when the task's
//  pomodoroStyle is .flexible. Like the Classic setup, the session opens full screen.
//  The task is saved when "Start focusing" is tapped. The nudge choice is kept in @State,
//  so it never overwrites Classic's saved settings (a session left early saves it with
//  its progress, so ▶ on My Tasks continues with the same nudge).
//

import SwiftUI
import SwiftData

struct FlexibleSetupView: View {
    /// Read-only here: the name is typed on New task.
    let task: TaskItem

    /// Minutes before the gentle nudge. nil = Off.
    @State private var nudgeMinutes: Int? = 50
    @State private var activeSession: PomodoroSessionViewModel?
    /// The task is saved when the session starts or is saved for later.
    @Environment(\.modelContext) private var modelContext
    /// Passed into the session, so ✕ and Done can go back to New task.
    @Environment(\.backToHome) private var backToHome

    private static let nudgeOptions = [25, 50, 75, 90]
    /// The "How it works" card: (bold line, gray line).
    private static let steps = [
        ("Start the timer.", "It counts up from 0:00."),
        ("Stop when your focus fades.", "No fixed end time."),
        ("Take the break you earned.", "1 min for every 5 min of focus.")
    ]

    /// Vertical gaps between the parts of the screen.
    private enum Gap {
        static let top: CGFloat = 8
        static let titleToHowItWorks: CGFloat = 40
        static let labelToCard: CGFloat = 12
        static let cardToNudge: CGFloat = 24
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header
                Text("HOW IT WORKS")
                    .font(.caption.weight(.semibold))
                    .tracking(1.5)
                    .foregroundStyle(.secondary)   // passes the contrast check
                    .accessibilityAddTraits(.isHeader)
                    .padding(.top, Gap.titleToHowItWorks)
                howItWorks
                    .padding(.top, Gap.labelToCard)
                nudgeRow
                    .padding(.top, Gap.cardToNudge)
            }
            .padding(.horizontal)
            .padding(.top, Gap.top)
            .padding(.bottom)
        }
        // Inside a tab, 12 above the tab bar. That lines it up with the session's buttons, which sit
        // 60 above the screen bottom because the session covers the tab bar.
        // "Save for later" under the main button, as on the Classic setup.
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 4) {
                PrimaryButton(title: String(localized: "Start focusing")) {                    modelContext.insert(task)   // saved only once the session starts
                    activeSession = PomodoroSessionViewModel(flexibleTask: task, nudgeMinutes: nudgeMinutes)
                }
                .opacity(canStart ? 1 : 0.4)
                SaveForLaterButton { saveForLater() }
            }
            .disabled(!canStart)
            .padding(.horizontal)
            .padding(.top, 8)
            .padding(.bottom, 4)
            .background(Color.appBackground)
        }
        .background(Color.appBackground)
        .navigationBarTitleDisplayMode(.inline)
        .fullScreenCover(item: $activeSession) { session in
            PomodoroSessionView(viewModel: session)
                .environment(\.backToHome, backToHome)
        }
    }

    // MARK: Parts

    /// The task's name is the title, the style is the subtitle.
    private var header: some View {
        SetupHeader(taskTitle: task.title, subtitle: String(localized: "Flexible Pomodoro"))
    }

    /// Saves the task with its nudge choice, without starting. ▶ on My Tasks then starts
    /// round 1 with the same nudge. Goes back to Home, where the task waits in My Tasks.
    private func saveForLater() {
        task.savedProgress = PomodoroProgress(completedRounds: 0, secondsIntoRound: 0, nudgeMinutes: nudgeMinutes)
        modelContext.insert(task)
        try? modelContext.save()
        backToHome()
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
                            Text(LocalizedStringKey(Self.steps[index].0))
                                .font(.subheadline.bold())
                            Text(LocalizedStringKey(Self.steps[index].1))
                                .font(.footnote)
                                .foregroundStyle(.secondary)   // passes the contrast check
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
                    Image(systemName: "chevron.forward")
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
        nudgeMinutes.map { String(localized: "\($0) min") } ?? String(localized: "Off")
    }
}

#Preview("Flexible setup") {
    NavigationStack {
        FlexibleSetupView(task: TaskItem(title: "Math revision", technique: .pomodoro, pomodoroStyle: .flexible))
    }
    .modelContainer(previewContainer)
}

#Preview("Flexible setup – large text") {
    NavigationStack {
        FlexibleSetupView(task: TaskItem(title: "Math revision", technique: .pomodoro, pomodoroStyle: .flexible))
    }
    .modelContainer(previewContainer)
    .environment(\.dynamicTypeSize, .accessibility2)
}
