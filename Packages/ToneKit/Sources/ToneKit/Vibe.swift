/// The "pick a sound" presets. All are starting points still to be checked on the real amp.
public struct Vibe: Identifiable, Sendable {
    public let id: String
    public let name: String
    public let summary: String
    public let tryPlaying: [String]
    public let settings: AmpSettings

    init(_ id: String, _ name: String, _ summary: String, _ tryPlaying: [String], _ mode: AmpMode,
         gain: String, bass: String, middle: String, treble: String, delayTime: String, delayLevel: String) {
        self.id = id
        self.name = name
        self.summary = summary
        self.tryPlaying = tryPlaying
        settings = AmpSettings(mode: mode, gain: Clock.value(gain)!, bass: Clock.value(bass)!,
                               middle: Clock.value(middle)!, treble: Clock.value(treble)!,
                               delayTime: Clock.value(delayTime)!, delayLevel: Clock.value(delayLevel)!)
    }

    // Type, Gain, Bass, Middle and Treble follow the Katana Mini settings cheat sheet. Delay follows its
    // delay table by playing style: short and quiet as a stand-in for room reverb on cleans and blues,
    // slapback for surf, longer for melodic leads, off (Level at 7:00) for heavy rhythm and metal.
    // Ids are stored in saved tones, so keep them stable.
    public static let all: [Vibe] = [
        Vibe("clean", "Pure clean", "Clear, natural and dynamic, with sparkle on top.",
             ["Wonderful Tonight", "Under the Bridge"], .clean,
             gain: "9:00", bass: "12:00", middle: "10:00", treble: "2:00", delayTime: "7:00", delayLevel: "9:00"),
        Vibe("surf", "Surf", "Bright, twangy clean with slapback. This amp has no spring reverb; delay gets close.",
             ["Misirlou", "Pipeline"], .clean,
             gain: "9:00", bass: "1:00", middle: "10:00", treble: "2:00", delayTime: "9:00", delayLevel: "11:00"),
        Vibe("jazz", "Jazz clean", "Warm, round and dark, for neck-pickup chords and lines.",
             ["Autumn Leaves", "All the Things You Are"], .clean,
             gain: "10:00", bass: "1:00", middle: "1:00", treble: "10:00", delayTime: "7:00", delayLevel: "9:00"),
        Vibe("edge", "Edge of breakup", "Clean when you play softly, gritty when you dig in.",
             ["Hey Joe", "Brown Sugar"], .crunch,
             gain: "8:00", bass: "12:00", middle: "12:00", treble: "1:00", delayTime: "8:00", delayLevel: "9:00"),
        Vibe("srv", "SRV blues", "Mid-heavy Texas blues drive that cleans up with your guitar's volume.",
             ["Pride and Joy", "Texas Flood"], .crunch,
             gain: "11:00", bass: "11:00", middle: "2:00", treble: "1:00", delayTime: "8:00", delayLevel: "9:00"),
        Vibe("british", "British crunch", "Classic rock crunch with clear, ringing chords.",
             ["All Right Now", "Day Tripper"], .crunch,
             gain: "12:00", bass: "12:00", middle: "12:00", treble: "2:00", delayTime: "7:00", delayLevel: "8:00"),
        Vibe("rockscoop", "Classic rock scoop", "Punchy, scooped rhythm crunch with tight lows.",
             ["La Grange", "Basket Case"], .crunch,
             gain: "2:00", bass: "1:00", middle: "10:00", treble: "2:00", delayTime: "7:00", delayLevel: "8:00"),
        Vibe("santana", "Santana lead", "Thick, vocal, mid-focused sustain for singing leads.",
             ["Europa", "Black Magic Woman"], .brown,
             gain: "11:00", bass: "12:00", middle: "3:00", treble: "10:00", delayTime: "12:00", delayLevel: "10:00"),
        Vibe("heavyscoop", "Heavy rock scoop", "Saturated, scooped heavy rock rhythm, dry and tight.",
             ["Highway to Hell", "Rock You Like a Hurricane"], .brown,
             gain: "1:00", bass: "1:00", middle: "9:00", treble: "1:00", delayTime: "7:00", delayLevel: "7:00"),
        Vibe("melodic", "Melodic rock solo", "Smooth, saturated lead with sustain and a little echo.",
             ["Hotel California", "Layla"], .brown,
             gain: "12:00", bass: "12:00", middle: "2:00", treble: "12:00", delayTime: "12:30", delayLevel: "10:00"),
        Vibe("classicmetal", "Classic metal", "Heavy British-style distortion with enough mids for riffs.",
             ["Paranoid", "The Trooper", "Breaking the Law"], .brown,
             gain: "2:00", bass: "1:00", middle: "12:00", treble: "2:00", delayTime: "7:00", delayLevel: "7:00"),
        Vibe("thrash", "Thrash metal", "Deep mid scoop and aggressive attack for palm-muted riffs.",
             ["Master of Puppets", "Symphony of Destruction"], .brown,
             gain: "3:00", bass: "2:00", middle: "8:00", treble: "2:00", delayTime: "7:00", delayLevel: "7:00"),
        Vibe("modern", "Modern metal", "Heavy saturation with more midrange body than thrash.",
             ["Enter Sandman", "Walk", "Duality"], .brown,
             gain: "3:00", bass: "2:00", middle: "10:00", treble: "1:00", delayTime: "7:00", delayLevel: "7:00"),
    ]
}
