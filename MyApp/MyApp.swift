import SwiftUI
import SwiftData
import AVFoundation

@main
struct MyAppApp: App {
    init() {
        // Short UI sounds: follow the silent switch and don't stop the user's music.
        try? AVAudioSession.sharedInstance().setCategory(.ambient)
    }

    var body: some Scene {
        WindowGroup {
            // Splash, then the tab bar (MainTabView).
            ContentView()
        }
        .modelContainer(for: [TaskItem.self, Badge.self])
        
        
        
        
    }
}
