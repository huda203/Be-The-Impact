//
//  RoundIndicator.swift
//  Pomodoro feature
//
//  The short dashes under the timer: one per round.
//  Done rounds are full, the current round is the accent color, later rounds are faint.
//

import SwiftUI

struct RoundIndicator: View {
    let currentRound: Int   // starts at 1
    let totalRounds: Int

    var body: some View {
        HStack(spacing: 6) {
            ForEach(1...max(totalRounds, 1), id: \.self) { round in
                Capsule()
                    .fill(color(for: round))
                    .frame(width: 22, height: 4)
            }
        }
        // The subtitle already says "round 2 of 4", so VoiceOver skips the dashes.
        .accessibilityHidden(true)
    }

    private func color(for round: Int) -> Color {
        if round < currentRound { return Color.appInk }
        if round == currentRound { return Color.appAccent }
        return Color.appGray.opacity(0.3)
    }
}

#Preview {
    VStack(spacing: 16) {
        RoundIndicator(currentRound: 1, totalRounds: 4)
        RoundIndicator(currentRound: 2, totalRounds: 4)
        RoundIndicator(currentRound: 4, totalRounds: 4)
    }
    .padding()
    .background(Color.appBackground)
}
