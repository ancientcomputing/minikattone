import SwiftData
import SwiftUI

@main
struct MiniKatToneApp: App {
    var body: some Scene {
        WindowGroup {
            TabView {
                Tab("Sounds", systemImage: "dial.medium") { SoundsView() }
                Tab("Saved", systemImage: "bookmark") { SavedView() }
                Tab("Settings", systemImage: "gearshape") { SettingsView() }
            }
            .modelContainer(for: UserResult.self)
        }
    }
}
