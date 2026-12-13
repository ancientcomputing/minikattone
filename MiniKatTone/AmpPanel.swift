import SwiftUI
import ToneKit

private extension Color {
    static let panel = Color(red: 0.11, green: 0.11, blue: 0.12)
    static let edge = Color(red: 0.42, green: 0.42, blue: 0.44)
    static let cap = Color(red: 0.72, green: 0.72, blue: 0.74)
    static let legend = Color(red: 0.92, green: 0.92, blue: 0.93)
    static let lit = Color(red: 0.98, green: 0.62, blue: 0.20)
}

struct KnobView: View {
    let name: String
    /// 0...10, 0 = 7:00, 10 = 5:00.
    let value: Double
    let label: String

    var body: some View {
        VStack(spacing: 6) {
            Text(name).font(.caption.bold()).foregroundStyle(Color.legend)
                .lineLimit(1).minimumScaleFactor(0.7)
            ZStack {
                ForEach(0...10, id: \.self) { tick in
                    Capsule().fill(Color.edge)
                        .frame(width: 1.5, height: 6)
                        .offset(y: -31)
                        .rotationEffect(angle(Double(tick)))
                }
                Circle().fill(.black).frame(width: 48, height: 48)
                    .overlay(Circle().stroke(Color.edge, lineWidth: 2))
                // The Katana Mini's knobs have a hexagonal top; it turns with the pointer.
                ZStack {
                    Hexagon().fill(Color.cap)
                    Hexagon().stroke(.black.opacity(0.5), lineWidth: 1)
                    Capsule().fill(.black)
                        .frame(width: 4, height: 16)
                        .offset(y: -8)
                }
                .frame(width: 40, height: 40)
                .rotationEffect(angle(value))
            }
            .frame(width: 68, height: 68)
            Text(label)
                .font(.subheadline.weight(.semibold))
                .monospacedDigit()
                .foregroundStyle(Color.legend)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(name)
        .accessibilityValue(label)
    }

    private func angle(_ value: Double) -> Angle { .degrees(-150 + value * 30) }
}

/// A regular hexagon with flat sides left and right, so a pointer drawn straight up runs to a corner.
private struct Hexagon: Shape {
    func path(in rect: CGRect) -> Path {
        let r = min(rect.width, rect.height) / 2
        let c = CGPoint(x: rect.midX, y: rect.midY)
        var p = Path()
        for k in 0..<6 {
            let a = Angle.degrees(-90 + Double(k) * 60).radians
            let point = CGPoint(x: c.x + r * cos(a), y: c.y + r * sin(a))
            if k == 0 { p.move(to: point) } else { p.addLine(to: point) }
        }
        p.closeSubpath()
        return p
    }
}

/// The Katana Mini's controls: the three-way type switch, the gain and EQ knobs, then delay and volume.
struct AmpPanel: View {
    let settings: AmpSettings
    /// nil means "to taste".
    var volume: Double?

    var body: some View {
        VStack(spacing: 14) {
            HStack(spacing: 8) {
                ForEach(AmpMode.allCases, id: \.self) { mode in
                    let isOn = settings.mode == mode
                    Text(mode.label.uppercased())
                        .font(.footnote.bold())
                        .frame(maxWidth: .infinity, minHeight: 32)
                        .foregroundStyle(isOn ? .black : Color.edge)
                        .background(isOn ? Color.lit : .white.opacity(0.06), in: RoundedRectangle(cornerRadius: 7))
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("Type")
            .accessibilityValue(settings.mode.label)
            HStack(alignment: .top, spacing: 0) {
                KnobView(name: "GAIN", value: settings.gain, label: Clock.label(settings.gain))
                KnobView(name: "BASS", value: settings.bass, label: Clock.label(settings.bass))
                KnobView(name: "MIDDLE", value: settings.middle, label: Clock.label(settings.middle))
                KnobView(name: "TREBLE", value: settings.treble, label: Clock.label(settings.treble))
            }
            HStack(alignment: .top, spacing: 0) {
                KnobView(name: "DELAY TIME", value: settings.delayTime, label: Clock.label(settings.delayTime))
                KnobView(name: "DELAY LEVEL", value: settings.delayLevel,
                         label: settings.delayIsOff ? "Off" : Clock.label(settings.delayLevel))
                KnobView(name: "VOLUME", value: volume ?? 2, label: volume.map(Clock.label) ?? "To taste")
            }
        }
        .padding(.vertical, 16)
        .padding(.horizontal, 8)
        .background(Color.panel, in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.edge.opacity(0.5)))
        .animation(.spring(duration: 0.5), value: settings)
    }
}

/// Panel plus the four nudge rows. Nudges are temporary and reset with the sound.
struct TunablePanel: View {
    let base: AmpSettings
    /// When set, shows "I ended up at…" and passes it the settings on screen.
    var onEndedUp: ((AmpSettings) -> Void)?
    @AppStorage("guitarType") private var guitar = GuitarType.asSuggested
    @State private var nudges: [Nudge] = []

    private var settings: AmpSettings {
        nudges.reduce(base.adjusted(for: guitar)) { $0.nudged($1) }
    }

    var body: some View {
        VStack(spacing: 10) {
            AmpPanel(settings: settings)
            row("Cleaner", .cleaner, "Dirtier", .dirtier)
            row("Darker", .darker, "Brighter", .brighter)
            row("Less mids", .lessMids, "More mids", .moreMids)
            row("Drier", .drier, "Wetter", .wetter)
            if !nudges.isEmpty {
                Button("Reset nudges") { nudges = [] }.font(.footnote)
            }
            if let onEndedUp {
                Button { onEndedUp(settings) } label: { Text("I ended up at…").frame(maxWidth: .infinity) }
                    .buttonStyle(.borderedProminent)
            }
        }
        .onChange(of: base) { nudges = [] }
    }

    private func row(_ low: String, _ down: Nudge, _ high: String, _ up: Nudge) -> some View {
        HStack {
            button(low, down)
            button(high, up)
        }
    }

    private func button(_ title: String, _ nudge: Nudge) -> some View {
        Button { nudges.append(nudge) } label: { Text(title).frame(maxWidth: .infinity) }
            .buttonStyle(.bordered)
            // Disabled once the knob hits the end of its travel.
            .disabled(settings.nudged(nudge) == settings)
    }
}
