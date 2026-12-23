//
//  PomodoroDarkCard.swift
//  Pomodoro feature
//
//  The Pomodoro screens' own black card (the duration cards on the setup screen),
//  so it can match the Sketch without changing DarkCard for the whole team.
//  White rows use PomodoroRowCard. Flexible's "Break earned" pill is EarnedBreakPill.
//  Colors come from the design system tokens, so palette changes still apply.
//

import SwiftUI

struct PomodoroDarkCard<Content: View>: View {
    /// Draws the accent outline used for the selected card.
    var isHighlighted = false
    let content: Content

    // Change these to match the Sketch.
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

    // Change these to match the Sketch.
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



/// "Break earned: 4 min 30 s" — the pill on Flexible's focus and break screens.
/// The design system has no pill yet, so it lives here with the other Pomodoro pieces.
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

#Preview {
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

#Preview {
    VStack(spacing: 16) {
        PomodoroRowCard {
            Text("Math revision").foregroundStyle(Color.appGray)
        }
        PomodoroRowCard {
            Text("Rounds").font(.headline)
        }
        EarnedBreakPill(time: 4 * 60)
        EarnedBreakPill(time: 4 * 60 + 30)
    }
    .padding()
    .background(Color.appBackground)
}
