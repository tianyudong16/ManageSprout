// ManageSprout - App Entry Point
// Source: SwiftData model container setup
// - https://developer.apple.com/documentation/swiftdata/modelcontainer
// - https://developer.apple.com/documentation/swiftdata

import SwiftUI
import SwiftData

@main
struct ManageSproutApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        // Source: .modelContainer registers SwiftData models for the app
        // - https://developer.apple.com/documentation/swiftdata/modelcontainer
        .modelContainer(for: [TaskItem.self, UserProfile.self, Incentive.self])
    }
}
