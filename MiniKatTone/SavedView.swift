import SwiftData
import SwiftUI
import ToneKit

/// The Saved tab: the player's own tones, newest first.
struct SavedView: View {
    @Query(sort: \UserResult.date, order: .reverse) private var tones: [UserResult]
    @Environment(\.modelContext) private var context

    var body: some View {
        NavigationStack {
            List {
                ForEach(tones) { tone in
                    NavigationLink(value: tone) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(tone.name.isEmpty ? tone.soundName : tone.name)
                            if !tone.name.isEmpty && tone.name != tone.soundName {
                                Text("From \(tone.soundName)").font(.footnote).foregroundStyle(.secondary)
                            }
                            Text(summary(tone.final))
                                .font(.caption).monospacedDigit().foregroundStyle(.secondary)
                        }
                    }
                }
                .onDelete { offsets in
                    offsets.map { tones[$0] }.forEach(context.delete)
                    try? context.save()
                }
            }
            .overlay {
                if tones.isEmpty {
                    ContentUnavailableView("No saved tones yet", systemImage: "bookmark",
                                           description: Text("Tap \"I ended up at…\" under a sound to save your settings."))
                }
            }
            .navigationTitle("My tones")
            .navigationDestination(for: UserResult.self) { ToneDetailView(tone: $0) }
        }
    }

    private func summary(_ s: AmpSettings) -> String {
        let delay = s.delayIsOff ? "Delay off" : "Delay \(Clock.label(s.delayTime))/\(Clock.label(s.delayLevel))"
        return "\(s.mode.label) · Gain \(Clock.label(s.gain)) · B \(Clock.label(s.bass)) "
            + "M \(Clock.label(s.middle)) T \(Clock.label(s.treble)) · \(delay)"
    }
}

struct ToneDetailView: View {
    let tone: UserResult
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @State private var draft: ResultDraft?
    @State private var confirmDelete = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(tone.name.isEmpty ? tone.soundName : tone.name).font(.title2.bold())
                    Text("Saved \(tone.date.formatted(date: .abbreviated, time: .shortened))")
                        .font(.footnote).foregroundStyle(.secondary)
                }
                AmpPanel(settings: tone.final, volume: tone.volume)
                LabeledContent("Started from", value: tone.soundName)
                Button {
                    draft = ResultDraft(editing: tone, fallbackName: tone.soundName)
                } label: { Text("Edit").frame(maxWidth: .infinity) }
                    .buttonStyle(.borderedProminent)
                Button("Delete this tone", role: .destructive) { confirmDelete = true }
                    .font(.footnote)
                    .frame(maxWidth: .infinity)
            }
            .padding()
        }
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $draft) { EndedUpView(draft: $0) }
        .confirmationDialog("Delete this tone?", isPresented: $confirmDelete, titleVisibility: .visible) {
            Button("Delete", role: .destructive) {
                context.delete(tone)
                try? context.save()
                dismiss()
            }
        }
    }
}
