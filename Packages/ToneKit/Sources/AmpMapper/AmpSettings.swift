public enum AmpMode: String, Codable, Sendable { case clean, drive }

public enum GuitarType: String, Codable, CaseIterable, Sendable {
    case asSuggested, singleCoil, humbucker, p90

    public var toneOffset: Double {
        switch self {
        case .humbucker: 1
        case .singleCoil: -0.5
        case .asSuggested, .p90: 0
        }
    }
}

public enum Nudge: CaseIterable, Sendable { case cleaner, dirtier, darker, brighter, drier, wetter }

/// Positions of the AC Mini's controls. Volume is always "to taste".
public struct AmpSettings: Codable, Equatable, Sendable {
    public var gain: Double
    public var tone: Double
    public var reverb: Double
    public var boost: Bool
    public var mode: AmpMode

    public init(gain: Double, tone: Double, reverb: Double, boost: Bool, mode: AmpMode) {
        self.gain = Clock.snap(gain)
        self.tone = Clock.snap(tone)
        self.reverb = Clock.snap(reverb)
        self.boost = boost
        self.mode = mode
    }

    /// One half-hour step in the requested direction, never leaving the knob's travel.
    public func nudged(_ nudge: Nudge) -> AmpSettings {
        var s = self
        switch nudge {
        case .cleaner: s.gain = Clock.snap(gain - 0.5)
        case .dirtier: s.gain = Clock.snap(gain + 0.5)
        case .darker: s.tone = Clock.snap(tone - 0.5)
        case .brighter: s.tone = Clock.snap(tone + 0.5)
        case .drier: s.reverb = Clock.snap(reverb - 0.5)
        case .wetter: s.reverb = Clock.snap(reverb + 0.5)
        }
        return s
    }

    public func adjusted(for guitar: GuitarType) -> AmpSettings {
        var s = self
        s.tone = Clock.snap(tone + guitar.toneOffset)
        return s
    }
}
