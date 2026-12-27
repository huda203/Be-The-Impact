import SwiftUI
import SwiftData

@main
struct MyAppApp: App {
    var body: some Scene {
        WindowGroup {
            // Splash, then the tab bar (MainTabView).
            ContentView()
        }
        .modelContainer(for: [TaskItem.self, Badge.self])
        
        
        
        
    }
}
