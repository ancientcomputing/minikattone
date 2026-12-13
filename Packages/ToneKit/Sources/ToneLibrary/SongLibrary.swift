import AmpMapper
import Foundation

public struct Song: Codable, Identifiable, Hashable, Sendable {
    public let id: Int
    public let title, artist, decade, guitarist, ac30Link: String
    public let sourceURL, toneTarget, pickupPosition, pickupType, pedal, confidence, tip: String
    public let settings: AmpSettings

    public static func == (a: Song, b: Song) -> Bool { a.id == b.id }
    public func hash(into hasher: inout Hasher) { hasher.combine(id) }
}

public struct SongLibrary: Sendable {
    public let songs: [Song]
    private let keys: [(title: String, all: String)]

    public init(songs: [Song]) {
        self.songs = songs
        keys = songs.map { (Self.fold($0.title), Self.fold("\($0.title) \($0.artist)")) }
    }

    public init(contentsOf url: URL) throws {
        self.init(songs: try JSONDecoder().decode([Song].self, from: Data(contentsOf: url)))
    }

    /// Lowercase, no accents or punctuation, so "rem" finds "R.E.M." and "dont" finds "Don't".
    static func fold(_ text: String) -> String {
        let plain = text.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "en_US"))
        let kept = plain.unicodeScalars.filter { CharacterSet.alphanumerics.contains($0) || $0 == " " }
        return String(String.UnicodeScalarView(kept))
    }

    /// Every typed word must appear in the title or artist. Title-prefix matches come first.
    public func search(_ query: String) -> [Song] {
        let folded = Self.fold(query)
        let words = folded.split(separator: " ")
        guard !words.isEmpty else { return songs }
        var first: [Song] = [], rest: [Song] = []
        for (song, key) in zip(songs, keys) where words.allSatisfy({ key.all.contains($0) }) {
            if key.title.hasPrefix(folded) { first.append(song) } else { rest.append(song) }
        }
        return first + rest
    }
}
