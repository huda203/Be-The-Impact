import SwiftUI
import SwiftData

// The app's first screen: the Dotti splash, then the tab bar (MainTabView in DesignSystem).
struct ContentView: View {
    /// True while the splash animation plays; it then fades away.
    @State private var showsSplash = true

    var body: some View {
        ZStack {
            // Built behind the splash, so it's ready the moment the splash fades.
            MainTabView()

            if showsSplash {
                SplashScreenView {
                    // The splash ends on a white screen, so a short fade into the app looks seamless.
                    withAnimation(.easeOut(duration: 0.4)) { showsSplash = false }
                }
                .transition(.opacity)
                .zIndex(1)   // keeps it on top while it fades out
            }
        }
    }
}

/// Takes the Home tab back to its first screen (New task). Call it like a function: `backToHome()`.
/// Set by NewTaskFlow; does nothing anywhere else (for example a session opened from My Tasks).
struct BackToHomeAction: Equatable {
    private let run: () -> Void

    init(_ run: @escaping () -> Void = { }) {
        self.run = run
    }

    func callAsFunction() { run() }

    // Always equal: the action never changes, so passing it down again doesn't redraw every screen.
    // (A plain closure can't be compared, which is what Xcode's warning was about.)
    static func == (lhs: Self, rhs: Self) -> Bool { true }
}

extension EnvironmentValues {
    @Entry var backToHome = BackToHomeAction()
}

// New task → style picker (Pomodoro) → setup. Must be inside a NavigationStack.
struct NewTaskFlow: View {
    /// Set when Norah's Next is tapped; opens the next screen.
    @State private var newTask: NewTaskChoice?

    var body: some View {
        NewTaskView { title, technique in
            newTask = NewTaskChoice(title: title, technique: technique)
        }
        .navigationDestination(item: $newTask) { choice in
            switch choice.technique {
            case .pomodoro:
                FocusStyleFlow(taskName: choice.title)
                    // Clearing the choice closes every screen after New task.
                    .environment(\.backToHome, BackToHomeAction { newTask = nil })
            case .breakdown:
                BreakdownFlow(taskName: choice.title)
                    .environment(\.backToHome, BackToHomeAction { newTask = nil })
            }
        }
    }
}

/// What the New task screen picked: the name and the technique.
private struct NewTaskChoice: Hashable {
    let title: String
    let technique: Technique
}

#Preview {
    ContentView()
        .modelContainer(previewContainer)
}
