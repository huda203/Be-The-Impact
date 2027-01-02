//
//  PomodoroSetupView.swift
//  Pomodoro feature
//
//  The Classic Pomodoro setup screen: the task's name as the title, "How long do you want
//  to focus?", a carousel of duration cards, a rounds stepper, "Start focusing" and
//  "Save for later". FlexibleSetupView is the Flexible version.
//  The session opens full screen, so the focus screen has ✕ instead of a back button.
//

import SwiftUI
import SwiftData

struct PomodoroSetupView: View {
    @State private var viewModel: PomodoroSetupViewModel
    @State private var activeSession: PomodoroSessionViewModel?
    /// The task is saved when the session starts or is saved for later.
    @Environment(\.modelContext) private var modelContext
    /// Passed into the session, so ✕ and Done can go back to New task.
    @Environment(\.backToHome) private var backToHome

    /// Duration card size from the Sketch (220 × 300). Grows with Dynamic Type.
    @ScaledMetric(relativeTo: .body) private var cardWidth: CGFloat = 220
    @ScaledMetric(relativeTo: .body) private var cardHeight: CGFloat = 300

    /// Vertical gaps. The middle spaces stretch to fill the page;
    /// `minimum` is the smallest they get before the screen scrolls instead.
    private enum Gap {
        static let top: CGFloat = 8
        static let cardsToDots: CGFloat = 12
        static let minimum: CGFloat = 24
    }

    init(task: TaskItem) {
        _viewModel = State(initialValue: PomodoroSetupViewModel(task: task))
    }

    var body: some View {
        // Spread out to fill the page; if it doesn't fit (small phone, very large text),
        // the same content scrolls with the minimum gaps instead of being squeezed.
        ViewThatFits(in: .vertical) {
            content(spreadOut: true)
            ScrollView { content(spreadOut: false) }
        }
        // Inside a tab, 12 above the tab bar. That lines it up with the session's buttons, which sit
        // 60 above the screen bottom because the session covers the tab bar.
        // "Save for later" is a plain text button under the main one (Apple's HIG: one prominent
        // action per view; the second choice gets a quieter style, like "Set Up Later").
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 4) {
                PrimaryButton(title: String(localized: "Start focusing")) {                    activeSession = viewModel.startSession(saveIn: modelContext)
                }
                .opacity(viewModel.canStart ? 1 : 0.4)
                SaveForLaterButton {
                    viewModel.saveForLater(in: modelContext)
                    backToHome()
                }
            }
            .disabled(!viewModel.canStart)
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

    /// Title and name at the top; the cards in the middle of the space below them, with equal
    /// space above and below; the Rounds row just above "Start focusing".
    private func content(spreadOut: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            header

            middleSpace(spreadOut)
            presetCarousel
            middleSpace(spreadOut)

            RoundsStepper(
                rounds: viewModel.rounds,
                totalText: viewModel.totalText,
                canDecrement: viewModel.canRemoveRound,
                canIncrement: viewModel.canAddRound,
                onDecrement: { viewModel.removeRound() },
                onIncrement: { viewModel.addRound() }
            )
        }
        .padding(.horizontal)
        .padding(.top, Gap.top)
        .padding(.bottom)
    }

    /// A stretching space when spread out, a fixed minimum gap when scrolling.
    @ViewBuilder
    private func middleSpace(_ spreadOut: Bool) -> some View {
        if spreadOut {
            Spacer(minLength: Gap.minimum)
        } else {
            Color.clear.frame(height: Gap.minimum)
        }
    }

    /// The task's name is the title (what they're starting), the question is the subtitle.
    private var header: some View {
        SetupHeader(taskTitle: viewModel.taskTitle, subtitle: String(localized: "How long do you want to focus?"))    }

    /// Swipe or tap a card to pick it; the centered card is the selected one.
    private var presetCarousel: some View {
        VStack(spacing: Gap.cardsToDots) {
            GeometryReader { geometry in
                // Never wider than the screen, even with very large text.
                let width = min(cardWidth, geometry.size.width - 64)
                ScrollViewReader { proxy in
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 16) {
                            ForEach(viewModel.presets) { preset in
                                Button {
                                    withAnimation { viewModel.selectedPresetID = preset.id }
                                } label: {
                                    DurationPresetCard(
                                        preset: preset,
                                        isSelected: preset.id == viewModel.selectedPresetID
                                    )
                                }
                                .buttonStyle(.plain)
                                .frame(width: width, height: cardHeight)
                            }
                        }
                        .scrollTargetLayout()
                    }
                    // Side margins center the selected card on any screen width
                    // and let the cards on both sides peek in, like the Sketch.
                    .contentMargins(.horizontal, (geometry.size.width - width) / 2, for: .scrollContent)
                    .scrollTargetBehavior(.viewAligned)
                    .scrollPosition(id: $viewModel.selectedPresetID, anchor: .center)
                    .onAppear {
                        // The scroll position isn't always applied on the first layout,
                        // so scroll to the selected card once the screen is on screen.
                        guard let selected = viewModel.selectedPresetID else { return }
                        Task { @MainActor in
                            proxy.scrollTo(selected, anchor: .center)
                        }
                    }
                }
            }
            .frame(height: cardHeight)
            .padding(.horizontal, -16)   // run edge to edge past the screen padding

            pageDots
        }
    }

    private var pageDots: some View {
        HStack(spacing: 6) {
            ForEach(viewModel.presets) { preset in
                Circle()
                    .fill(preset.id == viewModel.selectedPresetID
                          ? Color.appInk : Color.appGray.opacity(0.3))
                    .frame(width: 6, height: 6)
            }
        }
        .frame(maxWidth: .infinity)
        .accessibilityHidden(true)
    }
}

