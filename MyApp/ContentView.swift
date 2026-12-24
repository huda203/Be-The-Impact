import SwiftUI
import SwiftData
import Playgrounds

// TESTING ONLY: shows the New task → style picker → Pomodoro flow until the team's
// Home screen and tab bar are ready. Then this moves to wherever "New task" opens from.
struct ContentView: View {
    /// Set when Norah's Next is tapped; opens the next screen.
    @State private var newTask: NewTaskChoice?

    var body: some View {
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
