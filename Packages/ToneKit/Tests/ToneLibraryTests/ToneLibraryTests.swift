import AmpMapper
import Foundation
import Testing
@testable import ToneLibrary

private func library() throws -> SongLibrary {
    var root = URL(filePath: #filePath)
    for _ in 0..<5 { root.deleteLastPathComponent() }
    return try SongLibrary(contentsOf: root.appending(path: "MiniKatTone/library.json"))
}

@Test func bundledLibraryLoads() throws {
    let songs = try library().songs
    #expect(songs.count == 1000)
    #expect(Set(songs.map(\.id)).count == 1000)
    #expect(songs.allSatisfy { [$0.settings.gain, $0.settings.tone, $0.settings.reverb].allSatisfy(Clock.range.contains) })
}

@Test func searchIgnoresCaseAndPunctuation() throws {
    let l = try library()
    #expect(l.search("apache").first?.artist == "The Shadows")
    #expect(l.search("rem").contains { $0.artist == "R.E.M." })
    #expect(l.search("shes electric").first?.title == "She's Electric")
    #expect(l.search("zzzzqqq").isEmpty)
    #expect(l.search("  ").count == 1000)
}