// MARK: - Shared with FlexibleSetupView

/// The top of both setup screens: the task's name, big, then a gray line under it.
struct SetupHeader: View {
    let taskTitle: String
    let subtitle: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(taskTitle)
                .font(.title.bold())
                .foregroundStyle(Color.appInk)
                .lineLimit(2)
                .accessibilityAddTraits(.isHeader)
            Text(subtitle)
                .font(.body)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// "Save for later": looks like text, but its tap area is the full width and 44 pt tall.
/// A success haptic confirms it, since the screen closes right after.
struct SaveForLaterButton: View {
    let action: () -> Void

    var body: some View {
        Button {
            UINotificationFeedbackGenerator().notificationOccurred(.success)
            action()
        } label: {
            Text("Save for later")
                .font(.body.weight(.semibold))
                .foregroundStyle(Color.appInk)
                .frame(maxWidth: .infinity, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint("Adds the task to My Tasks without starting")
    }
}

// MARK: - Pieces used only on this screen

/// One card in the carousel: hourglass, "25 min", "focus, then a 5 min break".
private struct DurationPresetCard: View {
    let preset: PomodoroPreset
    let isSelected: Bool

    var body: some View {
        PomodoroDarkCard(isHighlighted: isSelected) {
            VStack(spacing: 12) {
                // Light outline and a faint glass so the hourglass sits well on the dark card.
                HourglassView(progress: 0.35, outline: .appBackground, glass: .white.opacity(0.1))
                    .frame(height: 120)

                Text("\(preset.focusMinutes) min")
                    .font(.largeTitle.bold())
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)

                Text("focus, then a \(preset.breakMinutes) min break")
                    .font(.footnote)
                    .multilineTextAlignment(.center)
            }
            // Fill the card's fixed size (set by the carousel) and center the content.
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .scaleEffect(isSelected ? 1 : 0.88)
        .animation(.easeOut(duration: 0.2), value: isSelected)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(preset.focusMinutes) minutes of focus, then a \(preset.breakMinutes) minute break")
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }
}

/// "Rounds / about 1h 55 min in total   (−) 4 (+)".
/// VoiceOver users swipe up or down on it to change the number.
private struct RoundsStepper: View {
    let rounds: Int
    let totalText: String
    let canDecrement: Bool
    let canIncrement: Bool
    let onDecrement: () -> Void
    let onIncrement: () -> Void

    var body: some View {
        PomodoroRowCard {
            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Rounds")
                        .font(.headline)
                    Text(totalText)
                        .font(.footnote)
                        .foregroundStyle(.secondary)   // system gray that passes the contrast check
                }

                Spacer(minLength: 8)

                stepButton("minus", enabled: canDecrement, action: onDecrement)

                Text("\(rounds)")
                    .font(.title3.bold())
                    .monospacedDigit()
                    .frame(minWidth: 24)

                stepButton("plus", enabled: canIncrement, action: onIncrement)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Rounds")
        .accessibilityValue("\(rounds), \(totalText)")
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: if canIncrement { onIncrement() }
            case .decrement: if canDecrement { onDecrement() }
            @unknown default: break
            }
        }
    }

    /// The visible circle is 36 pt; the tap area stays 44 pt (Apple's minimum).
    private func stepButton(_ symbol: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.body.weight(.semibold))
                .frame(width: 36, height: 36)
                .background(Color.appBackground, in: Circle())
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .foregroundStyle(enabled ? Color.appInk : Color.appGray.opacity(0.4))
        .disabled(!enabled)
    }
}

#Preview("Setup") {
    NavigationStack {
        PomodoroSetupView(task: TaskItem(title: "Math revision", technique: .pomodoro, pomodoroStyle: .classic))
    }
    .modelContainer(previewContainer)
}

#Preview("Setup – large text") {
    NavigationStack {
        PomodoroSetupView(task: TaskItem(title: "Math revision", technique: .pomodoro, pomodoroStyle: .classic))
    }
    .modelContainer(previewContainer)
    .environment(\.dynamicTypeSize, .accessibility2)
}
