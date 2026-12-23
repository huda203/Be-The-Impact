//
//  DurationPresetCard.swift
//  Pomodoro feature
//
//  One card in the "How long can you focus?" carousel:
//  hourglass, "25 min", "focus, then a 5 min break".
//

import SwiftUI

struct DurationPresetCard: View {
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
                    .opacity(0.8)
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

#Preview {
    HStack {
        DurationPresetCard(preset: .standard, isSelected: true)
            .frame(width: 220, height: 300)
        DurationPresetCard(preset: PomodoroPreset.all.last!, isSelected: false)
            .frame(width: 220, height: 300)
    }
    .padding()
    .background(Color.appBackground)
}
