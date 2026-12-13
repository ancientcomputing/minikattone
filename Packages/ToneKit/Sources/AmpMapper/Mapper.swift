import Foundation

public enum DriveClass: String, Codable, CaseIterable, Sendable {
    case clean, edgeOfBreakup, crunch, overdrive, highGain, fuzz
}

/// Amp-agnostic description of a sound.
public struct ToneProfile: Codable, Equatable, Sendable {
    public var drive: DriveClass
    public var driveAmount: Int
    public var brightness: Int
    public var ambience: Int

    public init(drive: DriveClass, driveAmount: Int, brightness: Int, ambience: Int) {
        self.drive = drive
        self.driveAmount = driveAmount
        self.brightness = brightness
        self.ambience = ambience
    }
}

public struct CalibrationAnchor: Codable, Sendable {
    public var driveClass: DriveClass
    public var gainMin: String
    public var gainMax: String
    public var tone: String
    public var reverb: String
    public var boost: Bool
    public var mode: AmpMode
}

public struct Calibration: Sendable {
    public enum Failure: Error { case missingAnchor(DriveClass), badClock(String) }

    struct Anchor: Sendable {
        var gain: ClosedRange<Double>
        var tone: Double
        var reverb: Double
        var boost: Bool
        var mode: AmpMode
    }

    /// Keeps reverb from washing out at home volume (2:00).
    public static let reverbCap = 7.0

    let anchors: [DriveClass: Anchor]

    public init(json: Data) throws {
        var result: [DriveClass: Anchor] = [:]
        func parse(_ text: String) throws -> Double {
            guard let v = Clock.value(text) else { throw Failure.badClock(text) }
            return v
        }
        for a in try JSONDecoder().decode([CalibrationAnchor].self, from: json) {
            let low = try parse(a.gainMin), high = try parse(a.gainMax)
            guard low <= high else { throw Failure.badClock("\(a.gainMin)-\(a.gainMax)") }
            result[a.driveClass] = Anchor(gain: low...high, tone: try parse(a.tone),
                                          reverb: try parse(a.reverb), boost: a.boost, mode: a.mode)
        }
        for drive in DriveClass.allCases where result[drive] == nil { throw Failure.missingAnchor(drive) }
        anchors = result
    }

    public static func bundled() throws -> Calibration {
        let url = Bundle.module.url(forResource: "calibration", withExtension: "json")!
        return try Calibration(json: Data(contentsOf: url))
    }

    public func settings(for profile: ToneProfile, guitar: GuitarType = .asSuggested) -> AmpSettings {
        let a = anchors[profile.drive]!
        func unit(_ n: Int) -> Double { Double(min(max(n, 0), 10)) }
        let gain = a.gain.lowerBound + (a.gain.upperBound - a.gain.lowerBound) * unit(profile.driveAmount) / 10
        return AmpSettings(
            gain: gain,
            tone: a.tone + (unit(profile.brightness) - 5) * 0.5,
            reverb: min(a.reverb + (unit(profile.ambience) - 5) * 0.5, Self.reverbCap),
            boost: a.boost,
            mode: a.mode
        ).adjusted(for: guitar)
    }
}
