//
//  PomodoroSessionViewModel.swift
//  Pomodoro feature
//
//  Runs one Pomodoro session on screen, Classic or Flexible: focus rounds, breaks, the end.
//  The rules live in ClassicPomodoroSession / FlexiblePomodoroSession; this class only
//  1) refreshes the time so the screen redraws, and
//  2) turns user taps into session actions.
//
//  Background accuracy: nothing here counts ticks. Each refresh asks the session
//  "what is the state at Date.now?", so time spent in the background is always
//  counted, and refresh() runs again as soon as the app comes back.
//

import Foundation
import Observation
import SwiftData

@MainActor
@Observable
final class PomodoroSessionViewModel: Identifiable {
    let id = UUID()
    let taskTitle: String
    /// The task being worked on. Distractions are saved on it. nil in previews.
    private let task: TaskItem?

    /// The rules for this style. `any` because it can be Classic or Flexible.
    private(set) var session: any PomodoroSession
    /// The moment the screen shows. Changing it is what makes every time-based value redraw.
    private(set) var now: Date
    /// Shows the ✕ button's "End this session?" alert.
    var isConfirmingEnd = false

    /// Flexible only: when to nudge the user to take a break (nil = off).
    let nudgeAfter: TimeInterval?
    private(set) var isShowingNudge = false
    /// Goes up by one each time the nudge haptic should play (sensoryFeedback plays on change).
    private(set) var nudgeHapticCount = 0
    /// The focus round already nudged, so each round is nudged only once.
    @ObservationIgnored private var nudgedRound: Int?

    /// Distractions written during this session, oldest first, for the completion screen.
    /// Each one is also saved on the task as a DistractionNote.
    private(set) var sessionDistractions: [String] = []

    /// Starts a new Classic session for the task, from round 1.
    convenience init(task: TaskItem) {
        self.init(
            taskTitle: task.title,
            task: task,
            session: ClassicPomodoroSession(
                focusMinutes: task.focusMinutes,
                breakMinutes: task.breakMinutes,
                rounds: task.rounds,
                phaseStartedAt: Date()
            )
        )
    }

    /// Starts a new Flexible session for the task. Its settings are not saved on the task.
    convenience init(flexibleTask task: TaskItem, nudgeMinutes: Int?) {
        self.init(
            taskTitle: task.title,
            task: task,
            session: FlexiblePomodoroSession(nudgeMinutes: nudgeMinutes, startedAt: Date()),
            nudgeAfter: nudgeMinutes.map { TimeInterval($0 * 60) }
        )
    }
    
    /// Continues a task left earlier (▶ on My Tasks). `fromStartOfRound` restarts the
    /// interrupted round; otherwise it continues to the second.
    convenience init(resuming task: TaskItem, fromStartOfRound: Bool) {
        let saved = task.savedProgress ?? PomodoroProgress(completedRounds: 0, secondsIntoRound: 0)
        let now = Date()
        if task.pomodoroStyle == .flexible {
            self.init(
                taskTitle: task.title,
                task: task,
                session: FlexiblePomodoroSession(resuming: saved, fromStartOfRound: fromStartOfRound, at: now),
                nudgeAfter: saved.nudgeMinutes.map { TimeInterval($0 * 60) }
            )
        } else {
            self.init(
                taskTitle: task.title,
                task: task,
                session: ClassicPomodoroSession(resuming: saved, focusMinutes: task.focusMinutes,
                                                breakMinutes: task.breakMinutes, rounds: task.rounds,
                                                fromStartOfRound: fromStartOfRound, at: now)
            )
        }
    }

    /// Wraps an existing session. The app uses the two inits above; previews call this
    /// directly with no task, so nothing they do is saved.
    init(taskTitle: String, task: TaskItem? = nil, session: any PomodoroSession, nudgeAfter: TimeInterval? = nil) {
        self.taskTitle = taskTitle
        self.task = task
        self.session = session
        self.nudgeAfter = nudgeAfter
        self.now = Date()
        self.session.update(at: now)
    }

    // MARK: What the screens show
    // All read at `now`, so they update together on every refresh.

    var phase: PomodoroPhase { session.phase }
    var displayTime: TimeInterval { session.displayTime(at: now) }
    var isCountingUp: Bool { session.countsUp }
    var progress: Double { session.progress(at: now) }
    var isBreakOver: Bool { session.isBreakOver(at: now) }
    var earnedBreak: TimeInterval? { session.earnedBreak(at: now) }
    var canTakeBreak: Bool { session.canTakeBreak(at: now) }
    var totalRounds: Int? { session.plannedRounds }
    var completedRounds: Int { session.completedRounds }
    var focusedTime: TimeInterval { session.focusedTime(at: now) }

    /// Flexible has no planned rounds: it runs until the user ends it.
    var isOpenEnded: Bool { totalRounds == nil }

    /// Focus or break in progress. Leaving needs a confirmation.
    var isActive: Bool { phase != .finished }

    var isOnBreak: Bool {
        if case .onBreak = phase { true } else { false }
    }

    /// "Focus · round 2 of 4". Empty for Flexible, whose design has no round line.
    var focusSubtitle: String {
        guard case .focus(let round) = phase, let totalRounds else { return "" }
        return String(localized: "Focus · round \(round) of \(totalRounds)")
    }

    /// The round shown by the round indicator (the finished one during a break).
    var currentRound: Int {
        switch phase {
        case .focus(let round): round
        case .onBreak(let round): round
        case .finished: completedRounds
        }
    }

