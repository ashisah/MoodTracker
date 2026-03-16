import SwiftUI

@main
struct MoodTrackerApp: App {
    @StateObject private var store = MoodStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
        }
    }
}
