import Foundation
import SwiftData
import ToneKit

/// A tone the player saved: what they actually settled on for a preset sound. Stays on the device unless exported.
@Model
final class UserResult {
    var date: Date
    /// The player's name for this tone.
    var name: String
    /// The preset sound it started from.
    var vibeID: String
    var guitarRaw: String
    // What the app was suggesting at the time, so later preset changes don't rewrite history.
    var suggested: AmpSettings
    var final: AmpSettings
    var volume: Double?

    init(name: String, vibeID: String, guitar: GuitarType, suggested: AmpSettings, final: AmpSettings, volume: Double?) {
        date = .now
        self.name = name
        self.vibeID = vibeID
        guitarRaw = guitar.rawValue
        self.suggested = suggested
        self.final = final
        self.volume = volume
    }

    var vibe: Vibe? { Vibe.all.first { $0.id == vibeID } }

    /// The sound's name, or a placeholder if a later version removed that preset.
    var soundName: String { vibe?.name ?? "Removed sound" }

    var record: ResultRecord {
        ResultRecord(date: date, name: name, sound: soundName, guitar: GuitarType(rawValue: guitarRaw) ?? .asSuggested,
                     suggested: suggested, final: final, volume: volume)
    }
}
