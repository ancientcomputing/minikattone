import AmpMapper
import SwiftData
import SwiftUI
import ToneLibrary

@main
struct MiniKatToneApp: App {
    private let library: SongLibrary = {
        guard let url = Bundle.main.url(forResource: "library", withExtension: "json"),
              let library = try? SongLibrary(contentsOf: url)
        else { fatalError("library.json is missing or unreadable") }
        return library
    }()

    var body: some Scene {
        WindowGroup {
            RootView(library: library)
                .modelContainer(for: UserResult.self)
        }
    }
}

private enum RootTab: Hashable {
    case sounds, songs, saved, settings
}

struct RootView: View {
    let library: SongLibrary
    @State private var tab = RootTab.sounds
    @State private var showSaved = false

    var body: some View {
        TabView(selection: $tab) {
            Tab("Sounds", systemImage: "dial.medium", value: .sounds) { SoundsView() }
            Tab("Songs", systemImage: "music.note.list", value: .songs) { SongsView(library: library) }
            Tab("Saved", systemImage: "bookmark", value: .saved) { Color.clear }
            Tab("Settings", systemImage: "gearshape", value: .settings) { SettingsView(library: library) }
        }
        // Saved opens as its own full screen with its own bottom bar; the tab bar goes back to where it was.
        .onChange(of: tab) { previous, current in
            guard current == .saved else { return }
            tab = previous
            showSaved = true
        }
        .fullScreenCover(isPresented: $showSaved) { SavedView(library: library) }
    }
}
