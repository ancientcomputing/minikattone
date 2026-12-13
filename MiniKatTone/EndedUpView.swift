import SwiftData
import SwiftUI
import ToneKit

/// What the entry form starts from: a new tone for a preset sound, or a saved tone to edit.
struct ResultDraft: Identifiable {
    enum Target {
        case new(Vibe)
        case edit(UserResult)
    }

    let id = UUID()
    let target: Target
    var name: String
    var settings: AmpSettings
    var volume: Double?

    /// A new tone, named after its sound until the player renames it.
    init(new vibe: Vibe, settings: AmpSettings) {
        target = .new(vibe)
        name = vibe.name
        self.settings = settings
    }

    init(editing tone: UserResult, fallbackName: String) {
        target = .edit(tone)
        name = tone.name.isEmpty ? fallbackName : tone.name
        settings = tone.final
        volume = tone.volume
    }
}

struct EndedUpView: View {
    @State var draft: ResultDraft
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @AppStorage("guitarType") private var guitar = GuitarType.asSuggested
    @State private var saveError: String?

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Pinned, so the panel stays in view while the knobs are edited.
                AmpPanel(settings: draft.settings, volume: draft.volume).padding([.horizontal, .bottom])
                Form {
                    Section("Name") {
                        TextField("Name your tone", text: $draft.name)
                            .submitLabel(.done)
                    }
                    Section("Type") {
                        Picker("Type", selection: $draft.settings.mode) {
                            ForEach(AmpMode.allCases, id: \.self) { Text($0.label).tag($0) }
                        }
                        .pickerStyle(.segmented)
                    }
                    Section("Knobs") {
                        knob("Gain", $draft.settings.gain)
                        knob("Bass", $draft.settings.bass)
                        knob("Middle", $draft.settings.middle)
                        knob("Treble", $draft.settings.treble)
                    }
                    Section("Delay") {
                        knob("Delay time", $draft.settings.delayTime)
                        knob("Delay level", $draft.settings.delayLevel, offAtZero: true)
                    }
                    Section {
                        Toggle("Record volume", isOn: Binding(
                            get: { draft.volume != nil },
                            set: { draft.volume = $0 ? 2 : nil }))
                        if draft.volume != nil {
                            knob("Volume", Binding(get: { draft.volume ?? 2 }, set: { draft.volume = $0 }))
                        }
                    }
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle(isEditing ? "Edit tone" : "I ended up at…")
            .navigationBarTitleDisplayMode(.inline)
            .alert("Couldn't save", isPresented: Binding(get: { saveError != nil }, set: { if !$0 { saveError = nil } })) {
            } message: {
                Text(saveError ?? "")
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("Save", action: save) }
            }
        }
    }

    private func knob(_ name: String, _ value: Binding<Double>, offAtZero: Bool = false) -> some View {
        Stepper(value: value, in: Clock.range, step: 0.5) {
            LabeledContent(name) {
                Text(offAtZero && value.wrappedValue == 0 ? "Off" : Clock.label(value.wrappedValue)).monospacedDigit()
            }
        }
    }

    private var isEditing: Bool {
        if case .edit = draft.target { true } else { false }
    }

    private func save() {
        let name = draft.name.trimmingCharacters(in: .whitespacesAndNewlines)
        switch draft.target {
        case .new(let vibe):
            let tone = UserResult(name: name.isEmpty ? vibe.name : name, vibeID: vibe.id, guitar: guitar,
                                  suggested: vibe.settings.adjusted(for: guitar),
                                  final: draft.settings, volume: draft.volume)
            context.insert(tone)
        case .edit(let tone):
            if !name.isEmpty { tone.name = name }
            tone.final = draft.settings
            tone.volume = draft.volume
            tone.date = .now
        }
        do {
            // Write now: autosave can be lost if the app is closed right away.
            try context.save()
            dismiss()
        } catch {
            context.rollback()
            saveError = error.localizedDescription
        }
    }
}
