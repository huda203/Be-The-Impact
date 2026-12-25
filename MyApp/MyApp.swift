import SwiftUI
import SwiftData

@main
struct MyAppApp: App {

    // نسخة وحدة يشاركها كل التطبيق
    @StateObject private var badges = BadgesViewModel()

    var body: some Scene {
        WindowGroup {
            // TESTING: opens the New task → style picker → Pomodoro flow.
            // Switch back to MainTabView() when the Home and tab screens are ready.
            ContentView()
                .environmentObject(badges)
        }
        .modelContainer(for: [TaskItem.self, Badge.self])
    }
}
