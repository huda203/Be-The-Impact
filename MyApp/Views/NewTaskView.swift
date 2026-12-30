//
//  Newtaskview.swift
//  MyApp
//
//  Created by Norah Bindokhi on 12/07/1448 AH.
//

import SwiftUI

struct NewTaskView: View {
    @State private var viewModel = NewTaskViewModel()

    /// Called when the user taps Next, with the task name and the chosen technique.
    var onNext: (String, Technique) -> Void = { _, _ in }

    /// Card size from the design (239 × 247). Grows with Dynamic Type so the text fits.
    @ScaledMetric(relativeTo: .body) private var cardWidth: CGFloat = 239
    @ScaledMetric(relativeTo: .body) private var cardHeight: CGFloat = 247

    var body: some View {
        // One layout, built once: the content is at least as tall as the screen, so the cards
        // sit in the middle when there's room, and it scrolls when there isn't (keyboard open,
        // very large text). Built once matters: two copies would swap when the keyboard opens,
        // replacing the text field and closing the keyboard again.
        GeometryReader { screen in
            ScrollView {
                content
                    .frame(minHeight: screen.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollDismissesKeyboard(.interactively)
        }
        // Inside a tab, 12 above the tab bar. That lines it up with the session's buttons, which sit
        // 60 above the screen bottom because the session covers the tab bar.
        .safeAreaInset(edge: .bottom) {
            PrimaryButton(title: "Next") {
                // Card 0 is Pomodoro, card 1 is Break-down.
                onNext(viewModel.title, viewModel.selectedIndex == 1 ? .breakdown : .pomodoro)
            }
            .disabled(!viewModel.canStart)
            .opacity(viewModel.canStart ? 1 : 0.4)
            .padding(.horizontal)
            .padding(.top, 8)
            .padding(.bottom, 12)
            .background(Color.appBackground)
        }
        .background(Color.appBackground)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("What do you want to start?")
                .font(.title2.bold())
                .foregroundStyle(Color.appInk)
                .accessibilityAddTraits(.isHeader)

            // The only place the task's name is typed; the next screens show it read-only.
            PomodoroRowCard {
                TextField("Clean my room", text: $viewModel.title)
                    .font(.body)
                    .submitLabel(.done)
                    .padding(.vertical, 3)
                    .accessibilityLabel("Task")
            }
            .padding(.top, 24)

            // Equal space above and below the cards keeps them in the middle.
            Spacer(minLength: 32)

            carousel

            pageDots
                .padding(.top, 12)

            Spacer(minLength: 16)
        }
        .padding(.horizontal)
        .padding(.top, 8)          // same top spacing as every screen in the flow
        .padding(.bottom)
    }

    private var carousel: some View {
        GeometryReader { geometry in
            // Never wider than the screen, even with very large text.
            let width = min(cardWidth, geometry.size.width - 64)
            ScrollView(.horizontal) {
                HStack(spacing: 16) {
                    TechniqueCard(title: "Pomodoro",
                                  icon: "hourglass",
                                  hintIcon: "studentdesk",
                                  hint: "Works best with study tasks",
                                  steps: ["Focus for 25 minutes",
                                          "Take a 5-minute break",
                                          "After 4 rounds, take a longer break"],
                                  footer: "Short sprints make big tasks feel lighter.",
                                  isSelected: viewModel.selectedIndex == 0,
                                  size: CGSize(width: width, height: cardHeight))
                        .id(0)

                    TechniqueCard(title: "Break-down tasks",
                                  icon: "list.clipboard",
                                  hintIcon: "clock",
                                  hint: "Works best with daily tasks",
                                  steps: ["Split your task into small steps",
                                          "Start with the easiest one",
                                          "Check off each step as you finish it"],
                                  footer: "Small steps make starting easier.",
                                  isSelected: viewModel.selectedIndex == 1,
                                  size: CGSize(width: width, height: cardHeight))
                        .id(1)
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.viewAligned)
            .scrollPosition(id: $viewModel.selectedIndex)
            .scrollIndicators(.hidden)
            .scrollClipDisabled()
            // Centers the selected card on any screen width (was a fixed 77, right only for one phone size).
            .contentMargins(.horizontal, (geometry.size.width - width) / 2, for: .scrollContent)
        }
        // The card's height plus the DarkCard padding.
        .frame(height: cardHeight + 40)
        .padding(.horizontal, -16)   // run edge to edge past the screen padding
    }

    // Same dots as the Pomodoro setup screen.
    private var pageDots: some View {
        HStack(spacing: 6) {
            ForEach(0..<2) { index in
                Circle()
                    .fill(index == viewModel.selectedIndex ? Color.appInk : Color.appGray.opacity(0.3))
                    .frame(width: 6, height: 6)
            }
        }
        .frame(maxWidth: .infinity)
        .accessibilityHidden(true)   // the selected card already says "Selected"
    }
}

struct TechniqueCard: View {
    let title: String
    let icon: String
    let hintIcon: String
    let hint: String
    let steps: [String]
    let footer: String
    let isSelected: Bool
    /// Set by the carousel, so the card grows with Dynamic Type and fits the screen.
    var size = CGSize(width: 239, height: 247)
    @State private var isFlipped = false

    /// The big decorative icon also grows with the text size.
    @ScaledMetric(relativeTo: .largeTitle) private var iconSize: CGFloat = 80

    var body: some View {
        ZStack {
            front
                .opacity(isFlipped ? 0 : 1)
                .accessibilityHidden(isFlipped)    // VoiceOver reads only the side you can see
            back
                .opacity(isFlipped ? 1 : 0)
                .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
                .accessibilityHidden(!isFlipped)
        }
        .overlay(
            // Same corners as DarkCard (24), so the outline follows the card's edge.
            RoundedRectangle(cornerRadius: 24)
                .strokeBorder(Color.appAccent, lineWidth: isSelected ? 2.5 : 0)
        )
        .rotation3DEffect(.degrees(isFlipped ? 180 : 0),
                          axis: (x: 0, y: 1, z: 0),
                          perspective: 0.4)
        .animation(.easeInOut(duration: 0.5), value: isFlipped)

        .scaleEffect(isSelected ? 1 : 0.88)
        .animation(.easeInOut(duration: 0.25), value: isSelected)
    }

    var front: some View {
        DarkCard {
            VStack(alignment: .leading) {
                HStack(alignment: .top) {
                    Text(title)
                        .font(.title3.bold())
                        .accessibilityAddTraits(isSelected ? .isSelected : [])
                    Spacer()
                    Button {
                        withAnimation(.easeInOut(duration: 0.5)) {
                            isFlipped = true
                        }
                    } label: {
                        Image(systemName: "info.circle")
                            .font(.title2)
                            .frame(width: 44, height: 44, alignment: .topTrailing)   // Apple's minimum tap size
                            .contentShape(Rectangle())
                    }
                    .accessibilityLabel("How \(title) works")
                }

                Spacer()

                HStack(spacing: 8) {
                    Image(systemName: hintIcon)
                        .accessibilityHidden(true)
                    Text(hint)
                        .font(.caption)
                }
            }
            .overlay {
                Image(systemName: icon)
                    .font(.system(size: iconSize))
                    .accessibilityHidden(true)   // decorative
            }
            .foregroundStyle(Color.appAccent)
            .frame(height: size.height)
        }
        .frame(width: size.width)
    }

    var back: some View {
        DarkCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text("How it works")
                        .font(.title3.bold())
                    Spacer()

                    Button {
                        withAnimation(.easeInOut(duration: 0.5)) {
                            isFlipped = false
                        }
                    } label: {
                        Image(systemName: "xmark")
                            .font(.title3)
                            .frame(width: 44, height: 44, alignment: .topTrailing)   // Apple's minimum tap size
                            .contentShape(Rectangle())
                    }
                    .accessibilityLabel("Close")
                }

                .foregroundStyle(Color.appAccent)

                ForEach(steps.indices, id: \.self) { index in
                    HStack(alignment: .top, spacing: 10) {
                        Text("\(index + 1)")
                            .font(.caption.bold())
                            .foregroundStyle(Color.appInk)
                            .frame(width: 22, height: 22)
                            .background(Color.appAccent, in: Circle())
                        Text(steps[index])
                            .font(.subheadline)
                    }
                }

                Spacer()

                Text(footer)
                    .font(.caption)
                    .foregroundStyle(Color.appAccent)
                    .frame(maxWidth: .infinity)
            }
            .frame(height: size.height)
        }
        .frame(width: size.width)
    }
}

#Preview {
    NavigationStack {
        NewTaskView()
    }
}
