//
//  RoundsStepper.swift
//  Pomodoro feature
//
//  "Rounds / about 1h 55 min in total     (−)  4  (+)"
//  VoiceOver users swipe up or down on it to change the number.
//

import SwiftUI

struct RoundsStepper: View {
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
                        .foregroundStyle(Color.appGray)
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

    /// Round gray button, like the Sketch. The visible circle is 36 pt;
    /// the tap area stays 44 pt.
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

#Preview {
    RoundsStepper(
        rounds: 4, totalText: "about 1h 55 min in total",
        canDecrement: true, canIncrement: true,
        onDecrement: {}, onIncrement: {}
    )
    .padding()
    .background(Color.appBackground)
}
