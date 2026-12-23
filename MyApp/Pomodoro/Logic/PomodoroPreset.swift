//
//  PomodoroPreset.swift
//  Pomodoro feature
//
//  The duration cards on "How long can you focus?".
//  To change the choices, edit `all` only.
//

import Foundation

struct PomodoroPreset: Identifiable, Hashable {
    let focusMinutes: Int
    let breakMinutes: Int

    var id: Int { focusMinutes }

    static let all: [PomodoroPreset] = {
        var presets = [
            PomodoroPreset(focusMinutes: 15, breakMinutes: 3),
            PomodoroPreset(focusMinutes: 25, breakMinutes: 5),
            PomodoroPreset(focusMinutes: 50, breakMinutes: 10)
        ]
        #if DEBUG
        // For testing 
        // Debug builds only, so it never reaches the App Store.
        presets.insert(PomodoroPreset(focusMinutes: 1, breakMinutes: 1), at: 0)
        #endif
        return presets
    }()

    static let standard = PomodoroPreset(focusMinutes: 25, breakMinutes: 5)
}
