import AmpMapper
import SwiftData
import SwiftUI

/// What the entry form starts from: a new tone for a song or sound, or a saved tone to edit.
struct ResultDraft: Identifiable {
    enum Target {
        case new(ResultSubject)
        case edit(UserResult)
    }

    let id = UUID()
    let target: Target
    var name: String
    var settings: AmpSettings
    var volume: Double?

    /// A new tone, named after its song or sound until the player renames it.
    init(new subject: ResultSubject, settings: AmpSettings) {
        target = .new(subject)
        name = subject.title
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
                    Section("Knobs") {
                        knob("Gain", $draft.settings.gain)
                        knob("Tone", $draft.settings.tone)
                        knob("Reverb", $draft.settings.reverb)
                        Toggle("Record volume", isOn: Binding(
                            get: { draft.volume != nil },
                            set: { draft.volume = $0 ? 2 : nil }))
                        if draft.volume != nil {
                            knob("Volume", Binding(get: { draft.volume ?? 2 }, set: { draft.volume = $0 }))
                        }
                    }
                    Section("Switches") {
                        Picker("Mode", selection: $draft.settings.mode) {
                            Text("Clean").tag(AmpMode.clean)
                            Text("Drive").tag(AmpMode.drive)
                        }
                        Toggle("Boost", isOn: $draft.settings.boost)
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

    private func knob(_ name: String, _ value: Binding<Double>) -> some View {
        Stepper(value: value, in: Clock.range, step: 0.5) {
            LabeledContent(name) { Text(Clock.label(value.wrappedValue)).monospacedDigit() }
        }
    }

    private var isEditing: Bool {
        if case .edit = draft.target { true } else { false }
    }

    private func save() {
        let name = draft.name.trimmingCharacters(in: .whitespacesAndNewlines)
        switch draft.target {
        case .new(let subject):
            let tone = UserResult(name: name.isEmpty ? subject.title : name,
                                  songID: subject.songID, vibeID: subject.vibeID, guitar: guitar,
                                  suggested: subject.suggested.adjusted(for: guitar),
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
