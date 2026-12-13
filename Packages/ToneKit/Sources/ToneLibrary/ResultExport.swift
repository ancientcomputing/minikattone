import AmpMapper
import Foundation

/// One saved tone ("I ended up at…" entry), flattened for export.
public struct ResultRecord: Sendable {
    public var date: Date
    /// The player's name for the tone.
    public var name: String
    /// nil for preset sounds.
    public var songID: Int?
    public var title, artist, toneTarget: String
    public var guitar: GuitarType
    public var suggested, final: AmpSettings
    public var volume: Double?

    public init(date: Date, name: String, songID: Int?, title: String, artist: String, toneTarget: String,
                guitar: GuitarType, suggested: AmpSettings, final: AmpSettings, volume: Double?) {
        self.date = date
        self.name = name
        self.songID = songID
        self.title = title
        self.artist = artist
        self.toneTarget = toneTarget
        self.guitar = guitar
        self.suggested = suggested
        self.final = final
        self.volume = volume
    }
}

public enum ResultExport {
    static let header = ["date", "name", "song_id", "song", "artist", "tone_target", "guitar",
                         "suggested_gain", "suggested_tone", "suggested_reverb", "suggested_boost", "suggested_mode",
                         "final_gain", "final_tone", "final_reverb", "final_boost", "final_mode",
                         "final_volume"]

    public static func csv(_ records: [ResultRecord]) -> String {
        func knobs(_ s: AmpSettings) -> [String] {
            [Clock.label(s.gain), Clock.label(s.tone), Clock.label(s.reverb), s.boost ? "On" : "Off", s.mode.rawValue]
        }
        let rows = records.map { r in
            [r.date.ISO8601Format(), r.name, r.songID.map(String.init) ?? "", r.title, r.artist, r.toneTarget, r.guitar.rawValue]
                + knobs(r.suggested) + knobs(r.final)
                + [r.volume.map(Clock.label) ?? ""]
        }
        return ([header] + rows).map { $0.map(escape).joined(separator: ",") }.joined(separator: "\r\n") + "\r\n"
    }

    static func escape(_ field: String) -> String {
        guard field.contains(where: { ",\"\r\n".contains($0) || $0 == "\r\n" }) else { return field }
        return "\"" + field.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }
}
