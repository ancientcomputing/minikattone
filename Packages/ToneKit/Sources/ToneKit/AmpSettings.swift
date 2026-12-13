/// The Katana Mini's three-way type switch.
public enum AmpMode: String, Codable, CaseIterable, Sendable {
    case clean, crunch, brown

    public var label: String {
        switch self {
        case .clean: "Clean"
        case .crunch: "Crunch"
        case .brown: "Brown"
        }
    }
}

/// The same choices as MiniACTone, plus high-output humbuckers for the metal sounds. Presets assume
/// vintage-output humbuckers (PAF style), so Humbucker changes nothing; P-90 also changes nothing, since the
/// cheat sheet's advice for it depends on whether you're playing lead or rhythm.
public enum GuitarType: String, Codable, CaseIterable, Sendable {
    case asSuggested, singleCoil, humbucker, p90, highOutput

    func apply(to s: inout AmpSettings) {
        switch self {
        case .asSuggested, .humbucker, .p90:
            break
        case .singleCoil:
            // Lower output and brighter: a little more gain, a little less treble.
            s.gain = Clock.snap(s.gain + 0.5)
            s.treble = Clock.snap(s.treble - 0.5)
        case .highOutput:
            // Hot humbuckers already bring bass, mids and output: back off gain an hour, trim bass and mids.
            s.gain = Clock.snap(s.gain - 1)
            s.bass = Clock.snap(s.bass - 0.5)
            s.middle = Clock.snap(s.middle - 0.5)
        }
    }
}

public enum Nudge: CaseIterable, Sendable {
    case cleaner, dirtier, darker, brighter, lessMids, moreMids, drier, wetter
}

/// Positions of the Katana Mini's controls. Volume is always "to taste"; a Delay Level of 0 means delay off.
public struct AmpSettings: Codable, Equatable, Sendable {
    public var mode: AmpMode
    public var gain: Double
    public var bass: Double
    public var middle: Double
    public var treble: Double
    public var delayTime: Double
    public var delayLevel: Double

    public init(mode: AmpMode, gain: Double, bass: Double, middle: Double, treble: Double,
                delayTime: Double, delayLevel: Double) {
        self.mode = mode
        self.gain = Clock.snap(gain)
        self.bass = Clock.snap(bass)
        self.middle = Clock.snap(middle)
        self.treble = Clock.snap(treble)
        self.delayTime = Clock.snap(delayTime)
        self.delayLevel = Clock.snap(delayLevel)
    }

    public var delayIsOff: Bool { delayLevel == 0 }

    /// One half-hour step in the requested direction, never leaving the knob's travel.
    public func nudged(_ nudge: Nudge) -> AmpSettings {
        var s = self
        switch nudge {
        case .cleaner: s.gain = Clock.snap(gain - 0.5)
        case .dirtier: s.gain = Clock.snap(gain + 0.5)
        case .darker: s.treble = Clock.snap(treble - 0.5)
        case .brighter: s.treble = Clock.snap(treble + 0.5)
        case .lessMids: s.middle = Clock.snap(middle - 0.5)
        case .moreMids: s.middle = Clock.snap(middle + 0.5)
        case .drier: s.delayLevel = Clock.snap(delayLevel - 0.5)
        case .wetter: s.delayLevel = Clock.snap(delayLevel + 0.5)
        }
        return s
    }

    public func adjusted(for guitar: GuitarType) -> AmpSettings {
        var s = self
        guitar.apply(to: &s)
        return s
    }
}
