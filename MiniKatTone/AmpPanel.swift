import AmpMapper
import SwiftUI

private extension Color {
    static let panel = Color(red: 0.13, green: 0.12, blue: 0.11)
    static let gold = Color(red: 0.66, green: 0.59, blue: 0.44)
    static let cream = Color(red: 0.89, green: 0.85, blue: 0.75)
}

struct KnobView: View {
    let name: String
    /// 0...10, 0 = 7:00, 10 = 5:00.
    let value: Double
    let label: String

    var body: some View {
        VStack(spacing: 8) {
            Text(name).font(.footnote.bold()).foregroundStyle(Color.cream)
            ZStack {
                ForEach(0...10, id: \.self) { tick in
                    Capsule().fill(Color.gold)
                        .frame(width: 1.5, height: 6)
                        .offset(y: -33)
                        .rotationEffect(angle(Double(tick)))
                }
                Circle().fill(.black).frame(width: 52, height: 52)
                    .overlay(Circle().stroke(Color.gold, lineWidth: 2))
                Circle().fill(Color.gold).frame(width: 40, height: 40)
                Capsule().fill(.black)
                    .frame(width: 4, height: 20)
                    .offset(y: -10)
                    .rotationEffect(angle(value))
            }
            .frame(width: 72, height: 72)
            Text(label)
                .font(.subheadline.weight(.semibold))
                .monospacedDigit()
                .foregroundStyle(Color.cream)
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

struct AmpPanel: View {
    let settings: AmpSettings
    /// nil means "to taste".
    var volume: Double?

    var body: some View {
        VStack(spacing: 14) {
            HStack(alignment: .top, spacing: 0) {
                KnobView(name: "GAIN", value: settings.gain, label: Clock.label(settings.gain))
                KnobView(name: "TONE", value: settings.tone, label: Clock.label(settings.tone))
                KnobView(name: "REVERB", value: settings.reverb, label: Clock.label(settings.reverb))
                KnobView(name: "VOLUME", value: volume ?? 2, label: volume.map(Clock.label) ?? "To taste")
            }
            .padding(.vertical, 14)
            .padding(.horizontal, 4)
            .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.gold.opacity(0.6)))
            HStack {
                lamp(settings.mode == .clean ? "MODE: CLEAN" : "MODE: DRIVE",
                     color: settings.mode == .clean ? .green : .red)
                Spacer()
                lamp(settings.boost ? "BOOST ON" : "BOOST OFF", color: settings.boost ? .orange : .gray.opacity(0.5))
            }
            .padding(.horizontal, 24)
        }
        .padding(12)
        .background(Color.panel, in: RoundedRectangle(cornerRadius: 16))
        .animation(.spring(duration: 0.5), value: settings)
    }

    private func lamp(_ text: String, color: Color) -> some View {
        HStack(spacing: 8) {
            Circle().fill(color).frame(width: 11, height: 11)
            Text(text).font(.footnote.weight(.semibold)).foregroundStyle(.white)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Panel plus the three nudge controls. Nudges are temporary and reset with the sound.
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
