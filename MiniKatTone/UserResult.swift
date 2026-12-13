import AmpMapper
import Foundation
import SwiftData
import ToneLibrary

/// What the player actually settled on for a song or preset sound. Stays on the device unless exported.
@Model
final class UserResult {
    var date: Date
    /// The player's name for this tone. Defaulted so entries saved before names existed still load.
    var name: String = ""
    var songID: Int
    /// Set instead of a song id for preset sounds.
    var vibeID: String?
    var guitarRaw: String
    // What the app was suggesting at the time, so later library changes don't rewrite history.
    var suggested: AmpSettings
    var final: AmpSettings
    var volume: Double?

    init(name: String, songID: Int, vibeID: String?, guitar: GuitarType, suggested: AmpSettings, final: AmpSettings, volume: Double?) {
        date = .now
        self.name = name
        self.songID = songID
        self.vibeID = vibeID
        guitarRaw = guitar.rawValue
        self.suggested = suggested
        self.final = final
        self.volume = volume
    }

    /// nil if the song or sound no longer exists.
    func record(songs: [Int: Song]) -> ResultRecord? {
        let title: String, artist: String, toneTarget: String
        if let vibeID {
            guard let vibe = Vibe.all.first(where: { $0.id == vibeID }) else { return nil }
            (title, artist, toneTarget) = (vibe.name, "", "Preset sound")
        } else {
            guard let song = songs[songID] else { return nil }
            (title, artist, toneTarget) = (song.title, song.artist, song.toneTarget)
        }
        return ResultRecord(date: date, name: name, songID: vibeID == nil ? songID : nil, title: title, artist: artist, toneTarget: toneTarget,
                     guitar: GuitarType(rawValue: guitarRaw) ?? .asSuggested,
                     suggested: suggested, final: final, volume: volume)
    }
}
