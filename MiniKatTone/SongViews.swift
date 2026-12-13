import SwiftUI
import ToneLibrary

/// Favorite song ids, stored on device as a comma-separated string.
@propertyWrapper
struct Favorites: DynamicProperty {
    @AppStorage("favorites") private var raw = ""

    var wrappedValue: [Int] {
        get { raw.split(separator: ",").compactMap { Int($0) } }
        nonmutating set { raw = newValue.map(String.init).joined(separator: ",") }
    }
}

struct SongRow: View {
    let song: Song

    var body: some View {
        NavigationLink(value: song) {
            VStack(alignment: .leading) {
                Text(song.title)
                Text("\(song.artist) · \(song.toneTarget)").font(.footnote).foregroundStyle(.secondary)
            }
        }
    }
}

struct SongsView: View {
    let library: SongLibrary
    @State private var query = ""

    var body: some View {
        NavigationStack {
            let results = library.search(query)
            List(results) { SongRow(song: $0) }
                .overlay {
                    if results.isEmpty { ContentUnavailableView.search(text: query) }
                }
                .navigationTitle("Songs")
                .navigationDestination(for: Song.self) { SongDetailView(song: $0) }
                .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always),
                            prompt: "Song or artist")
                .autocorrectionDisabled()
        }
    }
}

/// Favorite songs. Shown inside the Saved screen's navigation stack.
struct FavoritesList: View {
    let library: SongLibrary
    @Favorites private var favorites

    var body: some View {
        let saved = favorites.compactMap { id in library.songs.first { $0.id == id } }
        List {
            ForEach(saved) { SongRow(song: $0) }
                .onDelete { favorites.remove(atOffsets: $0) }
        }
        .overlay {
            if saved.isEmpty {
                ContentUnavailableView("No favorites yet", systemImage: "star",
                                       description: Text("Tap the star on a song to save it."))
            }
        }
    }
}

struct SongDetailView: View {
    let song: Song
    @Favorites private var favorites
    private var isFavorite: Bool { favorites.contains(song.id) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(song.title).font(.title2.bold())
                    Text("\(song.artist) · \(song.decade)").foregroundStyle(.secondary)
                }
                // Every library entry is an unchecked estimate until verified on the amp.
                Label("Best guess · \(song.confidence.lowercased()) confidence", systemImage: "questionmark.circle")
                    .font(.footnote.weight(.semibold))
                    .padding(.horizontal, 10).padding(.vertical, 6)
                    .background(.orange.opacity(0.18), in: Capsule())
                MySettingsPanel(subject: .song(song))
                Text(song.toneTarget).font(.headline)
                Text(song.tip)
                info("Pickup", "\(song.pickupPosition) (\(song.pickupType))")
                info("Not on this amp", song.pedal)
                info("Guitarist", song.guitarist)
                info("AC30 connection", song.ac30Link)
                if let url = URL(string: song.sourceURL) {
                    Link("Source for the AC30 connection", destination: url)
                }
                Text("Settings are a song-informed approximation, not a documented artist setting or factory preset.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            Button(isFavorite ? "Remove favorite" : "Add favorite", systemImage: isFavorite ? "star.fill" : "star") {
                if isFavorite { favorites.removeAll { $0 == song.id } } else { favorites.append(song.id) }
            }
        }
    }

    private func info(_ title: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.footnote.bold()).foregroundStyle(.secondary)
            Text(text)
        }
    }
}
