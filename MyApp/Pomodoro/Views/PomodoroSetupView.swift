//
//  PomodoroSetupView.swift
//  Pomodoro feature
//
//  "How long can you focus?" — the Classic Pomodoro settings screen.
//  Entry point of the feature: Reema's style picker will push this with the TaskItem.
//  The session opens full screen, so the focus screen has ✕ instead of a back button.
//

import SwiftUI
import SwiftData

struct PomodoroSetupView: View {
    @State private var viewModel: PomodoroSetupViewModel
    @State private var activeSession: PomodoroSessionViewModel?

    /// Duration card size from the Sketch (220 × 300). Grows with Dynamic Type.
    @ScaledMetric(relativeTo: .body) private var cardWidth: CGFloat = 220
    @ScaledMetric(relativeTo: .body) private var cardHeight: CGFloat = 300
    
    /// Vertical gaps between the parts of the screen, measured from the Sketch.
    private enum Gap {
        static let subtitleToTask: CGFloat = 44
        static let taskToCards: CGFloat = 60
        static let cardsToDots: CGFloat = 12
        static let dotsToRounds: CGFloat = 22
    }

    init(task: TaskItem) {
        _viewModel = State(initialValue: PomodoroSetupViewModel(task: task))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header
                taskTitle
                    .padding(.top, Gap.subtitleToTask)
                presetCarousel
                    .padding(.top, Gap.taskToCards)
                RoundsStepper(
                    rounds: viewModel.rounds,
                    totalText: viewModel.totalText,
                    canDecrement: viewModel.canRemoveRound,
                    canIncrement: viewModel.canAddRound,
                    onDecrement: { viewModel.removeRound() },
                    onIncrement: { viewModel.addRound() }
                )
                .padding(.top, Gap.dotsToRounds)
            }
            .padding(.horizontal)
            .padding(.top, 20)
            .padding(.bottom )
        }
        // Pinned to the bottom with the same padding as the session screens,
        // so "Start focusing" and "I got distracted" sit on the same line
        // and the button doesn't jump when the session opens.
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(title: "Start focusing") {
                activeSession = viewModel.startSession()
            }
            .disabled(!viewModel.canStart)
            .opacity(viewModel.canStart ? 1 : 0.4)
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
            Text("How long can you focus?")
                .font(.title2.bold())
                .foregroundStyle(Color.appInk)
                .accessibilityAddTraits(.isHeader)
            Text("Choose the time that fits your energy today.")
                .font(.subheadline)
                .foregroundStyle(Color.appGray)
        }
    }

    /// The task's title, editable. "Math revision" is only the placeholder.
    private var taskTitle: some View {
        PomodoroRowCard {
            TextField("Math revision", text: $viewModel.taskTitle)
                .font(.body)
                .submitLabel(.done)
                .padding(.vertical, 3)   // about 54 pt tall, like the Sketch field
                .accessibilityLabel("Task")
        }
    }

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

#Preview("Setup") {
    // Empty title, so the box shows its gray "Math revision" placeholder.
    NavigationStack {
        PomodoroSetupView(task: TaskItem(title: "", technique: .pomodoro, pomodoroStyle: .classic))
    }
    .modelContainer(previewContainer)
}

#Preview("Setup – large text") {
    NavigationStack {
        PomodoroSetupView(task: TaskItem(title: "", technique: .pomodoro, pomodoroStyle: .classic))
    }
    .modelContainer(previewContainer)
    .environment(\.dynamicTypeSize, .accessibility2)
}