    /// "50 min of focus. A break might help."
    var nudgeText: String {
        "\(TimeFormatting.shortDuration(nudgeAfter ?? 0)) of focus. A break might help."
    }

    // MARK: Time

    /// Moves `now` to the current time and lets the session catch up
    /// (Classic may move from focus to break here).
    func refresh() {
        now = Date()
        session.update(at: now)
        checkNudge()
        markDoneIfFinished()
    }
    /// Keeps the screen up to date while it is visible. Start it with `.task { }`;
    /// SwiftUI cancels it when the screen goes away.
    func runClock() async {
        while !Task.isCancelled && phase != .finished {
            refresh()
            try? await Task.sleep(for: .seconds(delayUntilNextSecond()))
        }
    }

    /// Wakes up just after the displayed second changes, so the timer never
    /// skips or repeats a number, whether it counts down or up.
    private func delayUntilNextSecond() -> TimeInterval {
        let fraction = displayTime - displayTime.rounded(.down)
        let untilChange = isCountingUp ? 1 - fraction : fraction
        return untilChange > 0.01 ? untilChange + 0.01 : 1
    }

    /// Flexible: shows the nudge once per focus round. The haptic plays only right
    /// on time, never later (for example when the user comes back to the app).
    private func checkNudge() {
        guard let nudgeAfter, case .focus(let round) = phase, nudgedRound != round,
              displayTime >= nudgeAfter else { return }
        nudgedRound = round
        isShowingNudge = true
        if displayTime - nudgeAfter < 2 { nudgeHapticCount += 1 }
    }

    // MARK: Actions
    
    /// Remembers where the session is, so ▶ on My Tasks can continue it. Called when the
    /// user leaves with ✕, and when the app goes to the background (in case iOS closes it).
    func saveProgressForLater() {
        guard let task, phase != .finished else { return }
        var progress = session.savedProgress(at: Date())
        progress?.nudgeMinutes = nudgeAfter.map { Int($0 / 60) }
        task.savedProgress = progress
        try? task.modelContext?.save()
    }

    /// When the session ends (Classic's last round, Flexible's "Done"), the task is done
    /// and there's nothing left to continue. Runs once.
    private func markDoneIfFinished() {
        guard phase == .finished, let task, !task.isDone else { return }
        task.isDone = true
        task.savedProgress = nil
        try? task.modelContext?.save()
    }

    /// Flexible: "Take my break".
    func takeBreak() {
        session.takeBreak(at: Date())
        isShowingNudge = false
        refresh()
    }

    /// "Back to focus". Skips the rest of the break if it is still running.
    func backToFocus() {
        session.startNextRound(at: Date())
        refresh()
    }

    /// The ✕ button: asks first. The screen closes only after the user confirms.
    func requestEnd() {
        isConfirmingEnd = true
    }

    /// Flexible's "Done", after the user confirms: shows the completion screen.
    func finish() {
        session.finish(at: Date())
        isShowingNudge = false
        refresh()
    }

    func dismissNudge() {
        isShowingNudge = false
    }

    /// "I got distracted": saves the note on the task right away, so it is kept even if
    /// the session is closed with ✕, and remembers it for this session's completion screen.
    func saveDistraction(_ text: String) {
        let note = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !note.isEmpty else { return }
        if let task {
            task.distractions.append(DistractionNote(text: note))
            try? task.modelContext?.save()
        }
        sessionDistractions.append(note)
    }
}

// MARK: - Previews
// Used only by #Preview blocks, to start a screen at any moment of a session.
// Keep them as long as the previews are kept.

extension PomodoroSessionViewModel {
    /// A Classic session in any phase, `secondsIn` seconds after that phase began.
    static func preview(
        phase: PomodoroPhase,
        secondsIn: TimeInterval,
        task: TaskItem? = nil
    ) -> PomodoroSessionViewModel {
        // Resolved here, not as a default argument: default arguments are evaluated
        // outside the main actor, and `samplePomodoro` is main-actor isolated.
        let task = task ?? .samplePomodoro
        return PomodoroSessionViewModel(
            taskTitle: task.title,
            session: ClassicPomodoroSession(
                focusMinutes: task.focusMinutes,
                breakMinutes: task.breakMinutes,
                rounds: task.rounds,
                phase: phase,
                phaseStartedAt: Date().addingTimeInterval(-secondsIn)
            )
        )
    }

    /// A Flexible session that focused for `focusedFor` seconds. With `breakFor`, the user
    /// then took their break that many seconds ago; with `refocusedFor` as well, they went
    /// back to focus early, that many seconds ago (so some break carried over).
    static func flexiblePreview(
        focusedFor: TimeInterval,
        breakFor: TimeInterval? = nil,
        refocusedFor: TimeInterval? = nil,
        nudgeMinutes: Int? = 50,
        task: TaskItem? = nil
    ) -> PomodoroSessionViewModel {
        let task = task ?? .samplePomodoro
        var time = Date().addingTimeInterval(-(focusedFor + (breakFor ?? 0) + (refocusedFor ?? 0)))
        var session = FlexiblePomodoroSession(nudgeMinutes: nudgeMinutes, startedAt: time)
        if let breakFor {
            time += focusedFor
            session.takeBreak(at: time)
            if refocusedFor != nil {
                time += breakFor
                session.startNextRound(at: time)
            }
        }
        return PomodoroSessionViewModel(
            taskTitle: task.title,
            session: session,
            nudgeAfter: nudgeMinutes.map { TimeInterval($0 * 60) }
        )
    }
}
