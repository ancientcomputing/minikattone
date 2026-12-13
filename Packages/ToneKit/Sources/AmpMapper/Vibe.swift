/// The "pick a sound" presets. Channel, boost, gain and tone come from the settings cheat sheet;
/// all are starting points still to be checked on the real amp.
public struct Vibe: Identifiable, Sendable {
    public let id: String
    public let name: String
    public let summary: String
    public let tryPlaying: [String]
    public let settings: AmpSettings

    init(_ id: String, _ name: String, _ summary: String, _ tryPlaying: [String],
         gain: String, tone: String, reverb: String, boost: Bool, mode: AmpMode) {
        self.id = id
        self.name = name
        self.summary = summary
        self.tryPlaying = tryPlaying
        settings = AmpSettings(gain: Clock.value(gain)!, tone: Clock.value(tone)!,
                               reverb: Clock.value(reverb)!, boost: boost, mode: mode)
    }

    // Channel, boost, gain and tone follow the settings cheat sheet. Reverb is the app's own: less as gain
    // rises (it muddies drive and boost), most on leads (stands in for the delay the amp lacks), moderate on
    // cleans, near dry on rhythm crunch and punk, and drenched on surf.
    // Ids are stored in saved entries, so keep them stable ("lead" is now Warm lead).
    public static let all: [Vibe] = [
        Vibe("clean", "Pure clean", "Maximum note separation, sparkle and dynamics.",
             ["Wipeout", "Sweet Home Alabama"],
             gain: "9:00", tone: "1:00", reverb: "11:00", boost: false, mode: .clean),
        Vibe("edge", "Edge of breakup", "Clean when you play softly, gritty when you dig in.",
             ["Under the Bridge", "Brown Sugar"],
             gain: "2:00", tone: "1:00", reverb: "10:00", boost: false, mode: .clean),
        Vibe("blues", "Blues overdrive", "Warm, touch-sensitive drive with singing mids.",
             ["Pride and Joy", "The Thrill Is Gone"],
             gain: "11:00", tone: "1:00", reverb: "10:00", boost: true, mode: .clean),
        Vibe("lead", "Warm lead", "Smooth, rounded sustain for solos and held bends.",
             ["Comfortably Numb", "Parisienne Walkways"],
             gain: "3:00", tone: "11:00", reverb: "12:00", boost: true, mode: .clean),
        Vibe("santana", "Santana lead", "Thick, vocal sustain with a dark, singing top.",
             ["Samba Pa Ti", "Europa"],
             gain: "12:00", tone: "10:00", reverb: "11:00", boost: true, mode: .drive),
        Vibe("crunch", "Classic rock crunch", "Punchy British rhythm that keeps chords clear.",
             ["Back in Black", "All Right Now"],
             gain: "2:00", tone: "1:00", reverb: "9:00", boost: false, mode: .drive),
        // Punk is not on the cheat sheet: an estimate between crunch and heavy, brighter and drier.
        Vibe("punk", "Punk", "Fast, bright, aggressive chords, nearly dry.",
             ["Blitzkrieg Bop", "London Calling"],
             gain: "3:00", tone: "1:30", reverb: "8:00", boost: false, mode: .drive),
        Vibe("heavy", "Heavy crunch", "As heavy as this amp goes. Add a pedal for more.",
             ["Smoke on the Water", "Basket Case"],
             gain: "2:00", tone: "11:00", reverb: "8:30", boost: true, mode: .drive),
        // Surf is not on the cheat sheet either: bright clean with the most reverb of any preset,
        // standing in for a drippy spring tank.
        Vibe("surf", "Surf", "Bright, twangy clean drenched in reverb.",
             ["Misirlou", "Walk Don't Run", "Pipeline"],
             gain: "10:00", tone: "2:00", reverb: "2:00", boost: false, mode: .clean),
    ]
}
