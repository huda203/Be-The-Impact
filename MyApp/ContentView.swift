import SwiftUI
import SwiftData
import Playgrounds

struct ContentView: View {
    var body: some View {
        // TESTING ONLY: shows the Pomodoro flow
        NavigationStack {
            FocusStyleFlow()
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(previewContainer)
}

#Playground {
    _ = 1 + 2
}
