import SwiftUI
import ToneKit

struct SoundsView: View {
    @AppStorage("vibe") private var vibeID = Vibe.all[0].id

    private var vibe: Vibe { Vibe.all.first { $0.id == vibeID } ?? Vibe.all[0] }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    ForEach(AmpMode.allCases, id: \.self) { mode in
                        group(mode, Vibe.all.filter { $0.settings.mode == mode })
                    }
                    MySettingsPanel(vibe: vibe).id(vibe.id)
                    Text(vibe.summary).font(.headline)
                    Text("Try playing: \(vibe.tryPlaying.joined(separator: ", "))")
                    Text("Suggested starting settings for experimentation, not factory presets.")
                        .font(.footnote).foregroundStyle(.secondary)
                }
                .padding()
            }
            .navigationTitle("Select your sound")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    /// The sounds for one amp type, two to a row.
    private func group(_ mode: AmpMode, _ options: [Vibe]) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(mode.label.uppercased())
                .font(.caption.bold()).foregroundStyle(.secondary)
            // A plain Grid, not LazyVGrid: the lazy grid kept stale chips after a few taps.
            Grid(horizontalSpacing: 8, verticalSpacing: 8) {
                ForEach(Array(stride(from: 0, to: options.count, by: 2)), id: \.self) { row in
                    GridRow {
                        let pair = options[row..<min(row + 2, options.count)]
                        ForEach(pair) { option in
                            // A lone chip in the last row spans both columns.
                            VibeChip(option: option, selection: $vibeID)
                                .gridCellColumns(pair.count == 1 ? 2 : 1)
                        }
                    }
                }
            }
        }
    }
}

/// One radio-style choice. Reads the selection itself, so it redraws whenever the selection changes;
/// a plain `isSelected: Bool` input went stale after the first change on iOS 27.
private struct VibeChip: View {
    let option: Vibe
    @Binding var selection: String

    var body: some View {
        let isSelected = selection == option.id
        Button { selection = option.id } label: {
            Label(option.name, systemImage: isSelected ? "largecircle.fill.circle" : "circle")
                .font(.subheadline)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                .frame(minHeight: 44)
                .padding(.horizontal, 10)
                .background(.quaternary.opacity(isSelected ? 1 : 0.4), in: RoundedRectangle(cornerRadius: 10))
                .contentShape(RoundedRectangle(cornerRadius: 10))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
