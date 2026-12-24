import SwiftUI

@main
struct MyAppApp: App {

    // نسخة وحدة يشاركها كل التطبيق
    @StateObject private var badges = BadgesViewModel()

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(badges)
        }
    }
}
