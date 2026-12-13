import Foundation

/// One saved tone ("I ended up at…" entry), flattened for export.
public struct ResultRecord: Sendable {
    public var date: Date
    /// The player's name for the tone.
    public var name: String
    /// The preset sound it started from.
    public var sound: String
    public var guitar: GuitarType
    public var suggested, final: AmpSettings
    public var volume: Double?

    public init(date: Date, name: String, sound: String, guitar: GuitarType,
                suggested: AmpSettings, final: AmpSettings, volume: Double?) {
        self.date = date
        self.name = name
        self.sound = sound
        self.guitar = guitar
        self.suggested = suggested
        self.final = final
        self.volume = volume
    }
}

public enum ResultExport {
    static let knobs = ["type", "gain", "bass", "middle", "treble", "delay_time", "delay_level"]
    static let header = ["date", "name", "sound", "guitar"]
        + knobs.map { "suggested_" + $0 } + knobs.map { "final_" + $0 } + ["final_volume"]

    public static func csv(_ records: [ResultRecord]) -> String {
        func knobs(_ s: AmpSettings) -> [String] {
            [s.mode.label] + [s.gain, s.bass, s.middle, s.treble, s.delayTime].map(Clock.label)
                + [s.delayIsOff ? "Off" : Clock.label(s.delayLevel)]
        }
        let rows = records.map { r in
            [r.date.ISO8601Format(), r.name, r.sound, r.guitar.rawValue]
                + knobs(r.suggested) + knobs(r.final) + [r.volume.map(Clock.label) ?? ""]
        }
        return ([header] + rows).map { $0.map(escape).joined(separator: ",") }.joined(separator: "\r\n") + "\r\n"
    }

    static func escape(_ field: String) -> String {
        guard field.contains(where: { ",\"\r\n".contains($0) }) else { return field }
        return "\"" + field.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }
}
