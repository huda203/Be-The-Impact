//
//  PomodoroCards.swift
//  Pomodoro feature
//
//  Small building blocks shared by the Pomodoro screens:
//    • PomodoroDarkCard: the black duration cards on the setup screen.
//    • PomodoroRowCard:  the white rows (task title, rounds).
//    • EarnedBreakPill:  Flexible's "Break earned: 4 min 30 s".
//    • TaskNameRow:      the task's name, shown but not editable (it's typed on New task).
//  They live here, not in DesignSystem, so they can match the Sketch without
//  changing DarkCard and LightCard for the whole team. Colors still come from the
//  design system, so palette changes apply.
//

import SwiftUI

struct PomodoroDarkCard<Content: View>: View {
    /// Draws the accent outline used for the selected card.
    var isHighlighted = false
    let content: Content

    private let cornerRadius: CGFloat = 24
    private let padding: CGFloat = 20
    private let highlightWidth: CGFloat = 2.5

    init(isHighlighted: Bool = false, @ViewBuilder content: () -> Content) {
        self.isHighlighted = isHighlighted
        self.content = content()
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .foregroundStyle(Color.appBackground)
            .background(Color.appInk, in: shape)
            .overlay(shape.strokeBorder(Color.appAccent, lineWidth: isHighlighted ? highlightWidth : 0))
    }
}

struct PomodoroRowCard<Content: View>: View {
    let content: Content

    private let cornerRadius: CGFloat = 16
    private let horizontalPadding: CGFloat = 16
    private let verticalPadding: CGFloat = 14
    private let borderWidth: CGFloat = 1

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        content
            .padding(.horizontal, horizontalPadding)
            .padding(.vertical, verticalPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .foregroundStyle(Color.appInk)
            .background(Color(.systemBackground), in: shape)   // same white as the shared LightCard
            .overlay(shape.strokeBorder(Color.appGray.opacity(0.2), lineWidth: borderWidth))
    }
}

/// Shown on Flexible's focus and break screens. VoiceOver reads the time in words.
struct EarnedBreakPill: View {
    let time: TimeInterval

    var body: some View {
        Text("Break earned: \(TimeFormatting.minutesAndSeconds(time))")
            .font(.footnote.bold())
            .foregroundStyle(Color.appInk)
            .padding(.horizontal, 14)
            .padding(.vertical, 6)
            .background(Color.appAccent, in: Capsule())
            .accessibilityLabel("Break earned: \(TimeFormatting.spoken(time))")
    }
}

/// The task's name on the screens after New task. Shown on a darker fill, with no border,
/// so it reads as information rather than a field to type in. Same size as the text field.
struct TaskNameRow: View {
    let title: String

    var body: some View {
        Text(title)
            .font(.headline)
            .foregroundStyle(Color.appInk)
            .lineLimit(2)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityLabel("Task: \(title)")
    }
}

#Preview("Dark cards") {
    VStack(spacing: 16) {
        PomodoroDarkCard {
            Text("25 min").font(.title2.bold())
        }
        PomodoroDarkCard(isHighlighted: true) {
            Text("Selected").font(.title2.bold())
        }
    }
    .padding()
    .background(Color.appBackground)
}

#Preview("Row cards and pill") {
    VStack(spacing: 16) {
        PomodoroRowCard {
            Text("Math revision").foregroundStyle(Color.appGray)
        }
        PomodoroRowCard {
            Text("Rounds").font(.headline)
        }
        TaskNameRow(title: "Math revision")
        EarnedBreakPill(time: 4 * 60)
        EarnedBreakPill(time: 4 * 60 + 30)
    }
    .padding()
    .background(Color.appBackground)
}
