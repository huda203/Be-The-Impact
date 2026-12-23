//
//  HourglassSlot.swift
//  Pomodoro feature
//
//  The spot where a screen shows its hourglass.
//
//  On its own (previews, Flexible Pomodoro), the slot simply draws a HourglassView.
//  Inside PomodoroSessionView the slot stays empty and only reports where it is:
//  the session draws one shared HourglassView there, so the same hourglass lives
//  through focus and break and can play its flip when the phase changes.
//

import SwiftUI

struct HourglassSlot: View {
    let progress: Double
    var isBreak: Bool = false
    var isRunning: Bool = true

    @Environment(\.usesSharedHourglass) private var usesSharedHourglass

    var body: some View {
        if usesSharedHourglass {
            // Same size as the hourglass (it is drawn in a 100 × 140 box), but invisible.
            Color.clear
                .aspectRatio(100 / 140, contentMode: .fit)
                .anchorPreference(key: HourglassSlotKey.self, value: .bounds) { $0 }
                .accessibilityHidden(true)
        } else {
            HourglassView(progress: progress, isBreak: isBreak, isRunning: isRunning)
        }
    }
}

extension EnvironmentValues {
    /// True inside a screen that draws one shared hourglass over the slot.
    @Entry var usesSharedHourglass = false
}

/// Where the current screen's hourglass slot is.
struct HourglassSlotKey: PreferenceKey {
    static let defaultValue: Anchor<CGRect>? = nil

    static func reduce(value: inout Anchor<CGRect>?, nextValue: () -> Anchor<CGRect>?) {
        value = value ?? nextValue()
    }
}

extension View {
    /// Draws one hourglass, kept alive across screen changes, over the hourglass
    /// slot of whatever screen is inside. Hidden when that screen has no slot.
    func sharedHourglass(progress: Double, isBreak: Bool, isRunning: Bool) -> some View {
        environment(\.usesSharedHourglass, true)
            .overlayPreferenceValue(HourglassSlotKey.self) { anchor in
                GeometryReader { geo in
                    let rect = anchor.map { geo[$0] } ?? .zero
                    // Always in the tree (never inside an `if`), so its flip state survives.
                    HourglassView(progress: progress, isBreak: isBreak, isRunning: isRunning)
                        .frame(width: rect.width, height: rect.height)
                        .position(x: rect.midX, y: rect.midY)
                        // The focus and break screens can place the slot a little differently
                        // (Flexible's are laid out differently), so glide there during the flip.
                        .animation(.smooth(duration: 0.6), value: isBreak)
                        .opacity(anchor == nil ? 0 : 1)
                }
            }
    }
}
