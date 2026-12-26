import SwiftUI
import SwiftData
import Playgrounds

// The app's first screen: the Dotti splash, then the app underneath it.
// TESTING ONLY (the part under the splash): shows the New task → style picker → Pomodoro
// flow until the team's Home screen and tab bar are ready.
struct ContentView: View {
    /// True while the splash animation plays; it then fades away.
    @State private var showsSplash = true
    /// Set when Norah's Next is tapped; opens the next screen.
    @State private var newTask: NewTaskChoice?

    var body: some View {
        ZStack {
            // Built behind the splash, so it's ready the moment the splash fades.
            NavigationStack {
                NewTaskView { title, technique in
                    newTask = NewTaskChoice(title: title, technique: technique)
                }
                .navigationDestination(item: $newTask) { choice in
                    switch choice.technique {
                    case .pomodoro:
                        FocusStyleFlow(taskName: choice.title)
                    case .breakdown:
                        Text("Break-down screens go here")
                    }
                }
            }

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

/// What the New task screen picked: the name and the technique.
private struct NewTaskChoice: Hashable {
    let title: String
    let technique: Technique
}

#Preview {
    ContentView()
        .modelContainer(previewContainer)
}

#Playground {
    _ = 1 + 2
}
